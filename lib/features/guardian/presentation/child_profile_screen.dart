import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/home_widgets.dart';
import '../../../core/widgets/nav_row.dart';
import '../../../core/widgets/pending_feature_card.dart';
import '../../../core/widgets/section_header.dart';
import '../../admin/data/academy_records.dart';
import '../../../core/widgets/detail_page.dart';
import '../../branches/data/branch_catalog.dart';
import '../../branches/domain/branch.dart';
import '../../courses/data/course_catalog.dart';
import '../../courses/domain/course.dart';
import '../../discover/discover_routes.dart';
import 'guardian_widgets.dart';

export '../../../core/widgets/home_widgets.dart' show musicalGrowthDimensions;

/// One linked child, as their guardian sees them. No Figma frame: designed
/// from the Parent Experience blueprint vocabulary and the shared system.
class ChildProfileScreen extends StatelessWidget {
  const ChildProfileScreen({
    super.key,
    required this.student,
    required this.links,
  });

  final StudentRecord student;

  /// The guardian's own links; this child's one gives relationship and
  /// consent status.
  final Stream<List<GuardianLink>> links;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Branch? branch = BranchCatalog.byId(student.branchId);
    final List<Course> courses = <Course>[
      for (final String id in student.courseIds) ?CourseCatalog.byId(id),
    ];
    return DetailPage(
      title: student.fullName,
      subtitle: branch?.title,
      children: <Widget>[
        if (student.synthetic) ...<Widget>[
          const SizedBox(height: AppSpace.l),
          const TestRecordNotice(),
        ],
        const SizedBox(height: AppSpace.xxl),
        const SectionHeader(title: 'Classes'),
        const SizedBox(height: AppSpace.m),
        if (branch != null)
          NavRow(
            icon: Icons.location_on_outlined,
            title: branch.title,
            subtitle: 'Branch',
            onTap: () => DiscoverRoutes.branch(context, branch),
          ),
        for (final Course c in courses)
          NavRow(
            icon: Icons.music_note_outlined,
            title: c.name,
            subtitle: 'Course',
            onTap: () => DiscoverRoutes.course(context, c),
          ),
        const SizedBox(height: AppSpace.s),
        const PendingFeatureCard(
          icon: Icons.calendar_month_outlined,
          title: 'Schedule and attendance',
          message: 'Class times and attendance will appear here.',
          waitingFor: 'Opens when the academy sets up class schedules.',
        ),
        const SizedBox(height: AppSpace.xxl),
        const SectionHeader(title: 'Musical Growth'),
        const SizedBox(height: AppSpace.m),
        MusicalGrowthCard(
          intro:
              "${student.firstName}'s teacher will share observations on each "
              'part of their musical growth.',
        ),
        const SizedBox(height: AppSpace.xxl),
        const SectionHeader(title: 'Practice'),
        const SizedBox(height: AppSpace.m),
        PendingFeatureCard(
          icon: Icons.library_music_outlined,
          title: 'Practice from the teacher',
          message:
              "What ${student.firstName} should practise between classes, and "
              "the teacher's notes on it.",
          waitingFor: 'Opens when teachers are assigned to classes.',
        ),
        const SizedBox(height: AppSpace.xxl),
        const SectionHeader(title: 'Your consent'),
        const SizedBox(height: AppSpace.m),
        StreamBuilder<List<GuardianLink>>(
          stream: links,
          builder: (BuildContext context, AsyncSnapshot<List<GuardianLink>> s) {
            if (s.hasError) {
              return Text(
                "Couldn't load consent status. Check your connection.",
                style: text.bodySmall?.copyWith(color: scheme.error),
              );
            }
            final List<GuardianLink>? all = s.data;
            if (all == null) return const LinearProgressIndicator();
            final GuardianLink? link = all
                .where((GuardianLink l) => l.studentId == student.id)
                .firstOrNull;
            return _ConsentCard(link: link);
          },
        ),
      ],
    );
  }
}

class _ConsentCard extends StatelessWidget {
  const _ConsentCard({required this.link});

  final GuardianLink? link;

  static String _relationship(String r) =>
      r.isEmpty ? 'Guardian' : '${r[0].toUpperCase()}${r.substring(1)}';

  @override
  Widget build(BuildContext context) {
    final GuardianLink? l = link;
    if (l == null) {
      return const PendingFeatureCard(
        icon: Icons.link_off_outlined,
        title: 'Link details unavailable',
        message: 'Ask the academy to check how you are linked to this child.',
      );
    }
    final String? version = l.consentVersion;
    return PendingFeatureCard(
      icon: version == null
          ? Icons.pending_outlined
          : Icons.check_circle_outline,
      title: version == null ? 'Not requested yet' : 'Consent given',
      message: version == null
          ? 'Linked as ${_relationship(l.relationship)}. The academy will ask '
                'for your consent here once its consent form is approved.'
          : 'Linked as ${_relationship(l.relationship)}. Form version '
                '$version.',
    );
  }
}
