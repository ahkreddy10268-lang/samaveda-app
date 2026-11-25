import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/brand_page.dart';

/// Events tab. No approved events exist yet, so it shows a finished empty
/// state rather than sample events.
class EventsScreen extends StatelessWidget {
  const EventsScreen({super.key, this.onBookDemo});

  final VoidCallback? onBookDemo;

  @override
  Widget build(BuildContext context) => BrandPage(
    title: 'Events',
    subtitle: 'Academy events and workshops.',
    children: <Widget>[
      BrandEmptyState(
        icon: Icons.event_outlined,
        title: 'No upcoming events yet',
        message:
            "Academy events and workshops will appear here as they're "
            'announced.',
        actionLabel: onBookDemo == null ? null : 'Book a Free Demo Class',
        onAction: onBookDemo,
      ),
    ],
  );
}
