import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_tokens.dart';
import '../../core/widgets/brand_page.dart';
import '../../core/widgets/nav_row.dart';
import 'discover_routes.dart';

/// The Discover tab every signed-in role shares (design decisions D7, D22):
/// public academy content, latest first, reusing the guest screens.
class DiscoverTab extends StatelessWidget {
  const DiscoverTab({super.key});

  static const String subtitle = 'News, events and courses from the academy';

  @override
  Widget build(BuildContext context) => BrandPage(
    title: 'Discover',
    subtitle: subtitle,
    children: <Widget>[
      const SizedBox(height: AppSpace.xxl),
      ...links(context),
    ],
  );

  /// The Discover destinations, latest first; shared with pages that show
  /// Discover outside a tab.
  static List<Widget> links(BuildContext context) => <Widget>[
    NavRow(
      icon: Icons.campaign_outlined,
      title: 'Latest from the academy',
      subtitle: 'Announcements and recitals',
      onTap: () => DiscoverRoutes.community(context),
    ),
    NavRow(
      icon: Icons.event_outlined,
      title: 'Events',
      subtitle: 'Concerts, workshops and festivals',
      onTap: () => DiscoverRoutes.events(context),
    ),
    NavRow(
      icon: Icons.music_note_outlined,
      title: 'Courses',
      subtitle: 'Vocal, Violin and Keyboard',
      onTap: () => DiscoverRoutes.courses(context),
    ),
    NavRow(
      icon: Icons.school_outlined,
      title: 'Our teachers',
      subtitle: 'The teachers of Vocal, Violin and Keyboard',
      onTap: () => DiscoverRoutes.faculty(context),
    ),
    NavRow(
      icon: Icons.location_on_outlined,
      title: 'Our branches',
      subtitle: 'Five branches across Hyderabad',
      onTap: () => DiscoverRoutes.branches(context),
    ),
    NavRow(
      icon: Icons.auto_stories_outlined,
      title: 'About SaMaVeDa',
      onTap: () => DiscoverRoutes.about(context),
    ),
  ];
}
