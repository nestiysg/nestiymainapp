import 'dart:async';
import 'dart:io' show Platform;

import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:app_badge_plus/app_badge_plus.dart';

import '../../api/api_client.dart';
import '../../firebase_options.dart';
import '../../modules/auth/services/auth_service.dart';
import '../../routes/app_routes.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

class PushNotificationService extends GetxService with WidgetsBindingObserver {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  StreamSubscription<String>? _tokenRefreshSubscription;
  StreamSubscription<RemoteMessage>? _onMessageOpenedSubscription;

  AuthService get _auth => Get.find<AuthService>();
  ApiClient get _api => Get.find<ApiClient>();

  // The phone's push address as last sent to nestiy.com.
  String? _registeredToken;
  Map<String, dynamic>? _pendingPayload;

  Future<PushNotificationService> init() async {
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    WidgetsBinding.instance.addObserver(this);

    await _messaging.setAutoInitEnabled(true);
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    await _clearAppBadge();

    unawaited(_dropOldTopic());

    // nestiy.com sends notifications to this phone's push address, which
    // it learns when someone signs in (and forgets on sign-out).
    _auth.onSignIn(() async {
      await _register();
      _flushPendingPayload();
    });
    _auth.beforeSignOut(_unregister);
    if (_auth.signedIn) unawaited(_register());
    _tokenRefreshSubscription = _messaging.onTokenRefresh.listen((_) {
      if (_auth.signedIn) unawaited(_register());
    });

    _onMessageOpenedSubscription = FirebaseMessaging.onMessageOpenedApp.listen((
      message,
    ) {
      _openProductFromPayload(message.data);
    });

    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      _openProductFromPayload(initialMessage.data);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _flushPendingPayload();
    });

    return this;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_clearAppBadge());
    }
  }

  Future<void> _register() async {
    try {
      final token = await _messaging.getToken();
      if (token == null) return;
      await _api.post('push', 'register', {
        'token': token,
        'platform': Platform.isIOS ? 'ios' : 'android',
      });
      _registeredToken = token;
    } catch (_) {
      // Tried again at the next sign-in, start-up or token refresh.
    }
  }

  Future<void> _unregister() async {
    final token = _registeredToken ?? await _messaging.getToken().catchError((_) => null);
    if (token == null) return;
    try {
      await _api.post('push', 'unregister', {'token': token});
    } catch (_) {
      // The server also drops addresses that stop working.
    }
    _registeredToken = null;
  }

  // Version 1 got notifications through a topic named after the Firebase
  // user; nestiy.com sends to the phone directly, so leave that topic.
  Future<void> _dropOldTopic() async {
    try {
      final old = await fb.FirebaseAuth.instance
          .authStateChanges()
          .first
          .timeout(const Duration(seconds: 5));
      if (old != null) await _messaging.unsubscribeFromTopic(old.uid);
    } catch (_) {
      // Best-effort.
    }
  }

  void _openProductFromPayload(Map<String, dynamic> payload) {
    final itemId = _extractValue(payload, ['itemId', 'productId', 'id']);
    final qrCode = _extractValue(payload, ['qrCode', 'qr', 'code']);

    // "Running out soon" for several items opens the shopping list.
    if (payload['type'] == 'shopping_list') {
      _pendingPayload = {'type': 'shopping_list'};
      _flushPendingPayload();
      return;
    }
    if (itemId == null && qrCode == null) return;

    _pendingPayload = {
      'itemId': itemId,
      'qrCode': qrCode,
      ...payload,
      'source': 'notification',
    };

    _flushPendingPayload();
  }

  void _flushPendingPayload() {
    final payload = _pendingPayload;
    if (payload == null) return;

    if (!_auth.signedIn) {
      return;
    }

    if (Get.key.currentState == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _flushPendingPayload();
      });
      return;
    }

    _pendingPayload = null;
    if (payload['type'] == 'shopping_list') {
      Get.toNamed(Routes.CATEGORY_LOW_STOCK);
      return;
    }
    Get.toNamed(Routes.SCAN_RESULT, arguments: payload);
  }

  String? _extractValue(Map<String, dynamic> payload, List<String> keys) {
    for (final key in keys) {
      final value = payload[key];
      if (value == null) continue;
      final parsed = value.toString().trim();
      if (parsed.isNotEmpty) return parsed;
    }
    return null;
  }

  Future<void> _clearAppBadge() async {
    try {
      await AppBadgePlus.updateBadge(0);
    } catch (_) {
      // Badge support varies by platform/launcher; ignore failures.
    }
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _tokenRefreshSubscription?.cancel();
    _onMessageOpenedSubscription?.cancel();
    super.onClose();
  }
}
