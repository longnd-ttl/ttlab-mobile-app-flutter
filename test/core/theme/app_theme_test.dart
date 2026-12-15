import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tllab_mobile_app_flutter/core/theme/app_colors.dart';
import 'package:tllab_mobile_app_flutter/core/theme/app_theme.dart';

void main() {
  group('R6 - themes are built from AppColors', () {
    test('light theme exposes AppColors.light with a light color scheme', () {
      final theme = AppTheme.light();

      expect(theme.extension<AppColors>(), AppColors.light);
      expect(theme.colorScheme.brightness, Brightness.light);
    });

    test('dark theme exposes AppColors.dark with a dark color scheme', () {
      final theme = AppTheme.dark();

      expect(theme.extension<AppColors>(), AppColors.dark);
      expect(theme.colorScheme.brightness, Brightness.dark);
    });

    test('color scheme takes its colors from the AppColors roles', () {
      const colors = AppColors.light;

      final scheme = AppTheme.light().colorScheme;

      expect(scheme.primary, colors.primary);
      expect(scheme.onPrimary, colors.onPrimary);
      expect(scheme.error, colors.danger);
      expect(scheme.onError, colors.onDanger);
      expect(scheme.surface, colors.surface);
      expect(scheme.onSurface, colors.textPrimary);
      expect(scheme.outline, colors.border);
      expect(scheme.scrim, colors.scrim);
    });

    test('scaffold background uses the background role', () {
      final theme = AppTheme.light();

      expect(theme.scaffoldBackgroundColor, AppColors.light.background);
    });
  });

  group('R7 - switching between light and dark', () {
    test('lerp returns the start colors at 0 and the end colors at 1', () {
      expect(AppColors.light.lerp(AppColors.dark, 0), AppColors.light);
      expect(AppColors.light.lerp(AppColors.dark, 1), AppColors.dark);
    });

    test('lerp blends every role halfway at 0.5', () {
      final half = AppColors.light.lerp(AppColors.dark, 0.5);

      expect(
        half.primary,
        Color.lerp(AppColors.light.primary, AppColors.dark.primary, 0.5),
      );
      expect(
        half.scrim,
        Color.lerp(AppColors.light.scrim, AppColors.dark.scrim, 0.5),
      );
    });

    test('lerp keeps the current colors when the other theme has none', () {
      expect(AppColors.light.lerp(null, 0.5), AppColors.light);
    });
  });
}
