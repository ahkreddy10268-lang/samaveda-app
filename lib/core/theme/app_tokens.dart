import 'package:material_ui/material_ui.dart';

import 'app_palette.dart';

/// Spacing scale — spec "The 8px Base Scale" (`space.*`).
abstract final class AppSpace {
  static const double xs = 4;
  static const double s = 8;
  static const double m = 12;
  static const double l = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double x3l = 32;
  static const double x4l = 40;
  static const double x5l = 48;
  static const double x6l = 64;

  /// Mobile grid margin — spec "Mobile 390px / 4-col / 16px margins".
  static const double screenMargin = l;
}

/// Radius scale — spec "Border Radius Spec" (0 · 4 · 8 · 12 · 16 · 24).
abstract final class AppRadius {
  static const double none = 0;
  static const double xs = 4;
  static const double sm = 8; // spec radius.md
  static const double md = 12;
  static const double lg = 16; // Guest Home cards and feature rows
  static const double xl = 24;
}

/// Motion — spec "Motion & Transitions".
abstract final class AppMotion {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 400);
  static const Curve standard = Cubic(0.4, 0, 0.2, 1);
}

/// Fixed component dimensions taken from Figma.
abstract final class AppSize {
  static const double navBarHeight = 64; // spec nav.height
  static const double navIcon = 22;
  static const double heroMinHeight = 320;
  static const double ctaHeight = 44;
  static const double courseCardWidth = 220;
  static const double courseImageHeight = 110;
  static const double featureDisc = 40;
  static const double featureIcon = 18;
  static const double facultyCardWidth = 140;
  static const double facultyPortrait = 90;
  static const double logoMark = 28;

  /// Height of the full logo (wide wood-plank mark) in headers.
  static const double logoWide = 52;
  static const double accentLineWidth = 24;
  static const double accentLineHeight = 2;

  /// Content is centred and capped on tablets so line lengths stay readable.
  static const double contentMaxWidth = 600;
}

/// Fills from the role Home redesign that [ColorScheme] has no slot for.
abstract final class AppFills {
  /// The maroon hero card (Figma "SaMaVeDa — … Home" frames).
  static const LinearGradient hero = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[AppPalette.maroon600, AppPalette.maroon800],
  );

  static const List<BoxShadow> heroShadow = <BoxShadow>[
    BoxShadow(color: Color(0x2E4C0316), blurRadius: 24, offset: Offset(0, 10)),
  ];

  /// Gold eyebrow text on the maroon hero.
  static const Color heroEyebrow = AppPalette.gold300;
}

/// Brand roles that [ColorScheme] has no slot for.
@immutable
class AppTokens extends ThemeExtension<AppTokens> {
  const AppTokens({
    required this.ctaBackground,
    required this.ctaForeground,
    required this.accentLine,
    required this.onHero,
    required this.heroScrim,
    required this.link,
    required this.iconOnBrand,
    required this.navIconInactive,
    required this.navLabelInactive,
    required this.cardBorder,
    required this.imageSlot,
  });

  /// Original Guest Experience tokens (D73): gold CTA with white text.
  static const AppTokens guest = AppTokens(
    ctaBackground: AppPalette.gold700,
    ctaForeground: AppPalette.white,
    accentLine: AppPalette.gold500,
    onHero: AppPalette.ivory50,
    heroScrim: AppPalette.heroScrim,
    link: AppPalette.gold700,
    iconOnBrand: AppPalette.gold500,
    navIconInactive: AppPalette.neutral500,
    navLabelInactive: AppPalette.neutral600,
    cardBorder: AppPalette.white,
    imageSlot: AppPalette.imageSlot,
  );

  /// "Book a Free Demo Class" is the same gold-700 pill everywhere (D27,
  /// D94): the Figma Button component uses color/gold-700 with white text.
  static const AppTokens light = AppTokens(
    ctaBackground: AppPalette.gold700,
    ctaForeground: AppPalette.white,
    accentLine: AppPalette.gold500,
    onHero: AppPalette.ivory50,
    heroScrim: AppPalette.heroScrim,
    link: AppPalette.gold700,
    iconOnBrand: AppPalette.gold500,
    navIconInactive: AppPalette.neutral500,
    navLabelInactive: AppPalette.neutral600,
    cardBorder: AppPalette.white,
    imageSlot: AppPalette.imageSlot,
  );

  final Color ctaBackground;
  final Color ctaForeground;
  final Color accentLine;
  final Color onHero;
  final Color heroScrim;
  final Color link;
  final Color iconOnBrand;
  final Color navIconInactive;
  final Color navLabelInactive;
  final Color cardBorder;
  final Color imageSlot;

  static AppTokens of(BuildContext context) =>
      Theme.of(context).extension<AppTokens>() ?? light;

  @override
  AppTokens copyWith({
    Color? ctaBackground,
    Color? ctaForeground,
    Color? accentLine,
    Color? onHero,
    Color? heroScrim,
    Color? link,
    Color? iconOnBrand,
    Color? navIconInactive,
    Color? navLabelInactive,
    Color? cardBorder,
    Color? imageSlot,
  }) {
    return AppTokens(
      ctaBackground: ctaBackground ?? this.ctaBackground,
      ctaForeground: ctaForeground ?? this.ctaForeground,
      accentLine: accentLine ?? this.accentLine,
      onHero: onHero ?? this.onHero,
      heroScrim: heroScrim ?? this.heroScrim,
      link: link ?? this.link,
      iconOnBrand: iconOnBrand ?? this.iconOnBrand,
      navIconInactive: navIconInactive ?? this.navIconInactive,
      navLabelInactive: navLabelInactive ?? this.navLabelInactive,
      cardBorder: cardBorder ?? this.cardBorder,
      imageSlot: imageSlot ?? this.imageSlot,
    );
  }

  @override
  AppTokens lerp(ThemeExtension<AppTokens>? other, double t) {
    if (other is! AppTokens) return this;
    return AppTokens(
      ctaBackground: Color.lerp(ctaBackground, other.ctaBackground, t)!,
      ctaForeground: Color.lerp(ctaForeground, other.ctaForeground, t)!,
      accentLine: Color.lerp(accentLine, other.accentLine, t)!,
      onHero: Color.lerp(onHero, other.onHero, t)!,
      heroScrim: Color.lerp(heroScrim, other.heroScrim, t)!,
      link: Color.lerp(link, other.link, t)!,
      iconOnBrand: Color.lerp(iconOnBrand, other.iconOnBrand, t)!,
      navIconInactive: Color.lerp(navIconInactive, other.navIconInactive, t)!,
      navLabelInactive: Color.lerp(
        navLabelInactive,
        other.navLabelInactive,
        t,
      )!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      imageSlot: Color.lerp(imageSlot, other.imageSlot, t)!,
    );
  }
}
