import 'package:flutter/material.dart';

class AppColors extends ThemeExtension<AppColors> {
  static const Color _constantPrimary = Color(0xFF4C66A5);
  static const Color _constantPrimaryLight = Color.fromARGB(255, 106, 133, 196);
  static const Color _constantSecondary = Color.fromARGB(255, 89, 108, 150);
  static const Color _constantError = Color.fromARGB(255, 218, 84, 84);
  static const Color _constantOk = Color.fromARGB(255, 109, 142, 176);

  final Color primary;
  final Color primaryLight;
  final Color secondary;
  final Color error;
  final Color ok;
  final Color borderMain;
  final Color bgMain;
  final Color bgSub;
  final Color textMain;
  final Color textMuted;
  final Color greyWhite;

  const AppColors({
    required this.primary,
    required this.primaryLight,
    required this.secondary,
    required this.error,
    required this.ok,
    required this.borderMain,
    required this.bgMain,
    required this.bgSub,
    required this.textMain,
    required this.textMuted,
    required this.greyWhite,
  });

  static const light = AppColors(
    primary: _constantPrimary,
    primaryLight: _constantPrimaryLight,
    secondary: _constantSecondary,
    error: _constantError,
    ok: _constantOk,
    borderMain: Color.fromARGB(255, 185, 185, 185),
    bgMain: Color.fromARGB(255, 245, 245, 245),
    bgSub: Color.fromARGB(255, 235, 235, 235),
    textMain: Color.fromARGB(255, 15, 15, 15),
    textMuted: Color.fromARGB(255, 125, 125, 125),
    greyWhite: Color.fromARGB(255, 115, 115, 115),
  );

  static const dark = AppColors(
    primary: _constantPrimary,
    primaryLight: _constantPrimaryLight,
    secondary: _constantSecondary,
    error: _constantError,
    ok: _constantOk,
    borderMain: Color(0xFF424242),
    bgMain: Color(0xFF121212),
    bgSub: Color(0xFF1E1E1E),
    textMain: Color(0xFFF5F5F5),
    textMuted: Color(0xFFAAAAAA),
    greyWhite: Color.fromARGB(255, 255, 255, 255)
  );

  @override
  AppColors copyWith({
    Color? primary,
    Color? primaryLight,
    Color? secondary,
    Color? error,
    Color? ok,
    Color? borderMain,
    Color? bgMain,
    Color? bgSub,
    Color? textMain,
    Color? textMuted,
    Color? greyWhite,
  }) {
    return AppColors(
      primary: primary ?? this.primary,
      primaryLight: primaryLight ?? this.primaryLight,
      secondary: secondary ?? this.secondary,
      error: error ?? this.error,
      ok: ok ?? this.ok,
      borderMain: borderMain ?? this.borderMain,
      bgMain: bgMain ?? this.bgMain,
      bgSub: bgSub ?? this.bgSub,
      textMain: textMain ?? this.textMain,
      textMuted: textMuted ?? this.textMuted,
      greyWhite: greyWhite ?? this.greyWhite
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      primary: Color.lerp(primary, other.primary, t)!,
      primaryLight: Color.lerp(primaryLight, other.primaryLight, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      error: Color.lerp(error, other.error, t)!,
      ok: Color.lerp(ok, other.ok, t)!,
      borderMain: Color.lerp(borderMain, other.borderMain, t)!,
      bgMain: Color.lerp(bgMain, other.bgMain, t)!,
      bgSub: Color.lerp(bgSub, other.bgSub, t)!,
      textMain: Color.lerp(textMain, other.textMain, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      greyWhite: Color.lerp(textMuted, other.textMuted, t)!,
    );
  }
}

extension AppThemeExtension on BuildContext {
  AppColors get myColors => Theme.of(this).extension<AppColors>()!;
}