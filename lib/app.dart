import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:multicred_agent/core/router/app_router.dart';
import 'package:multicred_agent/core/theme/app_theme.dart';
import 'package:multicred_agent/core/theme/theme_provider.dart';

/// Root widget: Material 3 responsive theme + [GoRouter].
class MulticredAgentApp extends ConsumerWidget {
  const MulticredAgentApp({super.key}); 

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GoRouter router = ref.watch(routerProvider);
    final ThemeMode themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'Pristine Agro Agent',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      routerConfig: router,
      builder: (BuildContext context, Widget? child) {
        return ScrollConfiguration(
          behavior: const ScrollBehavior().copyWith(
            scrollbars: false,
            overscroll: false,
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
