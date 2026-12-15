import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Builds the app themes from [AppColors], so Material widgets that pick their
/// own colors (buttons, dialogs, inputs) follow the same roles as our widgets.
abstract final class AppTheme {
  static ThemeData light() => _build(AppColors.light, Brightness.light);

  static ThemeData dark() => _build(AppColors.dark, Brightness.dark);

  static ThemeData _build(AppColors colors, Brightness brightness) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: colors.primary,
      onPrimary: colors.onPrimary,
      primaryContainer: colors.primaryContainer,
      onPrimaryContainer: colors.onPrimaryContainer,
      secondary: colors.primary,
      onSecondary: colors.onPrimary,
      error: colors.danger,
      onError: colors.onDanger,
      surface: colors.surface,
      onSurface: colors.textPrimary,
      onSurfaceVariant: colors.textSecondary,
      surfaceContainerHighest: colors.surfaceVariant,
      outline: colors.border,
      outlineVariant: colors.divider,
      scrim: colors.scrim,
    );
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: colors.background,
      dividerColor: colors.divider,
      extensions: [colors],
    );
  }
}
