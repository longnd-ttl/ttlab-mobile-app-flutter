import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/log_viewer/presentation/widgets/popup_route_observer.dart';
import '../network/auth/auth_status_controller.dart';
import 'app_paths.dart';
import 'app_routes.dart';
import 'route_redirect.dart';
import 'router_refresh_notifier.dart';

part 'app_router.g.dart';

/// The navigator of every route. Widgets above it, such as the API log
/// bubble in `MaterialApp.builder`, push screens through it.
final rootNavigatorKey = GlobalKey<NavigatorState>();
final popupRouteObserver = PopupRouteObserver();

// Kept alive because a rebuilt GoRouter would lose the navigation stack.
@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    observers: [popupRouteObserver],
    initialLocation: AppPaths.home,
    refreshListenable: ref.watch(routerRefreshProvider),
    redirect: (_, state) =>
        resolveRedirect(ref.read(authStatusControllerProvider), state.uri),
    onException: (_, _, router) => router.go(AppPaths.home),
    routes: $appRoutes,
  );
  ref.onDispose(router.dispose);
  return router;
}
