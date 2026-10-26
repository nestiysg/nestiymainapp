import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;

import 'package:crypto/crypto.dart';
import 'package:get/get.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../../../api/api_client.dart';
import '../../auth/services/auth_service.dart';
import '../models/grocery_plan.dart';

/// The App Store subscriptions (auto-renewing, one subscription group
/// "Nestiy Pro") and the website plan each one gives.
const kProProducts = {'com.nestiy.app.pro.monthly': 'pro-monthly', 'com.nestiy.app.pro.yearly': 'pro-yearly'};

/// Server answers (`code`) that mean a purchase can never be added, so it is finished.
/// Not `apple_invalid`: a website older than v79 gives that for every My Grocery
/// purchase, and a paid one must wait for the update rather than be dropped.
const kFinalAppleRefusals = {'apple_other_account'};

/// Where people manage or cancel App Store subscriptions.
const kManageSubscriptionsUrl = 'https://apps.apple.com/account/subscriptions';

/// Pro can be bought in the app on iPhone and iPad only.
bool get inAppPurchaseAvailable => debugInAppPurchaseAvailable ?? Platform.isIOS;

/// Tests set this to show the purchase screens off iOS.
bool? debugInAppPurchaseAvailable;

/// StoreKit's `appAccountToken` for an account. nestiy.com makes the same one,
/// so a purchase can only be added to the account that made it.
String appAccountToken(int userId) {
  final h = sha1.convert(utf8.encode('nestiy-user:$userId')).toString();
  return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-${h.substring(16, 20)}-${h.substring(20, 32)}';
}

/// A subscription as the App Store shows it (price in the person's currency).
class StoreProduct {
  const StoreProduct(this.id, this.title, this.price);
  final String id, title, price;
}

enum StorePurchaseStatus { pending, purchased, canceled, error }

class StorePurchase {
  StorePurchase({required this.productId, required this.status, this.transactionId, this.signedTransaction = '', this.error, this.raw});
  final String productId;
  final StorePurchaseStatus status;
  final String? transactionId;

  /// The App Store's signed transaction (JWS) for nestiy.com to check.
  final String signedTransaction;
  final String? error;

  /// The plugin's object, needed to finish the transaction.
  final Object? raw;
}

/// The store itself (StoreKit through in_app_purchase); replaced in tests.
abstract class ProStore {
  Future<List<StoreProduct>> products(Set<String> ids);
  Stream<List<StorePurchase>> get purchases;
  Future<bool> buy(String productId, {required String accountToken});
  Future<void> restore();

  /// Tells the store the purchase is done (after nestiy.com added it to the account).
  Future<void> finish(StorePurchase p);
}

class AppStoreProStore implements ProStore {
  InAppPurchase get _iap => InAppPurchase.instance;
  final _products = <String, ProductDetails>{};

  @override
  Future<List<StoreProduct>> products(Set<String> ids) async {
    if (!await _iap.isAvailable()) return const [];
    final res = await _iap.queryProductDetails(ids);
    for (final p in res.productDetails) {
      _products[p.id] = p;
    }
    return [for (final p in res.productDetails) StoreProduct(p.id, p.title, p.price)];
  }

  @override
  Stream<List<StorePurchase>> get purchases => _iap.purchaseStream.map(
    (list) => [
      for (final p in list)
        StorePurchase(
          productId: p.productID,
          status: switch (p.status) {
            PurchaseStatus.pending => StorePurchaseStatus.pending,
            PurchaseStatus.purchased || PurchaseStatus.restored => StorePurchaseStatus.purchased,
            PurchaseStatus.canceled => StorePurchaseStatus.canceled,
            PurchaseStatus.error => StorePurchaseStatus.error,
          },
          transactionId: p.purchaseID,
          signedTransaction: p.verificationData.serverVerificationData,
          error: p.error?.message,
          raw: p,
        ),
    ],
  );

  @override
  Future<bool> buy(String productId, {required String accountToken}) async {
    final p = _products[productId] ?? (await _iap.queryProductDetails({productId})).productDetails.firstOrNull;
    if (p == null) return false;
    // auto-renewing subscriptions are bought once and renew by themselves
    return _iap.buyNonConsumable(
      purchaseParam: PurchaseParam(productDetails: p, applicationUserName: accountToken),
    );
  }

  @override
  Future<void> restore() => _iap.restorePurchases();

  @override
  Future<void> finish(StorePurchase p) async {
    final raw = p.raw;
    if (raw is PurchaseDetails && raw.pendingCompletePurchase) await _iap.completePurchase(raw);
  }
}

/// The account's plan (Free or Pro, shared by every Nestiy product) and buying
/// Pro in the app. Every purchase, renewal and restore goes to nestiy.com, which
/// checks it with Apple and puts Pro on the account; only then is it finished.
/// One nestiy.com couldn't take yet (no connection) stays unfinished, and the
/// App Store hands it over again on the next start.
class ProService extends GetxService {
  ProService({ProStore? store}) : store = store ?? AppStoreProStore();

  final ProStore store;
  AuthService get _auth => Get.find<AuthService>();
  ApiClient get _client => Get.find<ApiClient>();

