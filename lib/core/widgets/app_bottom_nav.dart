import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';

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
  Widget build(BuildContext context) => SvFloatingNav(
    tabs: <SvNavTab>[
      for (final AppNavDestination d in destinations)
        (
          label: d.label,
          icon: (Color col) => d.iconAsset != null
              ? SvgPicture.asset(
                  d.iconAsset!,
                  width: 20,
                  height: 20,
                  colorFilter: ColorFilter.mode(col, BlendMode.srcIn),
                  excludeFromSemantics: true,
                )
              : Icon(d.icon, size: 20, color: col),
        ),
    ],
    currentIndex: selectedIndex,
    onSelect: onSelected,
  );
}
