import 'package:material_ui/material_ui.dart';

/// Colour roles from the Figma collection "Saamaveda Design Tokens"
/// (modes Light and Dark). The only file where a hex value may appear.
///
/// Widgets read roles through `SvColors.of(context)`, never hex.
/// Pairing rules (see the developer handoff, "Design tokens"):
/// - filled shapes use [brandFill]; text and icons use [primary];
/// - anything drawn on [brandFill] uses [onBrand];
/// - [white] is a raised-surface role, not literal white;
/// - [scrim] is applied at [scrimOpacity];
/// - body-size secondary, gold, success and error text use the `Aa` roles.
@immutable
class SvColors extends ThemeExtension<SvColors> {
  const SvColors({
    required this.primary,
    required this.accent,
    required this.background,
    required this.surface,
    required this.textPrimary,
    required this.textSecondary,
    required this.white,
    required this.success,
    required this.error,
    required this.info,
    required this.textSecondaryAa,
    required this.gold700,
    required this.successAa,
    required this.errorAa,
    required this.iconInactive,
    required this.divider,
    required this.gold300,
    required this.neutral300,
    required this.brandFill,
    required this.onBrand,
    required this.scrim,
    required this.accentOnBrand,
    required this.heroFill,
    required this.iconTile,
  });

  static const SvColors light = SvColors(
    primary: Color(0xFF64152C),
    accent: Color(0xFF7C5800),
    background: Color(0xFFFFF8ED),
    surface: Color(0xFFF7F0E5),
    textPrimary: Color(0xFF292522),
    textSecondary: Color(0xFF877275),
    white: Color(0xFFFFF8ED),
    success: Color(0xFF1A5034),
    error: Color(0xFF93000A),
    info: Color(0xFF2C5B7C),
    textSecondaryAa: Color(0xFF544245),
    gold700: Color(0xFF7C5800),
    successAa: Color(0xFF1A5034),
    errorAa: Color(0xFF93000A),
    iconInactive: Color(0xFF877275),
    divider: Color(0xFFE9D8C3),
    gold300: Color(0xFFD9A43A),
    neutral300: Color(0xFFE9D8C3),
    brandFill: Color(0xFF64152C),
    onBrand: Color(0xFFFFF8ED),
    scrim: Color(0xFF292522),
    accentOnBrand: Color(0xFFD9A43A),
    heroFill: Color(0xFF64152C),
    iconTile: Color(0xFFFFEED8),
  );

  static const SvColors dark = SvColors(
    primary: Color(0xFFE8A59F),
    accent: Color(0xFFD9A93A),
    background: Color(0xFF16110F),
    surface: Color(0xFF231B18),
    textPrimary: Color(0xFFF2EBE3),
    textSecondary: Color(0xFFA39891),
    white: Color(0xFF1E1715),
    success: Color(0xFF4CC27A),
    error: Color(0xFFFF7B7B),
    info: Color(0xFF8DBBDD),
    textSecondaryAa: Color(0xFFC2B8B0),
    gold700: Color(0xFFE3B85A),
    successAa: Color(0xFF74D394),
    errorAa: Color(0xFFFF8F86),
    iconInactive: Color(0xFF8E847E),
    divider: Color(0xFF382D29),
    gold300: Color(0xFF7A5E1C),
    neutral300: Color(0xFF5C524D),
    brandFill: Color(0xFF6E2B29),
    onBrand: Color(0xFFF7E9E6),
    scrim: Color(0xFF000000),
    accentOnBrand: Color(0xFFD9A93A),
    heroFill: Color(0xFF6E2B29),
    iconTile: Color(0xFF422D00),
  );

  /// Scrim layer opacity behind sheets and dialogs.
  static const double scrimOpacity = 0.6; // Figma opacity/scrim

  final Color primary;
  final Color accent;
  final Color background;
  final Color surface;
  final Color textPrimary;
  final Color textSecondary;
  final Color white;
  final Color success;
  final Color error;
  final Color info;
  final Color textSecondaryAa;
  final Color gold700;
  final Color successAa;
  final Color errorAa;
  final Color iconInactive;
  final Color divider;
  final Color gold300;
  final Color neutral300;
  final Color brandFill;
  final Color onBrand;
  final Color scrim;

  /// Gold for small text on [brandFill] (HeroCard eyebrow). Not yet a Figma
  /// variable: plain [accent] on brand-fill is 3.99:1 in Light, below AA for
  /// 12 px text. Light reuses the gold-300 value; Dark keeps accent.
  final Color accentOnBrand;

  /// D99: the role-home hero card (Five Role Home `#6A1B29`), a step lighter
  /// than [brandFill] so the maroon pills inside it still read.
  final Color heroFill;

  /// Stitch secondary-container: the warm cream behind row and action icons.
  final Color iconTile;

  static SvColors of(BuildContext context) =>
      Theme.of(context).extension<SvColors>() ?? light;

  List<Color> get _all => <Color>[
    primary,
    accent,
    background,
    surface,
    textPrimary,
    textSecondary,
    white,
    success,
    error,
    info,
    textSecondaryAa,
    gold700,
    successAa,
    errorAa,
    iconInactive,
    divider,
    gold300,
    neutral300,
    brandFill,
    onBrand,
    scrim,
    accentOnBrand,
    heroFill,
    iconTile,
  ];

  static SvColors _fromList(List<Color> c) => SvColors(
    primary: c[0],
    accent: c[1],
    background: c[2],
    surface: c[3],
    textPrimary: c[4],
    textSecondary: c[5],
    white: c[6],
    success: c[7],
    error: c[8],
    info: c[9],
    textSecondaryAa: c[10],
    gold700: c[11],
    successAa: c[12],
    errorAa: c[13],
    iconInactive: c[14],
    divider: c[15],
    gold300: c[16],
    neutral300: c[17],
    brandFill: c[18],
    onBrand: c[19],
    scrim: c[20],
    accentOnBrand: c[21],
    heroFill: c[22],
    iconTile: c[23],
  );

  @override
  SvColors copyWith() => this;

  @override
  SvColors lerp(ThemeExtension<SvColors>? other, double t) {
    if (other is! SvColors) return this;
    final List<Color> a = _all;
    final List<Color> b = other._all;
    return _fromList(<Color>[
      for (int i = 0; i < a.length; i++) Color.lerp(a[i], b[i], t)!,
    ]);
  }
}

/// Figma effect styles "Saamaveda/Card Shadow" and "Saamaveda/Elevated
/// Shadow": black at 6 % and 10 %, no spread.
abstract final class SvShadow {
  static const List<BoxShadow> card = <BoxShadow>[
    BoxShadow(color: Color(0x0D292522), offset: Offset(0, 1), blurRadius: 2),
  ];
  static const List<BoxShadow> elevated = <BoxShadow>[
    BoxShadow(color: Color(0x1A292522), offset: Offset(0, 4), blurRadius: 16),
  ];
}
