import 'package:material_ui/material_ui.dart';

/// Two families, by owner decision: Cormorant Garamond for headings,
/// Manrope for body text and controls.
///
/// Sizes come from the Guest Home frame; where the frame used a size below
/// the spec's floor, the floor wins (course descriptions 10 → 12 px;
/// Cormorant is never set below 16 px because its hairlines break up).
abstract final class AppFonts {
  static const String heading = 'CormorantGaramond';
  static const String body = 'Manrope';
}

abstract final class AppTypography {
  static TextTheme textTheme(ColorScheme scheme) {
    final Color ink = scheme.onSurface;
    final Color brand = scheme.primary;
    return TextTheme(
      // Hero title — Figma Cormorant Bold 28/34.
      displaySmall: TextStyle(
        fontFamily: AppFonts.heading,
        fontWeight: FontWeight.w700,
        fontSize: 28,
        height: 34 / 28,
        color: ink,
      ),
      // Section title — Figma Cormorant Bold 22 (line height from spec H2: 28).
      titleLarge: TextStyle(
        fontFamily: AppFonts.heading,
        fontWeight: FontWeight.w700,
        fontSize: 22,
        height: 28 / 22,
        color: brand,
      ),
      // Card, feature and faculty title — Figma Cormorant Bold 16.
      titleMedium: TextStyle(
        fontFamily: AppFonts.heading,
        fontWeight: FontWeight.w700,
        fontSize: 16,
        height: 22 / 16,
        color: brand,
      ),
      // Spec Body Default 14/20.
      bodyMedium: TextStyle(
        fontFamily: AppFonts.body,
        fontWeight: FontWeight.w400,
        fontSize: 14,
        height: 20 / 14,
        color: ink,
      ),
      // Figma feature body 12/18; course descriptions use it too (min 12 px).
      bodySmall: TextStyle(
        fontFamily: AppFonts.body,
        fontWeight: FontWeight.w400,
        fontSize: 12,
        height: 18 / 12,
        color: ink,
      ),
      // CTA label — Figma Manrope Bold 12.
      labelLarge: TextStyle(
        fontFamily: AppFonts.body,
        fontWeight: FontWeight.w700,
        fontSize: 12,
        height: 16 / 12,
        color: ink,
      ),
      // "View All" and secondary captions — Manrope SemiBold 12 (spec Label).
      labelMedium: TextStyle(
        fontFamily: AppFonts.body,
        fontWeight: FontWeight.w600,
        fontSize: 12,
        height: 16 / 12,
        color: ink,
      ),
      // Eyebrow / overline — Figma Manrope SemiBold 10, 2 px tracking.
      labelSmall: TextStyle(
        fontFamily: AppFonts.body,
        fontWeight: FontWeight.w600,
        fontSize: 10,
        height: 14 / 10,
        letterSpacing: 2,
        color: ink,
      ),
    );
  }

  /// Wordmark beside the logo slot (Cormorant Bold, 1 px tracking).
  static const TextStyle wordmark = TextStyle(
    fontFamily: AppFonts.heading,
    fontWeight: FontWeight.w700,
    fontSize: 16,
    height: 20 / 16,
    letterSpacing: 1,
  );

  /// Bottom-nav label — Figma Manrope 10, Medium (SemiBold when selected).
  static const TextStyle navLabel = TextStyle(
    fontFamily: AppFonts.body,
    fontWeight: FontWeight.w500,
    fontSize: 10,
    height: 14 / 10,
  );
}
