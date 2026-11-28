import 'dart:ui' show Color;

/// Primitive colours. The only place a hex value may appear.
///
/// Source: Figma › Design System › AcademyOS Design Foundation v1.0
/// (ds-color-system, ds-design-tokens), plus three values that Guest Home
/// uses but the spec does not yet name (marked "screen value").
/// Widgets never read this class; they read [ColorScheme] or [AppTokens].
abstract final class AppPalette {
  // Brand — spec `color.maroon.500`, `color.gold.500`, `color.neutral.900`.
  static const Color maroon500 = Color(0xFF5C1A1B);
  static const Color gold500 = Color(0xFFB8860B);
  static const Color neutral900 = Color(0xFF2D2D2D);

  /// Screen value (Guest Home "View All", eyebrow). Owner-approved as the
  /// primary CTA fill: white on it is 5.3:1 (white on [gold500] is 3.25:1).
  static const Color gold700 = Color(0xFF8B6508);

  // Surfaces — spec "Surface Palette".
  static const Color ivory50 = Color(0xFFFFFDF7); // Warm Ivory
  static const Color white = Color(0xFFFFFFFF);
  static const Color cream100 = Color(0xFFFFF8F0); // Light Cream
  static const Color stone100 = Color(0xFFF5F3F0); // Stone Divider

  /// Screen value: card, feature-row and nav-divider fill on Guest Home.
  static const Color sand100 = Color(0xFFF5F0E8);

  /// Screen value: secondary text. Replaces the spec's Inactive Gray for
  /// text, because Inactive Gray on ivory is 3.63:1 (below AA for text).
  static const Color neutral600 = Color(0xFF6B6360);

  /// Spec Inactive Gray: icons only (non-text, needs 3:1; it has 3.63:1).
  static const Color neutral500 = Color(0xFF8A8480);

  // Semantic status — spec "Semantic Status".
  static const Color success700 = Color(0xFF2E7D32);
  static const Color warning700 = Color(0xFFF57C00);
  static const Color error700 = Color(0xFFC62828);
  static const Color info700 = Color(0xFF1565C0);

  /// Empty image slot: maroon at 8 %, so an unfilled slot reads as an image
  /// area on any surface instead of disappearing into the card.
  static const Color imageSlot = Color(0x145C1A1B);

  /// Hero scrim: maroon at 45 % (Figma hero-banner overlay).
  static const Color heroScrim = Color(0x735C1A1B);

  // Role Home redesign (Figma "SaMaVeDa — … Home" frames, Guest page).
  /// Page canvas: warm blush.
  static const Color blush50 = Color(0xFFFFF8F6);

  /// Card fill on the blush canvas.
  static const Color blush100 = Color(0xFFFDF1EC);

  /// Tonal button, chip and inner-panel fill.
  static const Color blush200 = Color(0xFFF8EBE6);

  /// Hero gradient, top-left to bottom-right.
  static const Color maroon600 = Color(0xFF6A1B29);
  static const Color maroon800 = Color(0xFF4C0316);

  /// Gold CTA fill; maroon text on it is 8.7:1.
  static const Color gold300 = Color(0xFFF5C752);
}
