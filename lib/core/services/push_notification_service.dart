import 'dart:async';

import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multicred_agent/core/network/api_endpoints.dart';

/// Stream controller for handling route navigation triggered by notification clicks.
final notificationNavigationStream = StreamController<String>.broadcast();

/// Stream controller notified whenever an FCM message arrives while app is in foreground.
final foregroundNotificationStream = StreamController<RemoteMessage>.broadcast();

/// Top-level background message handler for FCM.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  debugPrint(
    'Handling background message: ${message.messageId} - ${message.notification?.title}',
  );
}

/// Provider for the [PushNotificationService].
final pushNotificationServiceProvider = Provider<PushNotificationService>((ref) {
  return PushNotificationService.instance;
});

class PushNotificationService {
  PushNotificationService._internal();

  static final PushNotificationService instance =
      PushNotificationService._internal();

  factory PushNotificationService() => instance;

  FirebaseMessaging get _messaging => FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'high_importance_channel',
    'High Importance Notifications',
    description:
        'Alerts for commissions, lead conversions, deposits, and career updates.',
    importance: Importance.high,
  );

  bool _initialized = false;
  String? _cachedFcmToken;
  String? _pendingInitialRoute;
  StreamSubscription<String>? _tokenRefreshSubscription;
  Dio? _activeDio;
  bool _isMockMode = true;

  /// Consumes any deep-link route captured from a cold-start notification tap.
  String? consumePendingRoute() {
    final String? route = _pendingInitialRoute;
    _pendingInitialRoute = null;
    return route;
  }

  /// Initializes FCM and Local Notifications setup.
  Future<void> initialize() async {
    if (_initialized) return;

    // 1. Request Permission
    final NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    debugPrint(
      'User notification permission status: ${settings.authorizationStatus}',
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional) {
      // 2. Setup Android notification channel for local notifications
      await _localNotifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(_channel);

      // 3. Initialize Local Notifications Plugin
      const AndroidInitializationSettings androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      const InitializationSettings initSettings = InitializationSettings(
        android: androidSettings,
        iOS: DarwinInitializationSettings(),
      );

      await _localNotifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: (NotificationResponse details) {
          _handleNotificationClickPayload(details.payload);
        },
      );

      // 4. Set Foreground Notification Presentation Options for iOS
      await _messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      // 5. Setup foreground notification listener
      FirebaseMessaging.onMessage.listen(_showForegroundNotification);

      // 6. Setup background/terminated tap listeners
      FirebaseMessaging.onMessageOpenedApp.listen(_onMessageOpenedApp);

      // Check if app was opened from a terminated state notification
      final RemoteMessage? initialMessage =
          await _messaging.getInitialMessage();
      if (initialMessage != null) {
        _captureInitialOrEmitRoute(initialMessage);
      }

      // 7. Listen to FCM token refreshes
      await _setupTokenRefreshListener();

      _initialized = true;
    }
  }

  /// Fetches the current FCM token.
  Future<String?> getFcmToken() async {
    try {
      final String? token = await _messaging.getToken();
      if (token != null && token.isNotEmpty) {
        _cachedFcmToken = token;
      }
      debugPrint('FCM DEVICE TOKEN fetched (${token != null ? 'present' : 'null'})');
      return token;
    } catch (e) {
      debugPrint('Error getting FCM token: $e');
      return null;
    }
  }

  Future<void> _setupTokenRefreshListener() async {
    await getFcmToken();
    _tokenRefreshSubscription ??=
        _messaging.onTokenRefresh.listen((String newToken) async {
      _cachedFcmToken = newToken;
      debugPrint('FCM Token Refreshed');
      final Dio? dio = _activeDio;
      if (dio != null && !_isMockMode && !kIsWeb && newToken.isNotEmpty) {
        await _postDeviceToken(dio, newToken);
      }
    });
  }

  /// Registers the current device's FCM token with the Laravel backend.
  Future<void> syncTokenWithBackend({
    required Dio dio,
    required bool isMock,
  }) async {
    _activeDio = dio;
    _isMockMode = isMock;

    if (isMock || kIsWeb) return;

    try {
      if (!_initialized) {
        try {
          await initialize();
        } catch (_) {
          // Firebase may not be initialized in unit tests; fail gracefully.
        }
      }

      final String? token = await getFcmToken();
      if (token == null || token.isEmpty) return;

      await _postDeviceToken(dio, token);
    } catch (e) {
      debugPrint('Failed to sync FCM token with backend: $e');
    }
  }

  /// Clears active backend sync bindings without making a network call (e.g. on HTTP 401 forceLogout).
  void clearActiveSession() {
    _activeDio = null;
    _isMockMode = true;
  }

  /// Unregisters the device's FCM token from the Laravel backend on logout.
  Future<void> unregisterTokenFromBackend({
    required Dio dio,
    required bool isMock,
  }) async {
    _activeDio = null;
    _isMockMode = true;

    if (isMock || kIsWeb) return;

    try {
      final String? token = _cachedFcmToken ?? await getFcmToken();
      if (token == null || token.isEmpty) return;

      await dio.post<dynamic>(
        ApiEndpoints.deviceTokensUnregister,
        data: <String, dynamic>{'token': token},
      );
    } catch (e) {
      debugPrint('Failed to unregister FCM token: $e');
    }
  }

  Future<void> _postDeviceToken(Dio dio, String token) async {
    final String platform = switch (defaultTargetPlatform) {
      TargetPlatform.iOS => 'ios',
      _ => 'android',
    };

    try {
      await dio.post<dynamic>(
        ApiEndpoints.deviceTokens,
        data: <String, dynamic>{
          'token': token,
          'platform': platform,
        },
      );
    } catch (e) {
      debugPrint('Error posting device token to backend: $e');
    }
  }

  /// Display heads-up notification when app is in foreground and notify listeners.
  void _showForegroundNotification(RemoteMessage message) {
    foregroundNotificationStream.add(message);

    final RemoteNotification? notification = message.notification;
    final String? title =
        notification?.title ?? message.data['title']?.toString();
    final String? body = notification?.body ?? message.data['body']?.toString();

    if ((title != null || body != null) && !kIsWeb) {
      final String? route =
          message.data['link_route']?.toString() ?? message.data['route']?.toString();

      _localNotifications.show(
        notification?.hashCode ?? DateTime.now().millisecondsSinceEpoch ~/ 1000,
        title ?? 'Pristine Agro',
        body ?? '',
        NotificationDetails(
          android: AndroidNotificationDetails(
            _channel.id,
            _channel.name,
            channelDescription: _channel.description,
            icon: '@mipmap/ic_launcher',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        payload: (route != null && route.isNotEmpty) ? route : '/notifications',
      );
    }
  }

  /// Triggers a test notification locally to verify system notification display works.
  Future<void> sendTestNotification() async {
    if (!kIsWeb) {
      await _localNotifications.show(
        999,
        'Pristine Agro Notification',
        'Push notification system is connected and working!',
        NotificationDetails(
          android: AndroidNotificationDetails(
            _channel.id,
            _channel.name,
            channelDescription: _channel.description,
            icon: '@mipmap/ic_launcher',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        payload: '/notifications',
      );
    }
  }

  void _captureInitialOrEmitRoute(RemoteMessage message) {
    final String? route =
        message.data['link_route']?.toString() ?? message.data['route']?.toString();
    final String target =
        (route != null && route.startsWith('/')) ? route : '/notifications';
    _pendingInitialRoute = target;
    notificationNavigationStream.add(target);
  }

  /// Handles user tapping notification when app is in background/terminated
  void _onMessageOpenedApp(RemoteMessage message) {
    debugPrint('App opened from FCM notification: ${message.data}');
    final String? route =
        message.data['link_route']?.toString() ?? message.data['route']?.toString();
    if (route != null && route.startsWith('/')) {
      notificationNavigationStream.add(route);
    } else {
      notificationNavigationStream.add('/notifications');
    }
  }

  void _handleNotificationClickPayload(String? payload) {
    debugPrint('Notification clicked with payload: $payload');
    if (payload != null && payload.startsWith('/')) {
      notificationNavigationStream.add(payload);
    }
  }
}
