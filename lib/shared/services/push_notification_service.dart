import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:app_badge_plus/app_badge_plus.dart';

import '../../firebase_options.dart';
import '../../routes/app_routes.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

class PushNotificationService extends GetxService with WidgetsBindingObserver {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  StreamSubscription<User?>? _authSubscription;
  StreamSubscription<RemoteMessage>? _onMessageOpenedSubscription;

  String? _currentTopic;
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

    await _messaging.getToken();

    _authSubscription = FirebaseAuth.instance.authStateChanges().listen((user) {
      unawaited(_onAuthChanged(user));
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

  Future<void> _onAuthChanged(User? user) async {
    if (user == null) {
      await _unsubscribeCurrentTopic();
      return;
    }

    await _subscribeToUserTopic(user.uid);
    _flushPendingPayload();
  }

  Future<void> _subscribeToUserTopic(String uid) async {
    if (_currentTopic == uid) return;

    if (_currentTopic != null && _currentTopic != uid) {
      await _messaging.unsubscribeFromTopic(_currentTopic!);
    }

    await _messaging.subscribeToTopic(uid);
    _currentTopic = uid;
  }

  Future<void> _unsubscribeCurrentTopic() async {
    if (_currentTopic == null) return;

    await _messaging.unsubscribeFromTopic(_currentTopic!);
    _currentTopic = null;
  }

  void _openProductFromPayload(Map<String, dynamic> payload) {
    final itemId = _extractValue(payload, ['itemId', 'productId', 'id']);
    final qrCode = _extractValue(payload, ['qrCode', 'qr', 'code']);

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

    if (FirebaseAuth.instance.currentUser == null) {
      return;
    }

    if (Get.key.currentState == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _flushPendingPayload();
      });
      return;
    }

    _pendingPayload = null;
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
    _authSubscription?.cancel();
    _onMessageOpenedSubscription?.cancel();
    super.onClose();
  }
}
