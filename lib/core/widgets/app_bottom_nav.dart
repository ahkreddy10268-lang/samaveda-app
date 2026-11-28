import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';

@immutable
class AppNavDestination {
  const AppNavDestination({required this.label, this.iconAsset, this.icon})
    : assert(iconAsset != null || icon != null);

  final String label;

  /// Figma SVG icon; or a Material [icon] where no Figma asset exists.
  final String? iconAsset;
  final IconData? icon;
}

/// Guest tab bar (Figma `nav-bar` component instance).
///
/// 64 pt tall, 1 px top divider, Figma SVG icons tinted per state. Sits above
/// the native system navigation bar via [SafeArea] (owner decision 7).
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
  });

  static const List<AppNavDestination> guestDestinations = <AppNavDestination>[
    AppNavDestination(label: 'Home', iconAsset: 'assets/icons/nav_home.svg'),
    AppNavDestination(
      label: 'Courses',
      iconAsset: 'assets/icons/nav_courses.svg',
    ),
    AppNavDestination(
      label: 'Events',
      iconAsset: 'assets/icons/nav_events.svg',
    ),
    AppNavDestination(
      label: 'Community',
      iconAsset: 'assets/icons/nav_community.svg',
    ),
    AppNavDestination(
      label: 'Journey',
      iconAsset: 'assets/icons/nav_journey.svg',
    ),
  ];

  final List<AppNavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSize.navBarHeight),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.s,
              vertical: AppSpace.xs,
            ),
            child: Row(
              children: <Widget>[
                for (int i = 0; i < destinations.length; i++)
                  Expanded(
                    child: _NavItem(
                      destination: destinations[i],
                      selected: i == selectedIndex,
                      position: i + 1,
                      count: destinations.length,
                      onTap: () => onSelected(i),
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

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.destination,
    required this.selected,
    required this.position,
    required this.count,
    required this.onTap,
  });

  final AppNavDestination destination;
  final bool selected;
  final int position;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final AppTokens tokens = AppTokens.of(context);
    final Color iconColor = selected ? scheme.primary : tokens.navIconInactive;
    final Color labelColor = selected
        ? scheme.primary
        : tokens.navLabelInactive;
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: '${destination.label}, tab $position of $count',
      // InkWell contributes the tap and focus actions to this node; only the
      // visual icon and label are excluded, so the node keeps one label.
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: ExcludeSemantics(
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpace.s),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  if (destination.iconAsset case final String asset)
                    SvgPicture.asset(
                      asset,
                      width: AppSize.navIcon,
                      height: AppSize.navIcon,
                      colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
                      excludeFromSemantics: true,
                    )
                  else
                    Icon(
                      destination.icon,
                      size: AppSize.navIcon,
                      color: iconColor,
                    ),
                  const SizedBox(height: AppSpace.xs),
                  // Labels grow to 1.2× at most and wrap rather than end in
                  // "…" (design decision D31).
                  MediaQuery.withClampedTextScaling(
                    maxScaleFactor: 1.2,
                    child: Text(
                      destination.label,
                      maxLines: 2,
                      softWrap: true,
                      textAlign: TextAlign.center,
                      style: AppTypography.navLabel.copyWith(
                        color: labelColor,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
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
