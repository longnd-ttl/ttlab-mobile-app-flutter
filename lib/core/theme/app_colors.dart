import 'package:flutter/material.dart';

import 'app_palette.dart';

/// Colors by role. Widgets read them with `context.colors`, never with a raw
/// color, so a new brand or dark mode only changes this file and
/// [AppPalette].
///
/// Any color the design adds, including a translucent one, becomes a new role
/// here instead of being mixed in a widget.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.background,
    required this.surface,
    required this.surfaceVariant,
    required this.textPrimary,
    required this.textSecondary,
    required this.textDisabled,
    required this.border,
    required this.divider,
    required this.success,
    required this.warning,
    required this.danger,
    required this.onDanger,
    required this.info,
    required this.scrim,
  });

  static const light = AppColors(
    primary: AppPalette.brand500,
    onPrimary: AppPalette.neutral0,
    primaryContainer: AppPalette.brand100,
    onPrimaryContainer: AppPalette.brand900,
    background: AppPalette.neutral50,
    surface: AppPalette.neutral0,
    surfaceVariant: AppPalette.neutral100,
    textPrimary: AppPalette.neutral900,
    textSecondary: AppPalette.neutral600,
    textDisabled: AppPalette.neutral400,
    border: AppPalette.neutral300,
    divider: AppPalette.neutral200,
    success: AppPalette.green500,
    warning: AppPalette.amber500,
    danger: AppPalette.red500,
    onDanger: AppPalette.neutral0,
    info: AppPalette.blue500,
    scrim: AppPalette.black50,
  );

  static const dark = AppColors(
    primary: AppPalette.brand300,
    onPrimary: AppPalette.brand900,
    primaryContainer: AppPalette.brand700,
    onPrimaryContainer: AppPalette.brand100,
    background: AppPalette.neutral900,
    surface: AppPalette.neutral800,
    surfaceVariant: AppPalette.neutral700,
    textPrimary: AppPalette.neutral50,
    textSecondary: AppPalette.neutral300,
    textDisabled: AppPalette.neutral500,
    border: AppPalette.neutral600,
    divider: AppPalette.neutral700,
    success: AppPalette.green300,
    warning: AppPalette.amber300,
    danger: AppPalette.red300,
    onDanger: AppPalette.red700,
    info: AppPalette.blue300,
    scrim: AppPalette.black50,
  );

  /// Brand color of buttons, links and selected items.
  final Color primary;

  /// Text and icons on [primary].
  final Color onPrimary;

  /// Soft brand background, such as a selected chip.
  final Color primaryContainer;

  /// Text and icons on [primaryContainer].
  final Color onPrimaryContainer;

  /// Behind every screen.
  final Color background;

  /// Cards, sheets, dialogs and app bars.
  final Color surface;

  /// Inputs and secondary panels on [surface].
  final Color surfaceVariant;

  /// Body text and titles.
  final Color textPrimary;

  /// Captions, hints and secondary labels.
  final Color textSecondary;

  /// Text and icons of disabled controls.
  final Color textDisabled;

  /// Outlines of inputs and cards.
  final Color border;

  /// Lines between list items.
  final Color divider;

  /// Success text, icons and badges.
  final Color success;

  /// Warning text, icons and badges.
  final Color warning;

  /// Errors and destructive actions.
  final Color danger;

  /// Text and icons on [danger].
  final Color onDanger;

  /// Neutral notices.
  final Color info;

  /// Dims the screen behind dialogs and sheets.
  final Color scrim;

  @override
  AppColors copyWith({
    Color? primary,
    Color? onPrimary,
    Color? primaryContainer,
    Color? onPrimaryContainer,
    Color? background,
    Color? surface,
    Color? surfaceVariant,
    Color? textPrimary,
    Color? textSecondary,
    Color? textDisabled,
    Color? border,
    Color? divider,
    Color? success,
    Color? warning,
    Color? danger,
    Color? onDanger,
    Color? info,
    Color? scrim,
  }) {
    return AppColors(
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      primaryContainer: primaryContainer ?? this.primaryContainer,
      onPrimaryContainer: onPrimaryContainer ?? this.onPrimaryContainer,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceVariant: surfaceVariant ?? this.surfaceVariant,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textDisabled: textDisabled ?? this.textDisabled,
      border: border ?? this.border,
      divider: divider ?? this.divider,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      onDanger: onDanger ?? this.onDanger,
      info: info ?? this.info,
      scrim: scrim ?? this.scrim,
    );
  }

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      primaryContainer: Color.lerp(
        primaryContainer,
        other.primaryContainer,
        t,
      )!,
      onPrimaryContainer: Color.lerp(
        onPrimaryContainer,
        other.onPrimaryContainer,
        t,
      )!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceVariant: Color.lerp(surfaceVariant, other.surfaceVariant, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textDisabled: Color.lerp(textDisabled, other.textDisabled, t)!,
      border: Color.lerp(border, other.border, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      onDanger: Color.lerp(onDanger, other.onDanger, t)!,
      info: Color.lerp(info, other.info, t)!,
      scrim: Color.lerp(scrim, other.scrim, t)!,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AppColors &&
      other.primary == primary &&
      other.onPrimary == onPrimary &&
      other.primaryContainer == primaryContainer &&
      other.onPrimaryContainer == onPrimaryContainer &&
      other.background == background &&
      other.surface == surface &&
      other.surfaceVariant == surfaceVariant &&
      other.textPrimary == textPrimary &&
      other.textSecondary == textSecondary &&
      other.textDisabled == textDisabled &&
      other.border == border &&
      other.divider == divider &&
      other.success == success &&
      other.warning == warning &&
      other.danger == danger &&
      other.onDanger == onDanger &&
      other.info == info &&
      other.scrim == scrim;

  @override
  int get hashCode => Object.hashAll([
    primary,
    onPrimary,
    primaryContainer,
    onPrimaryContainer,
    background,
    surface,
    surfaceVariant,
    textPrimary,
    textSecondary,
    textDisabled,
    border,
    divider,
    success,
    warning,
    danger,
    onDanger,
    info,
    scrim,
  ]);
}

extension AppColorsContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}
