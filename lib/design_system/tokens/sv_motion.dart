import 'package:material_ui/material_ui.dart';

/// Motion tokens — Figma collection "Motion Tokens", modes Default and
/// Reduced Motion. Reduced applies when the system asks for less motion
/// (`MediaQuery.disableAnimations`): durations, delays and offsets become 0
/// and scales become 1, so screens change instantly.
@immutable
class SvMotion {
  const SvMotion._({
    required this.reduced,
    required this.ultraFast,
    required this.fast,
    required this.normal,
    required this.medium,
    required this.slow,
    required this.verySlow,
    required this.stagger,
    required this.pressScale,
    required this.enterScale,
    required this.celebrationScale,
    required this.offsetSmall,
    required this.offsetSheet,
  });

  /// Splash (Stitch G01): the orchestrated entrance, and how long the
  /// splash holds before onboarding.
  static const Duration splashIntro = Duration(milliseconds: 2200);
  static const Duration splashHold = Duration(milliseconds: 4000);

  /// One beat of the Riyaaz Tala explorer's visual cycle (80 bpm).
  static const Duration talaBeat = Duration(milliseconds: 750);

  static const SvMotion standard = SvMotion._(
    reduced: false,
    ultraFast: Duration(milliseconds: 50),
    fast: Duration(milliseconds: 100),
    normal: Duration(milliseconds: 200),
    medium: Duration(milliseconds: 300),
    slow: Duration(milliseconds: 450),
    verySlow: Duration(milliseconds: 600),
    stagger: Duration(milliseconds: 50),
    pressScale: 0.97,
    enterScale: 0.95,
    celebrationScale: 1.15,
    offsetSmall: 8,
    offsetSheet: 320,
  );

  static const SvMotion reducedMotion = SvMotion._(
    reduced: true,
    ultraFast: Duration.zero,
    fast: Duration.zero,
    normal: Duration.zero,
    medium: Duration.zero,
    slow: Duration.zero,
    verySlow: Duration.zero,
    stagger: Duration.zero,
    pressScale: 1,
    enterScale: 1,
    celebrationScale: 1,
    offsetSmall: 0,
    offsetSheet: 0,
  );

  /// The one curve for pushes and sheets: cubic-bezier(0.2, 0, 0, 1).
  static const Curve emphasized = Cubic(0.2, 0, 0, 1);

  /// Things arriving on screen (motion guide §3).
  static const Curve emphasizedDecelerate = Cubic(0.05, 0.7, 0.1, 1);

  /// Things leaving the screen (motion guide §3).
  static const Curve emphasizedAccelerate = Cubic(0.3, 0, 0.8, 0.15);

  /// Celebrations only: the mark lands with one soft overshoot.
  static const SpringDescription settleSpring = SpringDescription(
    mass: 1,
    stiffness: 380,
    damping: 31.2, // damping ratio 0.8 = 0.8 × 2 × √(380 × 1)
  );

  /// Wow-moment length (motion guide §7).
  Duration get celebration =>
      reduced ? Duration.zero : const Duration(milliseconds: 1200);

  /// One breath of ambient loops (drone, streak glow).
  Duration get ambientPeriod =>
      reduced ? Duration.zero : const Duration(milliseconds: 4000);

  /// Count-up for numbers on first view.
  Duration get countUp => verySlow;

  /// Loading shimmer sweep.
  Duration get shimmer =>
      reduced ? Duration.zero : const Duration(milliseconds: 1200);

  final bool reduced;
  final Duration ultraFast;
  final Duration fast;
  final Duration normal;
  final Duration medium;
  final Duration slow;
  final Duration verySlow;
  final Duration stagger;
  final double pressScale;
  final double enterScale;
  final double celebrationScale;
  final double offsetSmall;
  final double offsetSheet;

  /// Push / back and tab cross-fade.
  Duration get page => medium;

  /// Dialog fade and sheet scrim fade.
  Duration get dialog => normal;

  /// Sheet slide in (320 ms in the spec).
  Duration get sheetIn =>
      reduced ? Duration.zero : const Duration(milliseconds: 320);

  /// Sheet slide out (250 ms in the spec).
  Duration get sheetOut =>
      reduced ? Duration.zero : const Duration(milliseconds: 250);

  static SvMotion of(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false
      ? reducedMotion
      : standard;
}
