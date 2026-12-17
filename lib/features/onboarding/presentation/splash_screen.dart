import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';

import '../../../core/content/media_ref.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/brand_lockup.dart';
import '../../../core/widgets/replaceable_image.dart';

/// Splash — Google Stitch G01 "Editorial Arch".
///
/// Shows the brand while [load] reads first-run state, for at least
/// [minDuration] so the mark doesn't flash, then calls [onReady].
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.brandName,
    required this.load,
    required this.onReady,
    this.minDuration = defaultDuration,
    this.logo,
  });

  static const Duration defaultDuration = Duration(milliseconds: 1200);

  final String brandName;
  final Future<bool> Function() load;
  final void Function(BuildContext context, bool onboardingCompleted) onReady;
  final Duration minDuration;

  /// Final logo. Until supplied, the Figma "S" monogram fills the slot.
  final MediaRef? logo;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: SvMotion.standard.slow,
  );

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    final List<Object?> results = await Future.wait<Object?>(<Future<Object?>>[
      widget.load(),
      Future<void>.delayed(widget.minDuration),
    ]);
    _leave(results.first! as bool);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Reduced motion: show the final frame without animating.
    if (MediaQuery.disableAnimationsOf(context)) {
      _intro.value = 1;
    } else if (!_intro.isAnimating && _intro.value == 0) {
      _intro.forward();
    }
  }

  @override
  void dispose() {
    _intro.dispose();
    super.dispose();
  }

  /// Stitch "First-Time Visitor" / "Returning Visitor": leave early.
  bool _left = false;
  void _leave(bool onboardingCompleted) {
    if (_left || !mounted) return;
    _left = true;
    widget.onReady(context, onboardingCompleted);
  }

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final Animation<double> fade = CurvedAnimation(
      parent: _intro,
      curve: SvMotion.emphasized,
    );
    final MediaRef? logo = widget.logo;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.systemBars,
      child: Scaffold(
        backgroundColor: c.background,
        body: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[c.background, c.surface],
            ),
          ),
          child: SafeArea(
            child: FadeTransition(
              opacity: fade,
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints box) {
                  final double archH = (box.maxHeight * 0.48).clamp(220, 380);
                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      SvSpace.s20,
                      SvSpace.s24,
                      SvSpace.s20,
                      SvSpace.s24,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: box.maxHeight - SvSpace.s48,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Column(
                            children: <Widget>[
                              if (logo == null)
                                Semantics(
                                  header: true,
                                  child: Text(
                                    widget.brandName,
                                    textAlign: TextAlign.center,
                                    style: SvType.h1.copyWith(color: c.primary),
                                  ),
                                )
                              else
                                Semantics(
                                  header: true,
                                  label: widget.brandName,
                                  image: true,
                                  excludeSemantics: true,
                                  child: SizedBox(
                                    width: 180,
                                    height: 180 / BrandLockup.logoAspect,
                                    child: ReplaceableImage(
                                      media: logo,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ),
                              const SizedBox(height: SvSpace.s24),
                              ScaleTransition(
                                scale: Tween<double>(
                                  begin: 0.96,
                                  end: 1,
                                ).animate(fade),
                                child: _Arch(height: archH),
                              ),
                            ],
                          ),
                          Column(
                            children: <Widget>[
                              const SizedBox(height: SvSpace.s24),
                              Text(
                                'Learn · Practice · Grow · Perform',
                                textAlign: TextAlign.center,
                                style: SvType.h2.copyWith(color: c.primary),
                              ),
                              const SizedBox(height: SvSpace.s12),
                              _Progress(duration: widget.minDuration),
                              const SizedBox(height: SvSpace.s24),
                              Row(
                                children: <Widget>[
                                  Expanded(
                                    child: SvPill(
                                      label: 'First-Time Visitor',
                                      height: 44,
                                      trailingIcon: Icons.arrow_forward_rounded,
                                      onPressed: () => _leave(false),
                                    ),
                                  ),
                                  const SizedBox(width: SvSpace.s8),
                                  Expanded(
                                    child: SvPill(
                                      label: 'Returning Visitor',
                                      height: 44,
                                      style: SvPillStyle.outlined,
                                      onPressed: () => _leave(true),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Stitch editorial arch: violin and keyboard photo, maroon fade, eyebrow.
class _Arch extends StatelessWidget {
  const _Arch({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final double w = height * 0.8;
    final BorderRadius r = BorderRadius.vertical(
      top: Radius.circular(w / 2),
      bottom: const Radius.circular(SvRadius.xl),
    );
    return Container(
      width: w,
      height: height,
      padding: const EdgeInsets.all(SvSpace.s4),
      decoration: BoxDecoration(
        color: c.white,
        borderRadius: r,
        border: Border.all(color: c.divider),
        boxShadow: SvShadow.elevated,
      ),
      child: ClipRRect(
        borderRadius: r,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            Image.asset(
              'assets/stitch/splash_arch.jpg',
              fit: BoxFit.cover,
              excludeFromSemantics: true,
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  stops: const <double>[0, 0.18, 0.55],
                  colors: <Color>[
                    c.brandFill,
                    c.brandFill,
                    c.brandFill.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: SvSpace.s16,
              child: Text(
                'INDIAN CLASSICAL HERITAGE',
                textAlign: TextAlign.center,
                style: SvType.overline.copyWith(
                  color: c.accentOnBrand,
                  letterSpacing: 2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Preparing your studio": a gold bar that fills while the app loads.
/// Static (half full) under reduced motion.
class _Progress extends StatelessWidget {
  const _Progress({required this.duration});

  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final bool reduced = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      label: 'Loading',
      excludeSemantics: true,
      child: Column(
        children: <Widget>[
          SizedBox(
            width: 88,
            height: 4,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(SvRadius.full),
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(
                  begin: reduced ? 0.5 : 0,
                  end: reduced ? 0.5 : 1,
                ),
                duration: reduced ? Duration.zero : duration,
                builder: (BuildContext context, double v, _) =>
                    LinearProgressIndicator(
                      value: v,
                      minHeight: 4,
                      color: c.gold300,
                      backgroundColor: c.divider,
                    ),
              ),
            ),
          ),
          const SizedBox(height: SvSpace.s8),
          Text(
            'PREPARING YOUR STUDIO',
            style: SvType.overline.copyWith(
              color: c.textSecondaryAa,
              letterSpacing: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
