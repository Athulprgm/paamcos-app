import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:multicred_agent/core/router/route_names.dart';

/// Extension on [BuildContext] for safe GoRouter navigation without crashes.
extension SafeNavigationExtension on BuildContext {
  /// Safely pops the current route if possible. If no route can be popped
  /// (e.g. entry via direct URL or web refresh), navigates to [fallbackRoute].
  void safePop([String fallbackRoute = RouteNames.dashboard]) {
    if (canPop()) {
      pop();
    } else {
      go(fallbackRoute);
    }
  }
}
