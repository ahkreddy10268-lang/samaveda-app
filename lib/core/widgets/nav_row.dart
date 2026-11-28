import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';

/// Guest Home feature-row pattern as a tappable row: 40 pt maroon disc with
/// a gold icon, Cormorant title, optional subtitle, trailing chevron (or a
/// lock for members-only destinations).
class NavRow extends StatelessWidget {
  const NavRow({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.locked = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final AppTokens tokens = AppTokens.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final String? sub = subtitle;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.s),
      child: Semantics(
        button: true,
        label: <String>[title, ?sub, if (locked) 'members only'].join(', '),
        excludeSemantics: true,
        child: Material(
          color: scheme.surfaceContainer,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg + 4),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.l,
                vertical: AppSpace.l,
              ),
              child: Row(
                children: <Widget>[
                  Container(
                    width: AppSize.featureDisc,
                    height: AppSize.featureDisc,
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Icon(
                      icon,
                      size: AppSize.featureIcon + 2,
                      color: scheme.primary,
                    ),
                  ),
                  const SizedBox(width: AppSpace.l),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(title, style: text.titleMedium),
                        if (sub != null)
                          Text(
                            sub,
                            style: text.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Icon(
                    locked ? Icons.lock_outline : Icons.chevron_right_rounded,
                    color: locked ? tokens.link : scheme.primary,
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
