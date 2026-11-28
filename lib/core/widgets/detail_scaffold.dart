import 'package:material_ui/material_ui.dart';

import '../content/media_ref.dart';
import '../theme/app_tokens.dart';
import 'pill_button.dart';
import 'replaceable_image.dart';

/// Detail page shell: scrolling [slivers] above a sticky primary CTA
/// (Figma `sticky-cta`: 1 px sand divider, 16 pt padding, 52 pt pill).
class DetailScaffold extends StatelessWidget {
  const DetailScaffold({
    super.key,
    required this.slivers,
    required this.ctaLabel,
    required this.onCta,
    this.demoCta = false,
  });

  /// Renders the CTA as the gold demo pill (D27).
  final bool demoCta;

  final List<Widget> slivers;
  final String ctaLabel;

  /// Null disables the CTA (e.g. until required choices are made).
  final VoidCallback? onCta;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Column(
      children: <Widget>[
        Expanded(child: CustomScrollView(slivers: slivers)),
        DecoratedBox(
          decoration: BoxDecoration(
            color: scheme.surface,
            border: Border(top: BorderSide(color: scheme.surfaceContainer)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.l),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSize.contentMaxWidth,
                ),
                child: demoCta
                    ? PillButton.cta(label: ctaLabel, onPressed: onCta)
                    : PillButton.filled(label: ctaLabel, onPressed: onCta),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Figma `course-hero` / `branch-hero`: photo under a 40 % maroon scrim
/// (or a [backdrop] where no approved photo exists), back button top-left,
/// optional gold [label] and a white title.
class DetailHero extends StatelessWidget {
  const DetailHero({
    super.key,
    this.media,
    this.backdrop,
    required this.title,
    required this.height,
    required this.backTooltip,
    required this.onBack,
    this.label,
  });

  final MediaRef? media;

  /// Replaces photo and scrim, e.g. the brand backdrop.
  final Widget? backdrop;
  final String title;
  final String? label;
  final double height;
  final String backTooltip;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final AppTokens tokens = AppTokens.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final String? chip = label;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: height),
      child: Stack(
        children: <Widget>[
          if (backdrop case final Widget b)
            Positioned.fill(child: b)
          else ...<Widget>[
            Positioned.fill(child: ReplaceableImage(media: media)),
            Positioned.fill(
              child: ColoredBox(color: scheme.primary.withValues(alpha: 0.4)),
            ),
          ],
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.xs,
              AppSpace.xs,
              AppSpace.l,
              AppSpace.l,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: height - AppSpace.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  BackSquareButton(
                    tooltip: backTooltip,
                    onPressed: onBack,
                    // Sand fill reads on any photo or backdrop (review V-7).
                    background: Theme.of(context).colorScheme.surfaceContainer,
                    iconColor: Theme.of(context).colorScheme.primary,
                    icon: Icons.chevron_left_rounded,
                  ),
                  const SizedBox(height: AppSpace.x5l),
                  Padding(
                    padding: const EdgeInsets.only(left: AppSpace.m),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        if (chip != null) ...<Widget>[
                          ExcludeSemantics(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpace.m,
                                vertical: AppSpace.xs,
                              ),
                              decoration: BoxDecoration(
                                // Figma gold #B8860B gives white text 3.25:1;
                                // the approved darker gold gives 5.3:1.
                                color: tokens.ctaBackground,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.md,
                                ),
                              ),
                              child: Text(
                                chip.toUpperCase(),
                                style: text.labelSmall?.copyWith(
                                  color: tokens.ctaForeground,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpace.xs),
                        ],
                        Semantics(
                          header: true,
                          child: Text(
                            title,
                            style: text.displaySmall?.copyWith(
                              color: tokens.onHero,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Figma 36 pt rounded-square back button inside a 48 dp touch target.
class BackSquareButton extends StatelessWidget {
  const BackSquareButton({
    super.key,
    required this.tooltip,
    required this.onPressed,
    required this.background,
    required this.iconColor,
    this.icon = Icons.arrow_back_rounded,
  });

  final String tooltip;
  final VoidCallback onPressed;
  final Color background;
  final Color iconColor;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        excludeSemantics: true,
        child: InkResponse(
          onTap: onPressed,
          radius: 24,
          child: SizedBox.square(
            dimension: 48,
            child: Center(
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
