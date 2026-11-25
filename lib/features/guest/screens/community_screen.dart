import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/brand_page.dart';

/// Community tab (public content only; student-only and alumni-only groups
/// are never shown to guests). No approved highlights exist yet.
class CommunityScreen extends StatelessWidget {
  const CommunityScreen({super.key, this.onBookDemo});

  final VoidCallback? onBookDemo;

  @override
  Widget build(BuildContext context) => BrandPage(
    title: 'Community',
    subtitle: 'Highlights from the SaMaVeDa community.',
    children: <Widget>[
      BrandEmptyState(
        icon: Icons.groups_outlined,
        title: 'Community highlights coming soon',
        message:
            'Public highlights from SaMaVeDa Music Academy will be shared '
            'here.',
        actionLabel: onBookDemo == null ? null : 'Book a Free Demo Class',
        onAction: onBookDemo,
      ),
    ],
  );
}
