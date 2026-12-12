import 'package:flutter/material.dart';
import 'package:servllama/app/app_palette.dart';
import 'package:servllama/shared/theme/app_visual_theme.dart';

abstract final class AppTheme {
  static ThemeData light({AppThemePreset preset = AppThemePreset.avalon}) =>
      _build(Brightness.light, preset: preset);
  static ThemeData dark({AppThemePreset preset = AppThemePreset.avalon}) =>
      _build(Brightness.dark, preset: preset);
  static ThemeData _build(
    Brightness brightness, {
    required AppThemePreset preset,
  }) => AppVisualTheme.build(brightness, preset: preset).copyWith(
    extensions: <ThemeExtension<dynamic>>[
      brightness == Brightness.light ? AppPalette.light : AppPalette.dark,
    ],
  );
}
