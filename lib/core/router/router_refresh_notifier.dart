import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../network/auth/auth_status_controller.dart';
import 'route_redirect.dart';

part 'router_refresh_notifier.g.dart';

/// Tells `GoRouter` to run its redirect again.
class RouterRefreshNotifier extends ChangeNotifier {
  void refresh() => notifyListeners();
}

/// Refreshes the router only when the status it routes on changes, so the
/// same status set twice does not rebuild the navigation stack.
// Kept alive because the router it drives lives as long as the app.
@Riverpod(keepAlive: true)
RouterRefreshNotifier routerRefresh(Ref ref) {
  final notifier = RouterRefreshNotifier();
  ref.listen(authStatusControllerProvider, (previous, next) {
    if (routingStatus(previous) != routingStatus(next)) notifier.refresh();
  });
  ref.onDispose(notifier.dispose);
  return notifier;
}
