import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../network/auth/auth_status.dart';
import 'app_paths.dart';

/// Paths a signed-out user may open.
const publicPaths = {AppPaths.login};

/// The status the router acts on: null while it is unknown, and signed out
/// when reading it failed.
AuthStatus? routingStatus(AsyncValue<AuthStatus>? status) => switch (status) {
  null => null,
  AsyncError() => AuthStatus.unauthenticated,
  _ => status.value,
};

/// Returns where the router must send the user who asked for [location], or
/// null to let them in.
///
/// The original location travels in the `from` query parameter, so the user
/// lands where they were heading once the status is known or they sign in.
String? resolveRedirect(AsyncValue<AuthStatus> status, Uri location) {
  final path = location.path;
  final known = routingStatus(status);
  if (known == null) {
    return path == AppPaths.splash
        ? null
        : _withFrom(AppPaths.splash, location);
  }
  final signedIn = known == AuthStatus.authenticated;
  if (path == AppPaths.splash) {
    return _safeFrom(location) ?? (signedIn ? AppPaths.home : AppPaths.login);
  }
  if (publicPaths.contains(path)) {
    return signedIn ? _safeFrom(location) ?? AppPaths.home : null;
  }
  return signedIn ? null : _withFrom(AppPaths.login, location);
}

String _withFrom(String path, Uri location) =>
    Uri(path: path, queryParameters: {'from': location.toString()}).toString();

/// Accepts only a path inside the app, so a deep link cannot send the user to
/// another site after sign-in.
String? _safeFrom(Uri location) {
  final from = location.queryParameters['from'];
  if (from == null || !from.startsWith('/') || from.startsWith('//')) {
    return null;
  }
  final uri = Uri.tryParse(from);
  if (uri == null || uri.hasScheme || uri.hasAuthority) return null;
  return from;
}
