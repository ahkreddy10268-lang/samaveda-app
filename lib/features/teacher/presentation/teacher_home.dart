import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_bottom_nav.dart';
import '../../../core/widgets/brand_page.dart';
import '../../../core/widgets/home_widgets.dart';
import '../../../core/widgets/nav_row.dart';
import '../../../core/widgets/pending_feature_card.dart';
import '../../../core/widgets/role_shell.dart';
import '../../../core/widgets/section_header.dart';
import '../../branches/data/branch_catalog.dart';
import '../../discover/discover_routes.dart';
import '../../identity/domain/session.dart';
import '../../identity/presentation/account_tab.dart';

/// Signed-in teacher (Figma "Teacher Home — Today"). Tabs per design
/// decision D23: Today, Calendar, Students, Families, More.
///
/// Teacher-to-student assignments, classes, batches and schedules are not
/// built yet, so the workspace shows its intended shape with [bracketed]
/// layout previews and pending cards (D3, D14). No students, class times or
/// attendance are invented, and nothing here reads student records.
class TeacherHome extends StatelessWidget {
  const TeacherHome({
    super.key,
    required this.session,
    required this.onSignOut,
  });

  final ActiveSession session;
  final VoidCallback onSignOut;

  static const int calendarTab = 1;
  static const int studentsTab = 2;
  static const int familiesTab = 3;

  @override
  Widget build(BuildContext context) => RoleShell(
    destinations: const <AppNavDestination>[
      AppNavDestination(label: 'Today', icon: Icons.today_outlined),
      AppNavDestination(label: 'Calendar', icon: Icons.calendar_month_outlined),
      AppNavDestination(label: 'Students', icon: Icons.groups_outlined),
      AppNavDestination(label: 'Families', icon: Icons.forum_outlined),
      AppNavDestination(label: 'More', icon: Icons.more_horiz),
    ],
    tabs: (BuildContext context, ValueChanged<int> select) => <Widget>[
      _TodayTab(session: session, select: select),
      const _CalendarTab(),
      const _StudentsTab(),
      const _FamiliesTab(),
      AccountTab(
        title: 'More',
        session: session,
        roleLabel: 'Teacher',
        signOutMessage:
            'You will return to the public app. Sign in again with your work '
            'email to open your teaching workspace.',
        onSignOut: onSignOut,
        extra: <Widget>[
          const SizedBox(height: AppSpace.xxl),
          const SectionHeader(title: 'Discover'),
          const SizedBox(height: AppSpace.m),
          NavRow(
            icon: Icons.campaign_outlined,
            title: 'Academy notices',
            subtitle: 'Announcements and recitals',
            onTap: () => DiscoverRoutes.community(context),
          ),
          NavRow(
            icon: Icons.music_note_outlined,
            title: 'Courses',
            subtitle: 'Vocal, Violin and Keyboard',
            onTap: () => DiscoverRoutes.courses(context),
          ),
        ],
      ),
    ],
  );
}

class _TodayTab extends StatelessWidget {
  const _TodayTab({required this.session, required this.select});

  final ActiveSession session;
  final ValueChanged<int> select;

