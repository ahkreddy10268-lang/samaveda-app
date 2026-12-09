import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';

import '../../../core/content/media_ref.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/brand_lockup.dart';
import '../../../core/widgets/replaceable_image.dart';
import '../data/onboarding_content.dart';

/// Splash (Figma `screen-splash`, node 12652:20627).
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
    if (mounted) widget.onReady(context, results.first! as bool);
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

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final Animation<double> fade = CurvedAnimation(
      parent: _intro,
      curve: SvMotion.emphasized,
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.systemBars,
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpace.x3l),
              child: FadeTransition(
                opacity: fade,
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.96, end: 1).animate(fade),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      if (widget.logo == null) ...<Widget>[
                        const _LogoTile(logo: null),
                        const SizedBox(height: AppSpace.xxl),
                        Semantics(
                          header: true,
                          child: Text(
                            widget.brandName,
                            textAlign: TextAlign.center,
                            style: text.displaySmall?.copyWith(
                              color: scheme.primary,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      ] else
                        // The logo carries the name; it is the screen-reader
                        // heading, with no text drawn under it.
                        Semantics(
                          header: true,
                          label: widget.brandName,
                          image: true,
                          excludeSemantics: true,
                          child: _LogoTile(logo: widget.logo),
                        ),
                      const SizedBox(height: AppSpace.x3l),
                      const _LoadingDots(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Figma `mandala-watermark` (180, r32) holding `logo-circle` (120, r32).
class _LogoTile extends StatelessWidget {
  const _LogoTile({required this.logo});

  final MediaRef? logo;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final MediaRef? mark = logo;
    if (mark != null) {
      return ExcludeSemantics(
        child: SizedBox(
          width: 280,
          height: 280 / BrandLockup.logoAspect,
          child: ReplaceableImage(media: mark, fit: BoxFit.contain),
        ),
      );
    }
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: 180,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              ReplaceableImage(
                media: OnboardingContent.splashMandala,
                placeholderColor: scheme.surfaceContainer,
              ),
              Container(
                width: 120,
                height: 120,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: scheme.primary,
                  borderRadius: BorderRadius.circular(32),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: scheme.primary.withValues(alpha: 0.2),
                      offset: const Offset(0, 8),
                      blurRadius: 12,
                    ),
                  ],
                ),
                child: mark == null
                    ? Text(
                        'S',
                        style: Theme.of(context).textTheme.displaySmall
                            ?.copyWith(fontSize: 32, color: scheme.secondary),
                      )
                    : ReplaceableImage(media: mark, fit: BoxFit.contain),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Figma three-dot row (maroon at 100 / 50 / 20 %), animated as a
/// loading pulse; static under reduced motion.
class _LoadingDots extends StatefulWidget {
  const _LoadingDots();

  @override
  State<_LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<_LoadingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color dot = Theme.of(context).colorScheme.primary;
    const List<double> rest = <double>[1, 0.5, 0.2];
    return Semantics(
      label: 'Loading',
      child: AnimatedBuilder(
        animation: _c,
        builder: (BuildContext context, _) {
          final int lead = _c.isAnimating ? (_c.value * 3).floor() % 3 : 0;
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              for (int i = 0; i < 3; i++)
                Padding(
                  padding: EdgeInsets.only(left: i == 0 ? 0 : 8),
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: dot.withValues(alpha: rest[(i - lead) % 3]),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
