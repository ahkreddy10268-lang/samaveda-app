import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/replaceable_image.dart';
import '../data/onboarding_content.dart';

/// How the user left onboarding.
enum OnboardingExit { skip, explore, bookDemo }

/// Onboarding 1–3 — Google Stitch G02–G04. Skip on pages 1–2, "Ready" on
/// page 3. Android Back steps to the previous page, and leaves from page 1.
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
    final SvColors c = SvColors.of(context);
    final int count = widget.pages.length;
    return PopScope(
      canPop: _page == 0,
      onPopInvokedWithResult: (bool didPop, _) {
        if (!didPop) _goTo(_page - 1);
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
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
              child: Column(
                children: <Widget>[
                  _TopBar(
                    page: _page,
                    isLast: _isLast,
                    onBack: () => _goTo(_page - 1),
                    onSkip: () => _finish(OnboardingExit.skip),
                  ),
                  Expanded(
                    child: PageView.builder(
                      controller: _controller,
                      itemCount: count,
                      onPageChanged: (int p) => setState(() => _page = p),
                      itemBuilder: (BuildContext context, int i) =>
                          _PageBody(page: widget.pages[i]),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      SvSpace.s20,
                      SvSpace.s8,
                      SvSpace.s20,
                      SvSpace.s20,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            PageDots(index: _page, count: count),
                            const Spacer(),
                            ExcludeSemantics(
                              child: Text(
                                'STEP ${_page + 1} OF $count',
                                style: SvType.overline.copyWith(
                                  color: c.textSecondaryAa,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: SvSpace.s16),
                        AnimatedSwitcher(
                          duration: _duration(context),
                          child: _isLast
                              ? Column(
                                  key: const ValueKey<String>('final'),
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    SvPill(
                                      label: OnboardingContent.explore,
                                      height: 48,
                                      trailingIcon: Icons.arrow_forward_rounded,
                                      onPressed: () =>
                                          _finish(OnboardingExit.explore),
                                    ),
                                    const SizedBox(height: SvSpace.s8),
                                    SvPill(
                                      label: OnboardingContent.bookDemo,
                                      height: 48,
                                      style: SvPillStyle.outlined,
                                      icon: Icons.calendar_today_outlined,
                                      onPressed: () =>
                                          _finish(OnboardingExit.bookDemo),
                                    ),
                                  ],
                                )
                              : SvPill(
                                  key: const ValueKey<String>('next'),
                                  label: OnboardingContent.next,
                                  height: 48,
                                  trailingIcon: Icons.arrow_forward_rounded,
                                  onPressed: () => _goTo(_page + 1),
                                ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Stitch header: back (pages 2–3), wordmark, Skip or "Ready".
class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.page,
    required this.isLast,
    required this.onBack,
    required this.onSkip,
  });

  final int page;
  final bool isLast;
  final VoidCallback onBack;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return SizedBox(
      height: 56,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: SvSpace.s12),
        child: Row(
          children: <Widget>[
            if (page > 0)
              Semantics(
                button: true,
                label: 'Back',
                excludeSemantics: true,
                child: IconButton(
                  onPressed: onBack,
                  style: IconButton.styleFrom(
                    backgroundColor: c.white,
                    side: BorderSide(color: c.divider),
                  ),
                  icon: Icon(
                    Icons.arrow_back_rounded,
                    size: 18,
                    color: c.primary,
                  ),
                ),
              )
            else
              const SizedBox(width: SvSpace.s8),
            const SizedBox(width: SvSpace.s8),
            Expanded(
              child: Text(
                'SaMaVeDa',
                style: SvType.h3.copyWith(color: c.primary, letterSpacing: 1),
              ),
            ),
            if (isLast)
              Padding(
                padding: const EdgeInsets.only(right: SvSpace.s8),
                child: Text(
                  OnboardingContent.ready.toUpperCase(),
                  style: SvType.overline.copyWith(
                    color: c.accent,
                    letterSpacing: 1.2,
                  ),
                ),
              )
            else
              SvTextAction(
                label: OnboardingContent.skip,
                semanticLabel: 'Skip introduction',
                style: SvType.label.copyWith(color: c.textPrimary),
                onPressed: onSkip,
              ),
          ],
        ),
      ),
    );
  }
}

/// Rounded photo card with an ivory eyebrow chip, then title and body.
class _PageBody extends StatelessWidget {
  const _PageBody({required this.page});

  final OnboardingPage page;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        final double heroHeight = math.min(320, box.maxHeight * 0.55);
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: SvSpace.s20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                height: heroHeight,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: c.brandFill,
                  borderRadius: BorderRadius.circular(SvRadius.xl),
                  border: Border.all(color: c.divider),
                  boxShadow: SvShadow.elevated,
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    ReplaceableImage(media: page.image),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          stops: const <double>[0, 0.4],
                          colors: <Color>[
                            c.brandFill.withValues(alpha: 0.55),
                            c.brandFill.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: SvSpace.s12,
                      bottom: SvSpace.s12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: SvSpace.s12,
                          vertical: SvSpace.s4,
                        ),
                        decoration: BoxDecoration(
                          color: c.white,
                          borderRadius: BorderRadius.circular(SvRadius.full),
                          border: Border.all(color: c.divider),
                        ),
                        child: Text(
                          page.eyebrow.toUpperCase(),
                          semanticsLabel: page.eyebrow,
                          style: SvType.overline.copyWith(
                            color: c.primary,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: SvSpace.s24),
              Semantics(
                header: true,
                child: Text(
                  page.title,
                  style: SvType.display.copyWith(color: c.textPrimary),
                ),
              ),
              const SizedBox(height: SvSpace.s8),
              Text(
                page.body,
                style: SvType.body.copyWith(color: c.textSecondaryAa),
              ),
              const SizedBox(height: SvSpace.s16),
            ],
          ),
        );
      },
    );
  }
}

/// Stitch step dots: done gold, current maroon pill, upcoming sand.
class PageDots extends StatelessWidget {
  const PageDots({super.key, required this.index, required this.count});

  final int index;
  final int count;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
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
              margin: EdgeInsets.only(left: i == 0 ? 0 : SvSpace.s4),
              width: i == index ? 24 : 8,
              height: 4,
              decoration: BoxDecoration(
                color: i == index
                    ? c.primary
                    : i < index
                    ? c.gold300
                    : c.divider,
                borderRadius: BorderRadius.circular(SvRadius.full),
              ),
            ),
        ],
      ),
    );
  }
}
