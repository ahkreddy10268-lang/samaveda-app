import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';

import '../../../core/content/media_ref.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/pill_button.dart';
import '../../../core/widgets/replaceable_image.dart';
import '../data/onboarding_content.dart';

/// How the user left onboarding.
enum OnboardingExit { skip, explore, bookDemo }

/// Onboarding 1–3 (Figma `screen-onboarding-1..3`).
///
/// Skip stays on every page, as designed. Pages 1–2 end with page dots and
/// Next; page 3 swaps them for the two actions and centred dots. Android
/// Back steps to the previous page, and leaves the app from page 1.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.onFinished,
    this.pages = OnboardingContent.pages,
  });

  final void Function(BuildContext context, OnboardingExit exit) onFinished;
  final List<OnboardingPage> pages;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _page = 0;

  bool get _isLast => _page == widget.pages.length - 1;

  Duration _duration(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context)
      ? Duration.zero
      : SvMotion.standard.slow;

  void _goTo(int page) {
    final Duration d = _duration(context);
    if (d == Duration.zero) {
      _controller.jumpToPage(page);
    } else {
      _controller.animateToPage(page, duration: d, curve: SvMotion.emphasized);
    }
  }

  void _finish(OnboardingExit exit) => widget.onFinished(context, exit);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final int count = widget.pages.length;
    return PopScope(
      canPop: _page == 0,
      onPopInvokedWithResult: (bool didPop, _) {
        if (!didPop) _goTo(_page - 1);
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: AppTheme.systemBars,
        child: Scaffold(
          body: SafeArea(
            child: Column(
              children: <Widget>[
                Expanded(
                  child: Stack(
                    children: <Widget>[
                      PageView.builder(
                        controller: _controller,
                        itemCount: count,
                        onPageChanged: (int p) => setState(() => _page = p),
                        itemBuilder: (BuildContext context, int i) => _PageBody(
                          page: widget.pages[i],
                          compact: i == count - 1,
                        ),
                      ),
                      Positioned(
                        top: AppSpace.s,
                        right: AppSpace.s,
                        child: _SkipButton(
                          onPressed: () => _finish(OnboardingExit.skip),
                        ),
                      ),
                    ],
                  ),
                ),
                AnimatedSwitcher(
                  duration: _duration(context),
                  child: _isLast
                      ? _FinalActions(
                          key: const ValueKey<String>('final'),
                          index: _page,
                          count: count,
                          onBookDemo: () => _finish(OnboardingExit.bookDemo),
                          onExplore: () => _finish(OnboardingExit.explore),
                        )
                      : _NextRow(
                          key: const ValueKey<String>('next'),
                          index: _page,
                          count: count,
                          onNext: () => _goTo(_page + 1),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Hero image + eyebrow, title and (review-only) body.
class _PageBody extends StatelessWidget {
  const _PageBody({required this.page, required this.compact});

  final OnboardingPage page;

  /// Page 3 in Figma: 28/36 title and tighter spacing to fit the actions.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final AppTokens tokens = AppTokens.of(context);
    final bool showBody = ContentPolicyScope.of(context).showPendingCopy;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        // Figma: 420 pt hero in a ~730 pt page; scale down on short screens.
        // Without the (unverified) body copy the photo takes the freed space
        // so the page stays balanced.
        final double heroHeight = showBody
            ? math.min(420, box.maxHeight * 0.575)
            : math.min(500, box.maxHeight * 0.68);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SizedBox(
              height: heroHeight,
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  ReplaceableImage(media: page.image),
                  ColoredBox(color: scheme.primary.withValues(alpha: 0.3)),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  AppSpace.xxl,
                  compact ? AppSpace.xxl : AppSpace.x3l,
                  AppSpace.xxl,
                  compact ? AppSpace.xl : AppSpace.xxl,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppSize.contentMaxWidth,
                    ),
                    // Full width: short titles stay on the left margin.
                    child: SizedBox(
                      width: double.infinity,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            page.eyebrow.toUpperCase(),
                            semanticsLabel: page.eyebrow,
                            style: text.labelSmall?.copyWith(
                              color: tokens.link,
                            ),
                          ),
                          SizedBox(height: compact ? AppSpace.m : AppSpace.l),
                          Semantics(
                            header: true,
                            child: Text(
                              page.title,
                              style: text.displaySmall?.copyWith(
                                color: scheme.primary,
                                fontSize: compact ? 28 : 32,
                                height: compact ? 36 / 28 : 38 / 32,
                              ),
                            ),
                          ),
                          if (showBody) ...<Widget>[
                            SizedBox(height: compact ? AppSpace.m : AppSpace.l),
                            Text(
                              page.body,
                              style: text.bodyMedium?.copyWith(height: 22 / 14),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// White "SKIP" over the hero (Manrope SemiBold 14, 1 pt tracking).
class _SkipButton extends StatelessWidget {
  const _SkipButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: AppTokens.of(context).onHero,
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.l),
        textStyle: Theme.of(context).textTheme.bodyMedium
            ?.copyWith(fontWeight: FontWeight.w600, letterSpacing: 1),
      ),
      child: Text(
        OnboardingContent.skip.toUpperCase(),
        semanticsLabel: 'Skip introduction',
      ),
    );
  }
}

/// Pages 1–2 footer: dots left, "Next ›" right.
class _NextRow extends StatelessWidget {
  const _NextRow({
    super.key,
    required this.index,
    required this.count,
    required this.onNext,
  });

  final int index;
  final int count;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final Color brand = Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.xxl,
        0,
        AppSpace.s,
        AppSpace.xxl,
      ),
      child: Row(
        children: <Widget>[
          PageDots(index: index, count: count),
          const Spacer(),
          TextButton(
            onPressed: onNext,
            style: TextButton.styleFrom(
              foregroundColor: brand,
              minimumSize: const Size(48, 48),
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.l),
              textStyle: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Text(OnboardingContent.next),
                const SizedBox(width: AppSpace.s),
                Icon(Icons.chevron_right_rounded, size: 20, color: brand),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Page 3 footer: filled + outlined 52 pt pills, then centred dots.
class _FinalActions extends StatelessWidget {
  const _FinalActions({
    super.key,
    required this.index,
    required this.count,
    required this.onBookDemo,
    required this.onExplore,
  });

  final int index;
  final int count;
  final VoidCallback onBookDemo;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.xxl,
        AppSpace.s,
        AppSpace.xxl,
        AppSpace.xxl,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSize.contentMaxWidth),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            PillButton.filled(
              label: OnboardingContent.bookDemo,
              onPressed: onBookDemo,
            ),
            const SizedBox(height: AppSpace.m),
            PillButton.outlined(
              label: OnboardingContent.explore,
              onPressed: onExplore,
            ),
            const SizedBox(height: AppSpace.xxl),
            Center(
              child: PageDots(index: index, count: count),
            ),
          ],
        ),
      ),
    );
  }
}

/// Figma page indicator: active 24×6 maroon pill, others 6×6 grey at 50 %.
class PageDots extends StatelessWidget {
  const PageDots({super.key, required this.index, required this.count});

  final int index;
  final int count;

  @override
  Widget build(BuildContext context) {
    final Color active = Theme.of(context).colorScheme.primary;
    final Color idle = AppTokens.of(context).navIconInactive
        .withValues(alpha: 0.5);
    return Semantics(
      label: 'Page ${index + 1} of $count',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (int i = 0; i < count; i++)
            AnimatedContainer(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : SvMotion.standard.normal,
              margin: EdgeInsets.only(left: i == 0 ? 0 : AppSpace.s),
              width: i == index ? 24 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: i == index ? active : idle,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
        ],
      ),
    );
  }
}
