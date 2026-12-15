import 'dart:ui';

/// Raw colors from the design. The only place in the app that writes a color
/// value; widgets never use it directly, they read [AppColors] roles.
///
/// A new project replaces these values with its own design palette and keeps
/// the names, so [AppColors] keeps compiling.
abstract final class AppPalette {
  static const brand50 = Color(0xFFF3EEFB);
  static const brand100 = Color(0xFFE1D5F5);
  static const brand200 = Color(0xFFC6B0EC);
  static const brand300 = Color(0xFFA785E0);
  static const brand400 = Color(0xFF8B60D4);
  static const brand500 = Color(0xFF6F3CC8);
  static const brand600 = Color(0xFF5A2FA6);
  static const brand700 = Color(0xFF462484);
  static const brand800 = Color(0xFF331A62);
  static const brand900 = Color(0xFF211041);

  static const neutral0 = Color(0xFFFFFFFF);
  static const neutral50 = Color(0xFFF8F8FA);
  static const neutral100 = Color(0xFFF0F0F3);
  static const neutral200 = Color(0xFFE2E2E7);
  static const neutral300 = Color(0xFFC9C9D1);
  static const neutral400 = Color(0xFFA0A0AB);
  static const neutral500 = Color(0xFF7A7A86);
  static const neutral600 = Color(0xFF5C5C67);
  static const neutral700 = Color(0xFF42424B);
  static const neutral800 = Color(0xFF2B2B32);
  static const neutral900 = Color(0xFF1A1A1F);
  static const neutral1000 = Color(0xFF000000);

  static const red100 = Color(0xFFFDE2E1);
  static const red300 = Color(0xFFF28B82);
  static const red500 = Color(0xFFD93025);
  static const red700 = Color(0xFF9F1F17);

  static const green100 = Color(0xFFDDF3E4);
  static const green300 = Color(0xFF81C995);
  static const green500 = Color(0xFF1E8E3E);

  static const amber100 = Color(0xFFFEF3D6);
  static const amber300 = Color(0xFFFDD663);
  static const amber500 = Color(0xFFF29900);

  static const blue100 = Color(0xFFE1ECFD);
  static const blue300 = Color(0xFF8AB4F8);
  static const blue500 = Color(0xFF1A73E8);

  static const black50 = Color(0x80000000);
}
