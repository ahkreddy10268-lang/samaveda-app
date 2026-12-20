import 'dart:ui' show Color;

/// Primitive colours. The only place a hex value may appear.
///
/// Values now follow the Google Stitch design system (same as SvColors).
///
/// Source: Figma › Design System › AcademyOS Design Foundation v1.0
/// (ds-color-system, ds-design-tokens), plus three values that Guest Home
/// uses but the spec does not yet name (marked "screen value").
/// Widgets never read this class; they read [ColorScheme] or [AppTokens].
abstract final class AppPalette {
  // Brand — spec `color.maroon.500`, `color.gold.500`, `color.neutral.900`.
  static const Color maroon500 = Color(0xFF64152C);
  static const Color gold500 = Color(0xFF7C5800);
  static const Color neutral900 = Color(0xFF292522);

  /// Screen value (Guest Home "View All", eyebrow). Owner-approved as the
  /// primary CTA fill: white on it is 5.3:1 (white on [gold500] is 3.25:1).
  static const Color gold700 = Color(0xFF7C5800);

  // Surfaces — spec "Surface Palette".
  static const Color ivory50 = Color(0xFFFFF8ED); // Warm Ivory
  static const Color white = Color(0xFFFFF8ED);
  static const Color cream100 = Color(0xFFF7F0E5); // Light Cream
  static const Color stone100 = Color(0xFFE9D8C3); // Stone Divider

  /// Screen value: card, feature-row and nav-divider fill on Guest Home.
  static const Color sand100 = Color(0xFFF7F0E5);

  /// Screen value: secondary text. Replaces the spec's Inactive Gray for
  /// text, because Inactive Gray on ivory is 3.63:1 (below AA for text).
  static const Color neutral600 = Color(0xFF544245);

  /// Spec Inactive Gray: icons only (non-text, needs 3:1; it has 3.63:1).
  static const Color neutral500 = Color(0xFF877275);

  // Semantic status — spec "Semantic Status".
  static const Color success700 = Color(0xFF1A5034);
  static const Color warning700 = Color(0xFFF57C00);
  static const Color error700 = Color(0xFF93000A);
  static const Color info700 = Color(0xFF1565C0);

  /// Empty image slot: maroon at 8 %, so an unfilled slot reads as an image
  /// area on any surface instead of disappearing into the card.
  static const Color imageSlot = Color(0x1464152C);

  /// Hero scrim: maroon at 45 % (Figma hero-banner overlay).
  static const Color heroScrim = Color(0x7364152C);

  // Role Home redesign (Figma "SaMaVeDa — … Home" frames, Guest page).
  /// Page canvas: warm blush.
  static const Color blush50 = Color(0xFFFFF8ED);

  /// Card fill on the blush canvas.
  static const Color blush100 = Color(0xFFF7F0E5);

  /// Tonal button, chip and inner-panel fill.
  static const Color blush200 = Color(0xFFF2E7D8);

  /// Hero gradient, top-left to bottom-right.
  static const Color maroon600 = Color(0xFF64152C);
  static const Color maroon800 = Color(0xFF4A0E20);

  /// Gold CTA fill; maroon text on it is 8.7:1.
  static const Color gold300 = Color(0xFFD9A43A);
}
