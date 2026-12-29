// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/presentation/shell/app_shell.dart';
import 'package:ember_audio/features/splash/presentation/pages/splash_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

/// Typed application routes.
abstract final class AppRoutes {
  /// Splash screen route.
  static const String splash = '/splash';

  /// Application home shell.
  static const String home = '/';

  /// Now playing full screen.
  static const String nowPlaying = '/now-playing';
}

/// Global key for the root [Navigator] used by [GoRouter].
///
/// Exposed for service-layer navigation (e.g., pushing a track picker when
/// a shared .lrc file is received).
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

/// Observer to track if the root navigator has pushed pages.
class AppNavigatorObserver extends NavigatorObserver {
  /// Value notifier exposing whether there is a pushed route on top of the root.
  final ValueNotifier<bool> canPopNotifier = ValueNotifier<bool>(false);
  final List<Route<dynamic>> _routes = [];

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    _routes.add(route);
    _update();
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    _routes.remove(route);
    _update();
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didRemove(route, previousRoute);
    _routes.remove(route);
    _update();
  }

  void _update() {
    canPopNotifier.value = _routes.length > 1;
  }
}

final AppNavigatorObserver appNavigatorObserver = AppNavigatorObserver();

final GoRouter appRouter = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: AppRoutes.splash,
  observers: [appNavigatorObserver],
  routes: [
    GoRoute(
      path: AppRoutes.splash,
      builder: (context, state) => const SplashPage(),
    ),
    GoRoute(
      path: AppRoutes.home,
      builder: (context, state) => const AppShell(),
    ),
  ],
);

/// Creates the application [GoRouter].
GoRouter createRouter() => appRouter;
