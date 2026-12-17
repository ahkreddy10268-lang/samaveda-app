import 'package:material_ui/material_ui.dart';

/// Two families only: Cormorant Garamond for headings, Manrope for the rest.
abstract final class SvFonts {
  static const String heading = 'CormorantGaramond';
  static const String body = 'Manrope';
}

TextStyle _cg(double size, double line, [double tracking = 0]) => TextStyle(
  fontFamily: SvFonts.heading,
  fontWeight: FontWeight.w600,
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
/// Sizes follow the Google Stitch design system (tailwind fontSize in the
/// Stitch screens): display-sm, headline-lg/md/sm, body-lg/md/sm, label-*.
abstract final class SvType {
  // Saamaveda text styles.
  static final TextStyle display = _cg(30, 36, -0.3);
  static final TextStyle screenTitle = _cg(30, 36);
  static final TextStyle h1 = _cg(28, 34, -0.25);
  static final TextStyle h2 = _cg(20, 26);
  static final TextStyle h3 = _cg(17, 22);
  static final TextStyle bodyLarge = _mr(FontWeight.w400, 15, 22);
  static final TextStyle body = _mr(FontWeight.w400, 14, 20);
  static final TextStyle bodyBold = _mr(FontWeight.w600, 14, 20);
  static final TextStyle statNumber = _mr(FontWeight.w700, 22, 28, -0.3);
  static final TextStyle button = _mr(FontWeight.w600, 14, 20);
  static final TextStyle buttonSmall = _mr(FontWeight.w600, 12, 16);
  static final TextStyle caption = _mr(FontWeight.w400, 12, 17);
  static final TextStyle overline = _mr(FontWeight.w600, 10, 13, 0.6);

  /// Stitch title-md: card and row titles.
  static final TextStyle title = _mr(FontWeight.w600, 15, 21);

  // Component-internal sizes from the Figma components.
  /// NavRow, PendingCard and GrowthRow titles.
  static final TextStyle rowTitle = _cg(17, 22);

  /// PersonRow name.
  static final TextStyle personName = _cg(20, 24);

  /// SectionHeader, EmptyState, AppBar title, InitialsDisc letter.
  static final TextStyle sectionTitle = _cg(20, 26);

  /// HeroCard and Dialog title.
  static final TextStyle cardTitle = _cg(20, 26);

  /// StatTile number.
  static final TextStyle statLarge = _mr(FontWeight.w700, 28, 36);

  /// Row subtitles and meta.
  static final TextStyle meta = _mr(FontWeight.w400, 12, 17);

  /// Supporting paragraph in cards and dialogs.
  static final TextStyle support = _mr(FontWeight.w400, 14, 20);

  /// Chip label, HeroCard eyebrow.
  static final TextStyle label = _mr(FontWeight.w600, 12, 16);

  /// SectionHeader action.
  static final TextStyle action = _mr(FontWeight.w600, 13, 18);

  /// InfoRow label.
  static final TextStyle infoLabel = _mr(FontWeight.w400, 13, 18);

  /// Field value.
  static final TextStyle fieldValue = _mr(FontWeight.w400, 14, 20);

  /// NavItem label.
  static final TextStyle navLabel = _mr(FontWeight.w600, 11, 14);
}
