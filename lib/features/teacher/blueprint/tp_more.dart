import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';

import '../../discover/discover_routes.dart';
import '../../events/events_data.dart';
import '../../events/events_screens.dart';
import '../../identity/presentation/notifications_screen.dart';
import '../../identity/presentation/privacy_terms_screen.dart';
import '../../student/blueprint/bp_kit.dart';
import '../data/class_repository.dart' show RosterStudent;
import 'teacher_data.dart';
import 'tp_kit.dart';
import 'tp_screens.dart';
import 'tp_shell.dart';

/// Figma T12 "More" (`12705:3106`). The archived Profile (Teacher
/// Workspace) opens from the profile row; rows whose screens are not built
/// say what they wait for (D86).
class TeacherMore extends StatelessWidget {
  const TeacherMore({super.key});

  static Future<void> _pending(
    BuildContext context,
    String feature,
    String reason,
  ) => showBpDialog(
    context,
    icon: LucideIcons.info,
    title: 'Not available yet',
    message: '$feature is not available yet. $reason',
    confirm: 'OK',
  );

  static const String _records =
      'It opens when the academy’s records for it are approved.';

  @override
  Widget build(BuildContext context) {
    final TeacherScope scope = TeacherScope.of(context);
    final TeacherData d = scope.data;
    final EventsRepository? events = EventsScope.active;
    final bool real = events != null && scope.classes != null && !d.synthetic;
    return TpPage(
      children: <Widget>[
        const TpHeader(title: 'More'),
        const SizedBox(height: SvSpace.s16),
        BpMenuItem(
          icon: LucideIcons.user,
          label: d.name,
          description: d.role,
          onTap: () => tpOpen(context, const TeacherWorkspace()),
        ),
        const SizedBox(height: SvSpace.s16),
        BpMenuItem(
          icon: LucideIcons.chartLine,
          label: 'Insights',
          description: 'Academy Intelligence Center',
          onTap: () => _pending(
            context,
            'Insights',
            'It needs attendance, practice and observation records.',
          ),
        ),
        BpMenuItem(
          icon: LucideIcons.bell,
          label: 'Notifications',
          description: 'Alerts and reminders',
          onTap: () => tpOpen(context, const NotificationsScreen()),
        ),
        BpMenuItem(
          icon: LucideIcons.compass,
          label: 'Discover',
          description: 'Academy news and events',
          onTap: () => DiscoverRoutes.community(context),
        ),
        BpMenuItem(
          icon: LucideIcons.shield,
          label: 'Privacy and terms',
          description: 'How the academy uses information',
          onTap: () => tpOpen(context, const PrivacyTermsScreen()),
        ),
        const SizedBox(height: SvSpace.s16),
        BpMenuItem(
          icon: LucideIcons.messageCircleQuestion,
          label: 'Student questions',
          description: 'Parents can read every conversation',
          onTap: () => _pending(context, 'Student questions', _records),
        ),
        BpMenuItem(
          icon: LucideIcons.calendarX,
          label: 'Request leave',
          description: 'The branch admin plans cover',
          onTap: () => real
              ? tpOpen(
                  context,
                  TeacherLeave(
                    uid: scope.uid,
                    classes: scope.classes!,
                    repository: events,
                  ),
                )
              : _pending(context, 'Request leave', _records),
        ),
        BpMenuItem(
          icon: LucideIcons.music,
          label: 'Recital performers',
          description: 'Choose performers for a recital',
          onTap: () => real
              ? tpOpen(
                  context,
                  TeacherPerformers(
                    branches: scope.branches,
                    roster: scope.roster ?? const <String, RosterStudent>{},
                    repository: events,
                  ),
                )
              : _pending(context, 'Recital performers', _records),
        ),
        const SizedBox(height: SvSpace.s16),
        BpMenuItem(
          icon: LucideIcons.logOut,
          label: 'Sign out',
          danger: true,
          onTap: () => tpSignOut(context),
        ),
      ],
    );
  }
}
