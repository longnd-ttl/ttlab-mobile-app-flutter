import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'app_paths.dart';
import 'pages/home_placeholder_page.dart';
import 'pages/login_placeholder_page.dart';
import 'pages/splash_page.dart';

part 'app_routes.g.dart';

@TypedGoRoute<HomeRoute>(path: AppPaths.home)
class HomeRoute extends GoRouteData with $HomeRoute {
  const HomeRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const HomePlaceholderPage();
}

@TypedGoRoute<LoginRoute>(path: AppPaths.login)
class LoginRoute extends GoRouteData with $LoginRoute {
  const LoginRoute({this.from});

  /// Where to go back to once signed in.
  final String? from;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const LoginPlaceholderPage();
}

@TypedGoRoute<SplashRoute>(path: AppPaths.splash)
class SplashRoute extends GoRouteData with $SplashRoute {
  const SplashRoute({this.from});

  /// Where to go once the auth status is known.
  final String? from;

  @override
  Widget build(BuildContext context, GoRouterState state) => const SplashPage();
}
