import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hayatuk/core/config/app_config.dart';
import 'package:hayatuk/core/fcm/web_push_policy.dart';
import 'package:hayatuk/core/permissions/permission_gate.dart';
import 'package:hayatuk/core/router/app_router.dart';
import 'package:hayatuk/features/user/presentation/user_providers.dart';
import 'package:hayatuk/l10n/generated/app_localizations.dart';
import 'package:hayatuk/main.dart';

class FcmService {
  final Ref ref;

  bool _initialized = false;
  StreamSubscription<String>? _onTokenRefreshSub;
  StreamSubscription<RemoteMessage>? _onMessageSub;
  StreamSubscription<RemoteMessage>? _onMessageOpenedAppSub;

  FcmService(this.ref);

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    final messaging = FirebaseMessaging.instance;
    if (kIsWeb) return _initializeWeb(messaging);

    final result = await PermissionGate.serialize(() async {
      final before = await messaging.getNotificationSettings();
      final after = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      return (before: before, after: after);
    });

    final userController = ref.read(userControllerProvider.notifier);

    if (!_isGranted(result.after.authorizationStatus)) {
      _initialized = false;
      await userController.disableDonorStatusIfActive();
      return;
    }

    await _subscribe(messaging);
  }

  /// On the web the permission prompt must come from a tap (Safari), so this
  /// never asks: it subscribes, shows the banner, or switches donor status off.
  Future<void> _initializeWeb(FirebaseMessaging messaging) async {
    final settings = await messaging.getNotificationSettings();
    switch (webPushActionFor(settings.authorizationStatus)) {
      case WebPushAction.subscribe:
        ref.read(webPushPromptProvider.notifier).hide();
        try {
          await _subscribe(messaging);
        } catch (e) {
          // getToken fails on the web for real reasons (wrong VAPID key,
          // service worker not served, iOS push service). Stay "not set up",
          // so ensureEnabled returns false and the donor switch stays off.
          _initialized = false;
          debugPrint('FCM web subscribe failed: $e');
        }
      case WebPushAction.prompt:
        _initialized = false;
        ref.read(webPushPromptProvider.notifier).show();
      case WebPushAction.disableDonor:
        _initialized = false;
        ref.read(webPushPromptProvider.notifier).hide();
        await ref
            .read(userControllerProvider.notifier)
            .disableDonorStatusIfActive();
    }
  }

  /// Sends the device token to the server and listens for messages.
  Future<void> _subscribe(FirebaseMessaging messaging) async {
    // Get the token and send to backend
    final token = await messaging.getToken(
      vapidKey: kIsWeb ? AppConfig.fcmVapidKey : null,
    );
    if (token != null) {
      ref.read(userControllerProvider.notifier).updateFcmToken(token);
    }

    // Listen for token refresh
    _onTokenRefreshSub = messaging.onTokenRefresh.listen((newToken) {
      ref.read(userControllerProvider.notifier).updateFcmToken(newToken);
    });

    // Foreground messages — app is open
    _onMessageSub = FirebaseMessaging.onMessage.listen(
      _handleForegroundMessage,
    );

    // App opened from a notification tap (was in background)
    _onMessageOpenedAppSub = FirebaseMessaging.onMessageOpenedApp.listen(
      _handleNotificationTap,
    );

    // App was launched by tapping a notification (was killed)
    final initialMessage = await messaging.getInitialMessage();
    if (initialMessage != null) {
      // Defer until after the first frame so the router is ready
      Future.delayed(
        Duration.zero,
        () => _handleNotificationTap(initialMessage),
      );
    }
  }

  Future<bool> ensureEnabled() async {
    final messaging = FirebaseMessaging.instance;
    if (kIsWeb) return _ensureEnabledWeb(messaging);
    final settings = await PermissionGate.serialize(() async {
      final current = await messaging.getNotificationSettings();
      if (current.authorizationStatus != AuthorizationStatus.notDetermined) {
        return current;
      }
      return messaging.requestPermission(alert: true, badge: true, sound: true);
    });

    if (!_isGranted(settings.authorizationStatus)) return false;

    await initialize();
    return _initialized;
  }

  /// Called from a tap. Safari drops the prompt if anything is awaited
  /// before it, so requestPermission is the first await here.
  Future<bool> _ensureEnabledWeb(FirebaseMessaging messaging) async {
    final settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    ref.read(webPushPromptProvider.notifier).hide();
    if (!_isGranted(settings.authorizationStatus)) {
      await ref
          .read(userControllerProvider.notifier)
          .disableDonorStatusIfActive();
      return false;
    }
    await initialize();
    return _initialized;
  }

  bool _isGranted(AuthorizationStatus status) {
    return status == AuthorizationStatus.authorized ||
        status == AuthorizationStatus.provisional;
  }

  Future<void> dispose() async {
    await _onTokenRefreshSub?.cancel();
    await _onMessageSub?.cancel();
    await _onMessageOpenedAppSub?.cancel();
    _onTokenRefreshSub = null;
    _onMessageSub = null;
    _onMessageOpenedAppSub = null;
    _initialized = false;
  }

  void _handleForegroundMessage(RemoteMessage message) {
    final messenger = scaffoldMessengerKey.currentState;
    if (messenger == null) return;

    final l10n = AppLocalizations.of(messenger.context)!;
    final requestId = message.data['request_id'];
    final title = message.notification?.title ?? l10n.newBloodRequest;
    final body = message.notification?.body ?? '';

    messenger.showSnackBar(
      SnackBar(
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            if (body.isNotEmpty) Text(body),
          ],
        ),
        action: requestId != null
            ? SnackBarAction(
                label: l10n.view,
                onPressed: () {
                  ref.read(routerProvider).push('/requests/$requestId/detail');
                },
              )
            : null,
        duration: const Duration(seconds: 8),
      ),
    );
  }

  void _handleNotificationTap(RemoteMessage message) {
    final requestId = message.data['request_id'];
    if (requestId == null) return;
    ref.read(routerProvider).push('/requests/$requestId/detail');
  }
}

final fcmServiceProvider = Provider<FcmService>((ref) {
  return FcmService(ref);
});
