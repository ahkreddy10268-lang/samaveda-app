import 'package:material_ui/material_ui.dart';

import '../../../../core/content/media_ref.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/brand_button.dart';
import '../../../../core/widgets/brand_lockup.dart';
import '../../../../core/widgets/replaceable_image.dart';
import '../../domain/guest_home_content.dart';

/// Figma `hero-banner`: photo + maroon scrim, brand lockup top-left, eyebrow,
/// title and CTA bottom-left. The Figma star action is removed (decision 10).
///
/// Height is a minimum (320 pt), not fixed, so large text sizes grow the hero
/// instead of clipping it.
class HeroBanner extends StatelessWidget {
  const HeroBanner({
    super.key,
    required this.brandName,
    required this.hero,
    required this.onBookDemo,
    this.logo,
  });

  final String brandName;
  final MediaRef? logo;
  final HeroContent hero;
  final VoidCallback onBookDemo;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final AppTokens tokens = AppTokens.of(context);
    final TextTheme text = Theme.of(context).textTheme;

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSize.heroMinHeight),
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: ExcludeSemantics(
              child: ReplaceableImage(
                media: hero.image,
                placeholderColor: scheme.primary,
              ),
            ),
          ),
          Positioned.fill(child: ColoredBox(color: tokens.heroScrim)),
          Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSize.contentMaxWidth,
                minHeight: AppSize.heroMinHeight,
              ),
              child: IntrinsicHeight(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpace.xxl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      BrandLockup(
                        name: brandName,
                        logo: logo,
                        color: tokens.onHero,
                      ),
                      const SizedBox(height: AppSpace.xxl),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          _Eyebrow(text: hero.eyebrow),
                          const SizedBox(height: AppSpace.s),
                          Semantics(
                            header: true,
                            child: Text(
                              hero.title,
                              style: text.displaySmall?.copyWith(
                                color: tokens.onHero,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpace.l),
                          BrandButton(
                            label: hero.ctaLabel,
                            onPressed: onBookDemo,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Ivory overline with a short gold accent line (decision 3). The visible
/// text is upper-case; screen readers get the sentence-case original.
class _Eyebrow extends StatelessWidget {
  const _Eyebrow({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final AppTokens tokens = AppTokens.of(context);
    return Semantics(
      label: text,
      excludeSemantics: true,
      child: Row(
        children: <Widget>[
          Container(
            width: AppSize.accentLineWidth,
            height: AppSize.accentLineHeight,
            color: tokens.accentLine,
          ),
          const SizedBox(width: AppSpace.s),
          Flexible(
            child: Text(
              text.toUpperCase(),
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: tokens.onHero),
            ),
          ),
        ],
      ),
    );
  }
}
