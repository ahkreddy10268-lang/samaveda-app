import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../domain/guest_home_content.dart';

/// Figma "Why choose" row: 40 pt maroon disc with an 18 pt gold icon, title
/// and body, on a sand card with 16 pt radius and padding.
class HighlightRow extends StatelessWidget {
  const HighlightRow({super.key, required this.highlight});

  static const Map<HighlightIcon, String> _iconAssets = <HighlightIcon, String>{
    HighlightIcon.star: 'assets/icons/feature_star.svg',
    // Figma uses a settings gear here — a placeholder awaiting a final icon.
    HighlightIcon.curriculum: 'assets/icons/feature_settings.svg',
  };

  final Highlight highlight;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final AppTokens tokens = AppTokens.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSpace.l),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: MergeSemantics(
        child: Row(
          children: <Widget>[
            Container(
              width: AppSize.featureDisc,
              height: AppSize.featureDisc,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: scheme.primary,
                shape: BoxShape.circle,
              ),
              child: SvgPicture.asset(
                _iconAssets[highlight.icon]!,
                width: AppSize.featureIcon,
                height: AppSize.featureIcon,
                colorFilter: ColorFilter.mode(
                  tokens.iconOnBrand,
                  BlendMode.srcIn,
                ),
                excludeFromSemantics: true,
              ),
            ),
            const SizedBox(width: AppSpace.l),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(highlight.title, style: text.titleMedium),
                  const SizedBox(height: AppSpace.xs),
                  Text(highlight.body, style: text.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
