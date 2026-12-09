import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

import 'core/config/app_config.dart';
import 'core/network/provider_retry.dart';
import 'core/utils/app_logger.dart';
import 'features/log_viewer/presentation/widgets/api_log_bubble.dart';
import 'features/log_viewer/presentation/widgets/log_viewer_tap_trigger.dart';
import 'features/log_viewer/presentation/widgets/popup_route_observer.dart';

void main() {
  runZonedGuarded(
    () {
      WidgetsFlutterBinding.ensureInitialized();
      checkApiBaseUrl(AppConfig.apiBaseUrl);
      FlutterError.onError = (details) {
        FlutterError.presentError(details);
        final error = _unwrap(details.exception);
        AppLogger.e('Flutter', error.toString(), error, details.stack);
      };
      runApp(const ProviderScope(retry: providerRetry, child: MyApp()));
    },
    (error, stack) {
      final cause = _unwrap(error);
      AppLogger.e('Uncaught', cause.toString(), cause, stack);
    },
  );
}

// Riverpod wraps the real error in a ProviderException when a widget calls
// requireValue on a failed provider; log the cause, not the wrapper.
Object _unwrap(Object error) =>
    error is ProviderException ? _unwrap(error.exception) : error;

final _navigatorKey = GlobalKey<NavigatorState>();
final _popupRouteObserver = PopupRouteObserver();

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      navigatorKey: _navigatorKey,
      navigatorObservers: [_popupRouteObserver],
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.deepPurple)),
      builder: (context, child) => ApiLogBubble(
        navigatorKey: _navigatorKey,
        popupObserver: _popupRouteObserver,
        child: child!,
      ),
      home: const Scaffold(
        body: Center(child: LogViewerTapTrigger(child: FlutterLogo(size: 96))),
      ),
    );
  }
}
