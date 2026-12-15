import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

import 'core/config/app_config.dart';
import 'core/network/provider_retry.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/app_logger.dart';
import 'features/log_viewer/presentation/widgets/api_log_bubble.dart';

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

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Flutter Demo',
      routerConfig: ref.watch(appRouterProvider),
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.light,
      builder: (context, child) => ApiLogBubble(
        navigatorKey: rootNavigatorKey,
        popupObserver: popupRouteObserver,
        child: child!,
      ),
    );
  }
}
