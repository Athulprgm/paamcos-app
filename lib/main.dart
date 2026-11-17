import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multicred_agent/app.dart';
import 'package:multicred_agent/core/config/app_env.dart';

/// Entry point: `ProviderScope` + `kUseMockApi` toggle.
void main() {
  WidgetsFlutterBinding.ensureInitialized();

  debugPrint(
    'Multicred Field Agent • API mode: '
    '${kUseMockApi ? 'MOCK (in-memory MockAgentDatabase)' : 'LIVE (${AppEnv.baseUrl})'}',
  );

  runApp(const ProviderScope(child: MulticredAgentApp()));
}
