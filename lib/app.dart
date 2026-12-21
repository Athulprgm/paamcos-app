import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:multicred_agent/core/localization/app_language.dart';
import 'package:multicred_agent/core/localization/app_localizations.dart';
import 'package:multicred_agent/core/localization/locale_provider.dart';
import 'package:multicred_agent/core/router/app_router.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/services/push_notification_service.dart';
import 'package:multicred_agent/core/theme/app_theme.dart';
import 'package:multicred_agent/core/theme/theme_provider.dart';
import 'package:multicred_agent/features/auth/data/models/agent_user_model.dart';
import 'package:multicred_agent/features/auth/providers/auth_notifier.dart';
import 'package:multicred_agent/features/commissions/providers/commissions_provider.dart';
import 'package:multicred_agent/features/dashboard/providers/dashboard_provider.dart';
import 'package:multicred_agent/features/leads/providers/leads_provider.dart';
import 'package:multicred_agent/features/notifications/providers/notifications_notifier.dart';

/// Root widget: Material 3 responsive theme + [GoRouter].
class MulticredAgentApp extends ConsumerStatefulWidget {
  const MulticredAgentApp({super.key});

  @override
  ConsumerState<MulticredAgentApp> createState() => _MulticredAgentAppState();
}

class _MulticredAgentAppState extends ConsumerState<MulticredAgentApp> {
  StreamSubscription<String>? _navSubscription;
  StreamSubscription<RemoteMessage>? _foregroundSubscription;

  @override
  void initState() {
    super.initState();
    _navSubscription = notificationNavigationStream.stream.listen(_navigateToRoute);
    _foregroundSubscription =
        foregroundNotificationStream.stream.listen(_onForegroundMessage);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final AgentUser? agent = ref.read(authNotifierProvider).valueOrNull;
      if (agent != null && agent.isActive) {
        final String? pending =
            PushNotificationService.instance.consumePendingRoute();
        if (pending != null) {
          _navigateToRoute(pending);
        }
      }
    });
  }

  void _navigateToRoute(String route) {
    final AgentUser? agent = ref.read(authNotifierProvider).valueOrNull;
    if (agent == null || !agent.isActive) return;

    final String target = route.startsWith('/') ? route : RouteNames.notifications;
    ref.invalidate(notificationsNotifierProvider);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      try {
        ref.read(routerProvider).push(target);
      } catch (_) {
        ref.read(routerProvider).push(RouteNames.notifications);
      }
    });
  }

  void _onForegroundMessage(RemoteMessage message) {
    ref.invalidate(notificationsNotifierProvider);
    ref.invalidate(dashboardSummaryProvider);

    final String category = message.data['category']?.toString() ?? '';
    if (category == 'commissions') {
      ref.invalidate(commissionOverviewProvider);
      ref.invalidate(commissionsListProvider);
    } else if (category == 'leads') {
      ref.invalidate(leadsListProvider);
    }
  }

  @override
  void dispose() {
    _navSubscription?.cancel();
    _foregroundSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final GoRouter router = ref.watch(routerProvider);
    final ThemeMode themeMode = ref.watch(themeModeProvider);
    final AppLanguage appLanguage = ref.watch(appLanguageProvider);
    final Locale locale = ref.watch(localeProvider);

    ref.listen<AsyncValue<AgentUser?>>(
      authNotifierProvider,
      (_, AsyncValue<AgentUser?> next) {
        final AgentUser? agent = next.valueOrNull;
        if (agent != null && agent.isActive) {
          final String? pending =
              PushNotificationService.instance.consumePendingRoute();
          if (pending != null) {
            _navigateToRoute(pending);
          }
        }
      },
    );

    return MaterialApp.router(
      title: 'Pristine Agro Agent',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      locale: locale,
      supportedLocales: const <Locale>[
        Locale('en', 'US'),
        Locale('ml', 'IN'),
      ],
      localizationsDelegates: <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegateFor(appLanguage),
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
      builder: (BuildContext context, Widget? child) {
        final ThemeData theme = Theme.of(context);
        final bool isDark = theme.brightness == Brightness.dark;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
            statusBarIconBrightness:
                isDark ? Brightness.light : Brightness.dark,
            systemNavigationBarColor: theme.scaffoldBackgroundColor,
            systemNavigationBarIconBrightness:
                isDark ? Brightness.light : Brightness.dark,
          ),
          child: ScrollConfiguration(
            behavior: const ScrollBehavior().copyWith(
              scrollbars: false,
              overscroll: false,
            ),
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
    );
  }
}
