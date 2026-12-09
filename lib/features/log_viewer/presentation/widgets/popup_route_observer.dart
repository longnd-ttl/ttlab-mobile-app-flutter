import 'package:flutter/widgets.dart';

/// Tells whether a popup route (dialog, bottom sheet, menu) is open, so the
/// API log bubble, which sits above the navigator, can step out of its way.
class PopupRouteObserver extends NavigatorObserver with ChangeNotifier {
  var _openPopups = 0;

  bool get hasPopup => _openPopups > 0;

  void _change(Route<dynamic>? route, int by) {
    if (route is! PopupRoute) return;
    _openPopups += by;
    notifyListeners();
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _change(route, 1);

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _change(route, -1);

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _change(route, -1);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    _change(oldRoute, -1);
    _change(newRoute, 1);
  }
}
