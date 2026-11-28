import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app_palette.dart';
import 'app_tokens.dart';
import 'app_typography.dart';

/// Light theme (spec "Theme Mapping": LIGHT active, DARK planned).
abstract final class AppTheme {
  static const ColorScheme lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppPalette.maroon500,
    onPrimary: AppPalette.white,
    secondary: AppPalette.gold500,
    onSecondary: AppPalette.neutral900,
    error: AppPalette.error700,
    onError: AppPalette.white,
    surface: AppPalette.blush50,
    onSurface: AppPalette.neutral900,
    onSurfaceVariant: AppPalette.neutral600,
    surfaceContainer: AppPalette.blush100,
    surfaceContainerHigh: AppPalette.blush200,
    // Input borders: Figma's #D9D9D9 is 1.4:1 on white; this meets 3:1.
    outline: AppPalette.neutral500,
    outlineVariant: AppPalette.blush200,
  );

  /// The original Guest Experience colours (Figma Guest page, sections
  /// 01–10, `12652:*`): ivory canvas, sand cards. Used for Guest screens
  /// only (owner decision 2026-11-28, D73); other roles keep [lightScheme].
  static const ColorScheme guestScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppPalette.maroon500,
    onPrimary: AppPalette.white,
    secondary: AppPalette.gold500,
    onSecondary: AppPalette.neutral900,
    error: AppPalette.error700,
    onError: AppPalette.white,
    surface: AppPalette.ivory50,
    onSurface: AppPalette.neutral900,
    onSurfaceVariant: AppPalette.neutral600,
    surfaceContainer: AppPalette.sand100,
    surfaceContainerHigh: AppPalette.sand100,
    outline: AppPalette.neutral500,
    outlineVariant: AppPalette.sand100,
  );

  /// Theme for every Guest screen (D73).
  static ThemeData guest() => _build(guestScheme, AppTokens.guest);

  static ThemeData light() => _build(lightScheme, AppTokens.light);

  static ThemeData _build(ColorScheme scheme, AppTokens tokens) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      fontFamily: AppFonts.body,
      textTheme: AppTypography.textTheme(scheme),
      extensions: <ThemeExtension<dynamic>>[tokens],
      splashFactory: InkSparkle.splashFactory,
      // Choice/filter chips: sand, selected maroon (Course Directory chips).
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainer,
        selectedColor: scheme.primary,
        side: BorderSide.none,
        shape: const StadiumBorder(),
        showCheckmark: false,
        labelStyle: AppTypography.textTheme(scheme).labelMedium
            ?.copyWith(color: scheme.primary),
        secondaryLabelStyle: AppTypography.textTheme(scheme).labelMedium
            ?.copyWith(color: scheme.onPrimary),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: scheme.primary,
          selectedForegroundColor: scheme.onPrimary,
          foregroundColor: scheme.primary,
          backgroundColor: scheme.surfaceContainer,
          side: BorderSide(color: scheme.surfaceContainer),
        ),
      ),
    );
  }

  /// Guest system bars: the original ivory canvas.
  static const SystemUiOverlayStyle guestBars = SystemUiOverlayStyle(
    statusBarColor: AppPalette.ivory50,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemNavigationBarColor: AppPalette.ivory50,
    systemNavigationBarIconBrightness: Brightness.dark,
    systemNavigationBarDividerColor: AppPalette.sand100,
  );

  /// Native system bars (owner decision 7), tinted to match the ivory canvas.
  static const SystemUiOverlayStyle systemBars = SystemUiOverlayStyle(
    statusBarColor: AppPalette.blush50,
    statusBarIconBrightness: Brightness.dark, // Android
    statusBarBrightness: Brightness.light, // iOS
    systemNavigationBarColor: AppPalette.blush50,
    systemNavigationBarIconBrightness: Brightness.dark,
    systemNavigationBarDividerColor: AppPalette.blush200,
  );
}
