import 'package:material_ui/material_ui.dart';

/// Two families only: Cormorant Garamond for headings, Manrope for the rest.
abstract final class SvFonts {
  static const String heading = 'CormorantGaramond';
  static const String body = 'Manrope';
}

TextStyle _cg(double size, double line, [double tracking = 0]) => TextStyle(
  fontFamily: SvFonts.heading,
  fontWeight: FontWeight.w700,
  fontSize: size,
  height: line / size,
  letterSpacing: tracking,
);

TextStyle _mr(FontWeight w, double size, double line, [double tracking = 0]) =>
    TextStyle(
      fontFamily: SvFonts.body,
      fontWeight: w,
      fontSize: size,
      height: line / size,
      letterSpacing: tracking,
    );

/// Text styles. Colour-free: components set colour from [SvColors].
///
/// The first block is the Figma "Saamaveda" text-style set. The second block
/// holds the sizes the Figma components use inside themselves (read from the
/// component layers), so components match the file exactly.
abstract final class SvType {
  // Saamaveda text styles.
  static final TextStyle display = _cg(32, 40, -0.5);
  static final TextStyle screenTitle = _cg(30, 36);
  static final TextStyle h1 = _cg(28, 36, -0.3);
  static final TextStyle h2 = _cg(24, 32, -0.2);
  static final TextStyle h3 = _cg(20, 28);
  static final TextStyle bodyLarge = _mr(FontWeight.w400, 16, 24);
  static final TextStyle body = _mr(FontWeight.w400, 14, 22);
  static final TextStyle bodyBold = _mr(FontWeight.w600, 14, 22);
  static final TextStyle statNumber = _mr(FontWeight.w700, 22, 28, -0.3);
  static final TextStyle button = _mr(FontWeight.w700, 14, 20, 0.3);
  static final TextStyle buttonSmall = _mr(FontWeight.w600, 12, 16, 0.2);
  static final TextStyle caption = _mr(FontWeight.w500, 12, 18, 0.2);
  static final TextStyle overline = _mr(FontWeight.w700, 11, 16, 1);

  // Component-internal sizes from the Figma components.
  /// NavRow, PendingCard and GrowthRow titles.
  static final TextStyle rowTitle = _cg(18, 22);

  /// PersonRow name.
  static final TextStyle personName = _cg(20, 24);

  /// SectionHeader, EmptyState, AppBar title, InitialsDisc letter.
  static final TextStyle sectionTitle = _cg(22, 28);

  /// HeroCard and Dialog title.
  static final TextStyle cardTitle = _cg(24, 30);

  /// StatTile number.
  static final TextStyle statLarge = _mr(FontWeight.w700, 28, 36);

  /// Row subtitles and meta.
  static final TextStyle meta = _mr(FontWeight.w400, 12, 18);

  /// Supporting paragraph in cards and dialogs.
  static final TextStyle support = _mr(FontWeight.w400, 14, 20);

  /// Chip label, HeroCard eyebrow.
  static final TextStyle label = _mr(FontWeight.w600, 12, 16);

  /// SectionHeader action.
  static final TextStyle action = _mr(FontWeight.w600, 13, 18);

  /// InfoRow label.
  static final TextStyle infoLabel = _mr(FontWeight.w400, 13, 18);

  /// Field value.
  static final TextStyle fieldValue = _mr(FontWeight.w400, 15, 20);

  /// NavItem label.
  static final TextStyle navLabel = _mr(FontWeight.w700, 11, 14);
}