  @override
  Widget build(BuildContext context) {
    final List<String> branches = <String>[
      for (final String id in session.branches)
        BranchCatalog.byId(id)?.name ?? id,
    ];
    return HomeScroll(
      children: <Widget>[
        HomeGreeting(
          title: 'Pranam',
          subtitle: branches.isEmpty
              ? 'Teacher'
              : 'Teacher · ${branches.join(', ')}',
        ),
        const SizedBox(height: AppSpace.xxl),
        HomeHeroCard(
          eyebrow: 'GURU PORTAL',
          title: 'Teaching assignments not configured yet',
          message:
              'Your classes, students, attendance and practice reviews '
              'gather here once the academy assigns you to classes.',
          footer: Wrap(
            spacing: AppSpace.s,
            runSpacing: AppSpace.s,
            children: const <Widget>[
              HomeTag('Schedule', onDark: true),
              HomeTag('Students', onDark: true),
              HomeTag('Attendance', onDark: true),
              HomeTag('Practice reviews', onDark: true),
            ],
          ),
        ),
        const HomeSection(
          title: "Today's schedule",
          children: <Widget>[
            _SchedulePreview(),
            LayoutPreviewNote(
              'Layout preview: no classes are assigned yet, so nothing here '
              'is real.',
            ),
          ],
        ),
        const HomeSection(
          title: "Today's work",
          children: <Widget>[
            PendingFeatureCard(
              icon: Icons.fact_check_outlined,
              title: 'Attendance to mark',
              message: 'Mark who came to each of your classes.',
              waitingFor: 'Opens with class schedules.',
            ),
            SizedBox(height: AppSpace.m),
            PendingFeatureCard(
              icon: Icons.mic_none_outlined,
              title: 'Practice to review',
              message: 'Recordings and notes your students send.',
              waitingFor: 'Opens when students are assigned to you.',
            ),
          ],
        ),
        HomeSection(
          title: 'Student Musical Growth',
          children: <Widget>[
            Wrap(
              spacing: AppSpace.s,
              runSpacing: AppSpace.s,
              children: <Widget>[
                for (final String d in musicalGrowthDimensions) HomeTag(d),
              ],
            ),
            const SizedBox(height: AppSpace.s),
            Text(
              'You will record written observations in these six areas for '
              'each student assigned to you.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        HomeSection(
          title: 'Quick links',
          children: <Widget>[
            NavRow(
              icon: Icons.forum_outlined,
              title: 'Family Engagement Hub',
              subtitle: 'Messages with families open soon',
              onTap: () => select(TeacherHome.familiesTab),
            ),
            NavRow(
              icon: Icons.calendar_month_outlined,
              title: 'Calendar & Schedule',
              subtitle: 'Your classes and the Live Teaching Workspace',
              onTap: () => select(TeacherHome.calendarTab),
            ),
            NavRow(
              icon: Icons.campaign_outlined,
              title: 'Academy notices',
              subtitle: 'Latest from Discover',
              onTap: () => DiscoverRoutes.community(context),
            ),
          ],
        ),
      ],
    );
  }
}

/// The shape of a teacher's day with [bracketed] slots (D14). Announced as
/// a layout preview so screen readers never read brackets as data.
class _SchedulePreview extends StatelessWidget {
  const _SchedulePreview();

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return Semantics(
      label: 'Layout preview of the daily schedule. No classes assigned yet.',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.l,
          vertical: AppSpace.s,
        ),
        decoration: BoxDecoration(
          color: scheme.surfaceContainer,
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        child: Column(
          children: <Widget>[
            for (int i = 0; i < 2; i++)
              Container(
                padding: const EdgeInsets.symmetric(vertical: AppSpace.m),
                decoration: BoxDecoration(
                  border: i == 0
                      ? null
                      : Border(
                          top: BorderSide(color: scheme.surface, width: 1.5),
                        ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    SizedBox(
                      width: 64,
                      child: Text(
                        '[Time]',
                        style: text.labelLarge?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            '[Course] · [Batch]',
                            style: text.titleMedium?.copyWith(fontSize: 18),
                          ),
                          Text(
                            '[Branch] · [Students]',
                            style: text.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CalendarTab extends StatelessWidget {
  const _CalendarTab();

  @override
  Widget build(BuildContext context) => const BrandPage(
    title: 'Calendar & Schedule',
    subtitle: 'Your classes, week by week',
    children: <Widget>[
      SizedBox(height: AppSpace.xxl),
      PendingFeatureCard(
        icon: Icons.calendar_month_outlined,
        title: 'Your class calendar',
        message: 'Every class you teach, by day and branch.',
        waitingFor: 'Opens when the academy sets up class schedules.',
      ),
      SizedBox(height: AppSpace.m),
      PendingFeatureCard(
        icon: Icons.assignment_outlined,
        title: 'Live Teaching Workspace',
        message:
            'A run sheet for each class: segments, notes, attendance and the '
            'practice you set.',
        waitingFor: 'Opens with class schedules.',
      ),
      SizedBox(height: AppSpace.m),
      PendingFeatureCard(
        icon: Icons.fact_check_outlined,
        title: 'Smart Attendance',
        message: 'Mark attendance for a class in a few taps.',
        waitingFor: 'Opens with class schedules.',
      ),
    ],
  );
}

class _StudentsTab extends StatelessWidget {
  const _StudentsTab();

  @override
  Widget build(BuildContext context) => const BrandPage(
    title: 'Students',
    subtitle: 'The students you teach',
    children: <Widget>[
      SizedBox(height: AppSpace.xxl),
      PendingFeatureCard(
        icon: Icons.groups_outlined,
        title: 'Your students',
        message: "Each student's profile, practice and Musical Growth, in one place.",
        waitingFor: 'Opens when the academy assigns students to you.',
      ),
      SizedBox(height: AppSpace.m),
      PendingFeatureCard(
        icon: Icons.mic_none_outlined,
        title: 'Practice Management & Review',
        message: 'Set practice and review what students send back.',
        waitingFor: 'Opens when the academy assigns students to you.',
      ),
      SizedBox(height: AppSpace.m),
      PendingFeatureCard(
        icon: Icons.auto_graph_outlined,
        title: 'Musical Growth & Assessment',
        message:
            'Written observations in Shruti, Laya, Technique, Expression, '
            'Confidence and Overall Growth.',
        waitingFor: 'Opens when the academy assigns students to you.',
      ),
    ],
  );
}

class _FamiliesTab extends StatelessWidget {
  const _FamiliesTab();

  @override
  Widget build(BuildContext context) => const BrandPage(
    title: 'Family Engagement Hub',
    subtitle: 'Messages between you and your students’ families',
    children: <Widget>[
      SizedBox(height: AppSpace.xxl),
      PendingFeatureCard(
        icon: Icons.forum_outlined,
        title: 'Messages with families',
        message:
            'Share class updates and answer questions from parents and '
            'guardians.',
        waitingFor: 'Opens when the academy assigns students to you.',
      ),
    ],
  );
}
