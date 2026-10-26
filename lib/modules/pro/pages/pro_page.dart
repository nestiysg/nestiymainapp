import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../api/api_client.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/widgets/custom_app_bar.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/custom_snackbar.dart';
import '../../../shared/widgets/nestiy.dart';
import '../../../theme/app_theme.dart';
import '../models/grocery_plan.dart';
import '../services/pro_service.dart';

/// Nestiy Pro: a monthly or yearly App Store subscription that renews by itself.
/// In My Grocery it lifts the family owner's limits (family members, groups,
/// items in each group, Ask Nestiy searches) for the whole family.
/// Pro belongs to the Nestiy account, so it lifts the limits on nestiy.com and
/// in every Nestiy app. The limits themselves are set in nestiy.com's admin.
class ProPage extends StatefulWidget {
  const ProPage({super.key});

  @override
  State<ProPage> createState() => _ProPageState();
}

class _ProPageState extends State<ProPage> {
  final _pro = Get.find<ProService>();
  GroceryLimits? _free;
  GroceryLimits? _proLimits;
  Map<String, StoreProduct> _products = {};
  String _selected = 'com.nestiy.app.pro.yearly';
  bool _loading = true;
  String? _error;
  final _subs = <StreamSubscription<String>>[];

  @override
  void initState() {
    super.initState();
    _load();
    _subs
      ..add(
        _pro.completed.stream.listen((_) {
          if (mounted) customSnackBar(text: 'Thank you! Nestiy Pro is on your account.');
        }),
      )
      ..add(_pro.problems.stream.listen((m) => customSnackBar(text: m, type: SnackBarType.error)));
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final c = await _pro.catalogue();
      final products = inAppPurchaseAvailable ? await _pro.store.products(kProProducts.keys.toSet()) : const <StoreProduct>[];
      await _pro.refreshPlan();
      if (!mounted) return;
      setState(() {
        _free = c.free;
        _proLimits = c.plans['pro-yearly'] ?? c.plans['pro-monthly'] ?? const GroceryLimits();
        _products = {for (final p in products) p.id: p};
        if (inAppPurchaseAvailable && products.isEmpty) _error = 'The App Store is not available right now. Please try again later.';
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Nestiy Pro is not available right now. Please try again later.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _restore() async {
    final found = await _pro.restore();
    if (!found && !_pro.isPro) customSnackBar(text: 'No Nestiy Pro subscription was found for this Apple Account.');
  }

  void _open(String title, String url) => Get.toNamed(Routes.WEB_PAGE, arguments: {'title': title, 'url': url});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: CustomAppBar(leadingIcon: Icons.arrow_back, title: 'Nestiy Pro', leadingOnTap: () => Get.back()),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          const Center(child: NestiyImage(NestiyPose.celebrate, size: 130, float: true)),
          Text(
            'Nestiy Pro',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppTheme.textColor),
          ),
          const SizedBox(height: 6),
          Text(
            'No limits in My Grocery for you and your family, and Pro in every Nestiy app and on nestiy.com with the same account.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: AppTheme.greyColor, height: 1.4),
          ),
          const SizedBox(height: 18),
          Obx(() => _status(_pro.plan.value)),
          const SizedBox(height: 14),
          if (_loading)
            const Padding(
              padding: EdgeInsets.only(top: 32),
              child: Center(child: CircularProgressIndicator(color: AppTheme.primaryColor)),
            )
          else if (_error != null)
            NestiyMessage(
              pose: NestiyPose.oops,
              title: 'Pro isn’t available right now',
              message: _error,
              actionLabel: 'Try again',
              onAction: _load,
            )
          else ...[
            _compare(),
            if (inAppPurchaseAvailable) ...[
              const SizedBox(height: 18),
              for (final id in kProProducts.keys)
                if (_products[id] case final p?) Padding(padding: const EdgeInsets.only(bottom: 10), child: _option(p)),
              const SizedBox(height: 6),
              Obx(() {
                final busy = _pro.busy.value;
                return CustomButton(
                  key: const ValueKey('subscribe'),
                  label: _pro.isPro ? 'Change subscription' : 'Subscribe',
                  prefixIcon: const Icon(Icons.workspace_premium_rounded),
                  isLoading: busy,
                  isDisabled: busy || !_products.containsKey(_selected),
                  onPressed: () => _pro.buy(_selected),
                );
              }),
              const SizedBox(height: 14),
              Text(
                'Payment is charged to your Apple Account when you confirm. The subscription renews automatically '
                'for the same period and price unless you turn off auto-renew at least 24 hours before the period '
                'ends. Manage or cancel it any time in your Apple Account settings. Pro stays with your Nestiy '
                'account, so sign in with the same account on nestiy.com and in other Nestiy apps to use it there.',
                style: TextStyle(fontSize: 12, color: AppTheme.greyColor, height: 1.45),
              ),
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.center,
                children: [
                  _link('Restore purchases', _restore),
                  _link('Manage subscription', () => launchUrl(Uri.parse(kManageSubscriptionsUrl), mode: LaunchMode.externalApplication)),
                  _link('Terms of Use', () => _open('Terms of Use', 'https://www.nestiy.com/terms.html')),
                  _link('Apple EULA', () => _open('Apple EULA', 'https://www.apple.com/legal/internet-services/itunes/dev/stdeula/')),
                  _link('Privacy Policy', () => _open('Privacy Policy', 'https://www.nestiy.com/privacy-policy.html')),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _link(String label, VoidCallback onTap) => TextButton(
    onPressed: onTap,
    style: TextButton.styleFrom(foregroundColor: AppTheme.primaryColor, padding: const EdgeInsets.symmetric(horizontal: 8)),
    child: Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
  );

  BoxDecoration get _card => BoxDecoration(
    color: AppTheme.white,
    borderRadius: BorderRadius.circular(18),
    border: Border.all(color: AppTheme.dividerColor.withValues(alpha: 0.6)),
  );

  /// Pro until when, or what's used of the free plan.
  Widget _status(GroceryPlan? plan) {
    if (plan == null) return const SizedBox.shrink();
    if (!plan.isFamilyOwner) {
      // a family works under its owner's plan
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: _card,
        child: Row(
          children: [
            Icon(Icons.family_restroom_rounded, color: AppTheme.primaryColor, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                plan.isPro
                    ? 'Your family’s list has ${plan.name}: no limits for anyone in it.'
                    : 'Your family’s list uses the family owner’s Free plan. Only the owner’s Pro lifts its limits; '
                          '${plan.ownIsPro ? 'your own Pro works in your other Nestiy apps.' : 'Pro on your account works in your other Nestiy apps.'}',
                style: TextStyle(fontSize: 13, color: AppTheme.textColor, height: 1.4),
              ),
            ),
          ],
        ),
      );
    }
    if (plan.isPro) {
      final exp = plan.expiresAt;
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: _card.copyWith(color: AppTheme.primaryColor.withValues(alpha: 0.12)),
        child: Row(
          children: [
            const Icon(Icons.verified_rounded, color: AppTheme.primaryColor, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'You have ${plan.name}',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textColor),
                  ),
                  if (exp != null)
                    Text(
                      'Until ${DateFormat.yMMMd().format(exp)}; a subscription renews by itself.',
                      style: TextStyle(fontSize: 12.5, color: AppTheme.greyColor),
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    }
    final l = plan.limits;
    final u = plan.usage;
    if (l.none) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your free plan',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textColor),
          ),
          const SizedBox(height: 8),
          if (l.groups case final n?) _usage('Grocery groups', u.groups, n),
          if (l.itemsPerGroup case final n?) _usage('Items in your fullest group', u.mostItemsInGroup, n),
          if (l.family case final n?) _usage('Family members', u.familyMembers, n),
          if (l.searchesPerMonth case final n?) _usage('Ask Nestiy searches this month', u.searchesThisMonth, n),
        ],
      ),
    );
  }

  Widget _usage(String label, int used, int limit) {
    final full = used >= limit;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(label, style: TextStyle(fontSize: 13, color: AppTheme.textColor)),
              ),
              Text(
                '$used of $limit',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: full ? AppTheme.warningAccent : AppTheme.greyColor),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: limit == 0 ? 1 : (used / limit).clamp(0, 1).toDouble(),
              minHeight: 5,
              backgroundColor: AppTheme.dividerColor,
              color: full ? AppTheme.warningAccent : AppTheme.primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  /// Free next to Pro, from the limits set on nestiy.com.
  Widget _compare() {
    final f = _free ?? const GroceryLimits();
    final p = _proLimits ?? const GroceryLimits();
    String v(int? n, [String unit = '']) => n == null ? 'Unlimited' : '$n$unit';
    final rows = [
      ('Family members', v(f.family), v(p.family)),
      ('Grocery groups', v(f.groups), v(p.groups)),
      ('Items in each group', v(f.itemsPerGroup), v(p.itemsPerGroup)),
      ('Ask Nestiy searches a month', v(f.searchesPerMonth), v(p.searchesPerMonth)),
      ('Pro in every Nestiy app', '—', '✓'),
    ];
    final head = TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppTheme.textColor);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      decoration: _card,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(flex: 5, child: Text('What you get', style: head)),
              Expanded(
                flex: 3,
                child: Text('Free', textAlign: TextAlign.center, style: head),
              ),
              Expanded(
                flex: 3,
                child: Text(
                  'Pro',
                  textAlign: TextAlign.center,
                  style: head.copyWith(color: AppTheme.primaryColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          for (final (label, free, pro) in rows) ...[
            Divider(height: 14, color: AppTheme.dividerColor),
            Row(
              children: [
                Expanded(
                  flex: 5,
                  child: Text(label, style: TextStyle(fontSize: 13, color: AppTheme.textColor)),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    free,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: AppTheme.greyColor),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: pro == '✓'
                      ? const Icon(Icons.check_rounded, size: 20, color: AppTheme.primaryColor)
                      : Text(
                          pro,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.primaryColor),
                        ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 6),
        ],
      ),
    );
  }

  Widget _option(StoreProduct product) {
    final yearly = product.id.endsWith('.yearly');
    final selected = _selected == product.id;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: ValueKey('option-${product.id}'),
        borderRadius: BorderRadius.circular(18),
        onTap: () => setState(() => _selected = product.id),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: _card.copyWith(
            color: selected ? AppTheme.primaryColor.withValues(alpha: 0.10) : AppTheme.white,
            border: Border.all(color: selected ? AppTheme.primaryColor : AppTheme.dividerColor, width: selected ? 2 : 1),
          ),
          child: Row(
            children: [
              Icon(
                selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                color: selected ? AppTheme.primaryColor : AppTheme.greyTint1,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      yearly ? 'Yearly' : 'Monthly',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textColor),
                    ),
                    Text(yearly ? 'Renews every year' : 'Renews every month', style: TextStyle(fontSize: 12, color: AppTheme.greyColor)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${product.price} / ${yearly ? 'year' : 'month'}',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppTheme.textColor),
                  ),
                  if (yearly)
                    Text(
                      'Best value',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.incomeColor),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
