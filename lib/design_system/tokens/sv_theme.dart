import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'sv_colors.dart';
import 'sv_motion.dart';
import 'sv_type.dart';

/// ThemeData for both modes, built only from [SvColors] and [SvType].
abstract final class SvTheme {
  static ThemeData light() => _build(SvColors.light, Brightness.light);
  static ThemeData dark() => _build(SvColors.dark, Brightness.dark);

  static ThemeData _build(SvColors c, Brightness b) {
    final ColorScheme scheme = ColorScheme(
      brightness: b,
      primary: c.primary,
      onPrimary: c.onBrand,
      secondary: c.accent,
      onSecondary: c.onBrand,
      // D99: selected chips use the Figma gold pill with dark text.
      secondaryContainer: c.gold300,
      onSecondaryContainer: c.textPrimary,
      error: c.errorAa,
      onError: c.onBrand,
      surface: c.background,
      onSurface: c.textPrimary,
      onSurfaceVariant: c.textSecondaryAa,
      surfaceContainer: c.surface,
      outline: c.neutral300,
      outlineVariant: c.divider,
      scrim: c.scrim,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: b,
      colorScheme: scheme,
      scaffoldBackgroundColor: c.background,
      fontFamily: SvFonts.body,
      textTheme: TextTheme(
        displaySmall: SvType.display.copyWith(color: c.primary),
        headlineLarge: SvType.screenTitle.copyWith(color: c.primary),
        headlineMedium: SvType.h1.copyWith(color: c.primary),
        headlineSmall: SvType.h2.copyWith(color: c.primary),
        titleLarge: SvType.h3.copyWith(color: c.primary),
        bodyLarge: SvType.bodyLarge.copyWith(color: c.textPrimary),
        bodyMedium: SvType.body.copyWith(color: c.textPrimary),
        bodySmall: SvType.caption.copyWith(color: c.textSecondaryAa),
        labelLarge: SvType.button.copyWith(color: c.textPrimary),
        labelSmall: SvType.overline.copyWith(color: c.textSecondaryAa),
      ),
      // People/Staff segments and Add FABs (Figma `12722:1617`): the selected
      // segment and the action are brand-filled, not the M3 tonal defaults.
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: c.brandFill,
          selectedForegroundColor: c.onBrand,
          backgroundColor: c.surface,
          foregroundColor: c.primary,
          side: BorderSide(color: c.divider),
          textStyle: SvType.button,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: c.brandFill,
        foregroundColor: c.onBrand,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        shape: const StadiumBorder(),
        extendedTextStyle: SvType.button,
      ),
      splashFactory: InkRipple.splashFactory,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          TargetPlatform.android: SvPushTransitionsBuilder(),
          TargetPlatform.iOS: SvPushTransitionsBuilder(),
        },
      ),
      extensions: <ThemeExtension<dynamic>>[c],
    );
  }

  static SystemUiOverlayStyle systemBars(Brightness b) {
    final SvColors c = b == Brightness.dark ? SvColors.dark : SvColors.light;
    final bool dark = b == Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: c.background,
      statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
      statusBarBrightness: b,
      systemNavigationBarColor: c.background,
      systemNavigationBarIconBrightness: dark
          ? Brightness.light
          : Brightness.dark,
    );
  }
}

/// Push: the new screen slides in from the right while the previous one
/// shifts left by a third, 300 ms on the emphasized curve. Back reverses it.
/// Under Reduce Motion the route still animates for 0 ms (instant).
class SvPushTransitionsBuilder extends PageTransitionsBuilder {
  const SvPushTransitionsBuilder();

  @override
  Duration get transitionDuration => SvMotion.standard.page;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (SvMotion.of(context).reduced) return child;
    final Animation<double> inCurve = CurvedAnimation(
      parent: animation,
      curve: SvMotion.emphasized,
      reverseCurve: SvMotion.emphasized.flipped,
    );
    final Animation<double> outCurve = CurvedAnimation(
      parent: secondaryAnimation,
      curve: SvMotion.emphasized,
      reverseCurve: SvMotion.emphasized.flipped,
    );
    return SlideTransition(
      position: Tween<Offset>(
        begin: Offset.zero,
        end: const Offset(-1 / 3, 0),
      ).animate(outCurve),
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ).animate(inCurve),
        child: child,
      ),
    );
  }
}
