import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multicred_agent/app.dart';
import 'package:multicred_agent/core/config/app_env.dart';
import 'package:multicred_agent/core/services/push_notification_service.dart';

/// Entry point: `ProviderScope` + `kUseMockApi` toggle.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  debugPrint(
    'Multicred Field Agent • API mode: '
    '${kUseMockApi ? 'MOCK (in-memory MockAgentDatabase)' : 'LIVE (${AppEnv.baseUrl})'}',
  );

  // 1. Run Flutter app immediately so the native splash screen is dismissed right away
  runApp(const ProviderScope(child: MulticredAgentApp()));

  // 2. Asynchronously initialize Firebase & Push Notifications with strict timeout so startup is never blocked
  unawaited(_initializeServices());
}

Future<void> _initializeServices() async {
  try {
    await Firebase.initializeApp().timeout(const Duration(seconds: 3));
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    final pushService = PushNotificationService();
    await pushService.initialize().timeout(const Duration(seconds: 3));
  } catch (e) {
    debugPrint('Firebase/Push notification initialization skipped or timed out: $e');
  }
}
