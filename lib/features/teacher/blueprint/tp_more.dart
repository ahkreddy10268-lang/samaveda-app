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
import 'teacher_stitch_more.dart';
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
    final SvColors c = SvColors.of(context);
    return BpPage(
      title: 'Profile & More',
      back: false,
      gap: 12,
      children: <Widget>[
        Text('Faculty · More', style: SvType.label.copyWith(color: c.gold700)),
        // Stitch t-profile; the archived Profile opens from this card.
        BpCard(
          sand: true,
          onTap: () => tpOpen(context, const TeacherWorkspace()),
          child: Row(
            children: <Widget>[
              SvInitialsDisc(d.name.isEmpty ? '?' : d.name[0]),
              const SizedBox(width: SvSpace.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      d.name,
                      style: SvType.bodyBold.copyWith(color: c.textPrimary),
                    ),
                    Text(
                      d.role,
                      style: SvType.caption.copyWith(color: c.textSecondaryAa),
                    ),
                    if (!real) ...<Widget>[
                      const SizedBox(height: SvSpace.s4),
                      const SvChip(
                        label: 'Pending Decision 5',
                        tone: SvChipTone.warning,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        const SvSectionHeader(title: 'Workspace & Support'),
        SvNavRow(
          iconData: LucideIcons.bell,
          title: 'Faculty Announcements',
          subtitle: 'Academy updates & notifications',
          onTap: () => tpOpen(
            context,
            d.synthetic
                ? const TeacherNotificationsStitch()
                : const NotificationsScreen(),
          ),
        ),
        SvNavRow(
          iconData: LucideIcons.lifeBuoy,
          title: 'Faculty Help & Support',
          subtitle: 'Schedule allocation & desk contact',
          onTap: () => tpOpen(context, const TeacherHelpStitch()),
        ),
        SvNavRow(
          iconData: LucideIcons.shield,
          title: 'Privacy & Terms',
          subtitle: 'Academy faculty policy & terms',
          onTap: () => tpOpen(context, const PrivacyTermsScreen()),
        ),
        const SvSectionHeader(title: 'Teaching tools'),
        SvNavRow(
          iconData: LucideIcons.calendarX,
          title: 'Request leave',
          subtitle: 'The branch admin plans cover',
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
        SvNavRow(
          iconData: LucideIcons.music,
          title: 'Recital performers',
          subtitle: 'Choose performers for a recital',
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
        SvNavRow(
          iconData: LucideIcons.messageCircleQuestion,
          title: 'Student questions',
          subtitle: 'Parents can read every conversation',
          onTap: () => _pending(context, 'Student questions', _records),
        ),
        SvNavRow(
          iconData: LucideIcons.chartLine,
          title: 'Insights',
          subtitle: 'Academy Intelligence Center',
          onTap: () => _pending(
            context,
            'Insights',
            'It needs attendance, practice and observation records.',
          ),
        ),
        SvNavRow(
          iconData: LucideIcons.compass,
          title: 'Discover',
          subtitle: 'Academy news and events',
          onTap: () => DiscoverRoutes.community(context),
        ),
        const SizedBox(height: SvSpace.s8),
        SvPill(
          label: 'Sign out',
          style: SvPillStyle.outlined,
          destructive: true,
          onPressed: () => tpSignOut(context),
        ),
      ],
    );
  }
}