  /// The family's plan (the family owner's). Null until loaded, or with a
  /// website older than v79.
  final plan = Rxn<GroceryPlan>();

  bool get isPro => plan.value?.isPro ?? false;

  /// A purchase or restore is in progress.
  final busy = false.obs;

  /// Purchases that went through: Pro is on the account.
  final completed = StreamController<String>.broadcast();

  /// Problems to show.
  final problems = StreamController<String>.broadcast();

  StreamSubscription<List<StorePurchase>>? _sub;
  final _waiting = <String, StorePurchase>{};
  final _inFlight = <String>{};

  ProService init() {
    if (inAppPurchaseAvailable) {
      _sub = store.purchases.listen(_handle, onError: (Object e) => problems.add('The App Store reported a problem: $e'));
    }
    ever(_auth.user, (u) {
      if (u == null) {
        plan.value = null;
      } else {
        refreshPlan();
        _retryWaiting();
      }
    });
    if (_auth.signedIn) refreshPlan();
    return this;
  }

  @override
  void onClose() {
    _sub?.cancel();
    super.onClose();
  }

  Future<void> refreshPlan() async {
    if (!_auth.signedIn) return;
    try {
      final r = await _client.get('grocery', 'plan');
      plan.value = GroceryPlan.fromJson(
        (r['plan'] as Map).cast<String, dynamic>(),
        familyRole: (r['familyRole'] as String?) ?? 'owner',
        own: r['ownPlan'] is Map ? (r['ownPlan'] as Map).cast<String, dynamic>() : null,
      );
    } catch (_) {
      // older website or offline: keep what we have
    }
  }

  /// The plans for sale and the free plan's limits, as set in nestiy.com's admin.
  Future<({GroceryLimits free, Map<String, GroceryLimits> plans})> catalogue() async {
    final r = await _client.get('billing', 'plans');
    final plans = <String, GroceryLimits>{
      for (final p in (r['plans'] as List? ?? const []).whereType<Map>())
        if (kProProducts.containsValue(p['id'])) p['id'] as String: GroceryLimits.fromJson(p.cast<String, dynamic>()),
    };
    final free = r['free'] is Map ? GroceryLimits.fromJson((r['free'] as Map).cast<String, dynamic>()) : const GroceryLimits();
    return (free: free, plans: plans);
  }

  Future<void> buy(String productId) async {
    final u = _auth.user.value;
    if (u == null) return;
    busy.value = true;
    try {
      final ok = await store.buy(productId, accountToken: appAccountToken(u.id));
      if (!ok) {
        busy.value = false;
        problems.add('The App Store could not start the purchase. Please try again.');
      }
    } catch (e) {
      busy.value = false;
      problems.add('The App Store could not start the purchase: $e');
    }
  }

  /// Asks the App Store for this Apple Account's subscriptions again.
  /// Returns true if one was added to the account.
  Future<bool> restore() async {
    busy.value = true;
    final before = completed.stream.first.then((_) => true);
    try {
      await store.restore();
      return await before.timeout(const Duration(seconds: 8), onTimeout: () => false);
    } catch (e) {
      problems.add('The App Store could not restore purchases: $e');
      return false;
    } finally {
      busy.value = false;
    }
  }

  Future<void> _retryWaiting() async {
    for (final p in _waiting.values.toList()) {
      await _deliver(p);
    }
  }

  Future<void> _handle(List<StorePurchase> list) async {
    for (final p in list) {
      switch (p.status) {
        case StorePurchaseStatus.pending:
          busy.value = true;
        case StorePurchaseStatus.canceled:
          busy.value = false;
          await store.finish(p);
        case StorePurchaseStatus.error:
          busy.value = false;
          await store.finish(p);
          problems.add(p.error ?? 'The purchase did not go through.');
        case StorePurchaseStatus.purchased:
          await _deliver(p);
      }
    }
  }

  Future<void> _deliver(StorePurchase p) async {
    final key = p.transactionId ?? p.signedTransaction;
    if (!_auth.signedIn) {
      _waiting[key] = p; // added once someone signs in
      busy.value = false;
      return;
    }
    if (!_inFlight.add(key)) return; // already on its way to nestiy.com
    _waiting.remove(key);
    busy.value = true;
    try {
      await _client.post('billing', 'apple_verify', {
        'signedTransaction': p.signedTransaction,
        'productId': p.productId,
        'transactionId': ?p.transactionId,
      });
      await store.finish(p);
      await refreshPlan();
      completed.add(p.productId);
    } on ApiException catch (e) {
      if (kFinalAppleRefusals.contains(e.code)) {
        // refused for good (e.g. it belongs to another Nestiy account): don't keep it open
        await store.finish(p);
        problems.add(e.message);
      } else {
        // no connection, server trouble or an older website: keep it and try again later,
        // so a paid purchase is never dropped
        _waiting[key] = p;
        problems.add(
          'Your purchase went through, but Nestiy could not add it to your account yet (${e.message}). '
          'It will be added automatically next time; you will not be charged again.',
        );
      }
    } finally {
      _inFlight.remove(key);
      busy.value = false;
    }
  }
}
