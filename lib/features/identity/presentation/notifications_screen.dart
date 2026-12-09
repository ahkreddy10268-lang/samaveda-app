import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';

import '../../../core/widgets/brand_page.dart';
import '../../../core/widgets/detail_page.dart';
import '../../../core/widgets/pending_feature_card.dart';

/// Blueprint v2 G10 "Notifications" (`12703:1810`): shared by signed-in
/// roles. No notification service exists yet, so it is the designed empty
/// state plus what push alerts wait for.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) => const DetailPage(
    title: 'Notifications',
    children: <Widget>[
      BrandEmptyState(
        icon: Icons.notifications_none_outlined,
        title: 'No notifications yet',
        message:
            'Academy updates will appear here once notifications are '
            'switched on.',
      ),
      SizedBox(height: SvSpace.s12),
      PendingFeatureCard(
        icon: Icons.notifications_none_outlined,
        title: 'Push notifications',
        message: 'Alerts on your phone for messages and class changes.',
        waitingFor:
            'Needs a notification service on the real Firebase project.',
      ),
    ],
  );
}
