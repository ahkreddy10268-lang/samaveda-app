import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';

import '../../discover/discover_routes.dart';
import '../../family/child_schedule.dart';
import '../../family/family_repository.dart';
import 'bp_attendance.dart';
import 'bp_kit.dart';
import 'bp_modules.dart';
import 'bp_shell.dart';
import 'bp_states.dart';
import 'bp_tabs.dart';
import 'student_data.dart';

/// Figma `Dashboard / Home` (`12475:15282`): HeaderCard, QuickStats,
/// EnrollmentCard, Quick Services, MenuList, FooterContent.
class DashboardHome extends StatelessWidget {
  const DashboardHome({super.key});

  static const String version = 'SaMaVeDa Music Academy v1.0.0';

  @override
  Widget build(BuildContext context) {
    final StudentScope scope = StudentScope.of(context);
    final StudentData d = scope.data;
    final String? id = d.studentId;
    final String? status = d.status;
    final String? first = d.name == 'Student' ? null : d.name.split(' ').first;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: Bp.bars,
      child: Material(
        color: Bp.canvas,
        child: SvHomePage(
          bar: SvHomeBar(
            roleLabel: 'Student',
            initial: d.name,
            onAvatar: () => scope.selectTab(StudentShell.me),
          ),
          children: <Widget>[
            // HeaderCard: sand, radius 20, avatar 64 with gold ring.
            Container(
              padding: const EdgeInsets.all(SvSpace.s16),
              decoration: Bp.sandCard(20),
              child: Row(
                children: <Widget>[
                  BpAvatar(size: 64, asset: d.avatarHome, name: d.name),
                  const SizedBox(width: SvSpace.s16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(d.name, style: Bp.serif(22)),
                        if (id != null) ...<Widget>[
                          const SizedBox(height: SvSpace.s4),
                          Text('ID: $id', style: Bp.sans(12, color: Bp.muted)),
                        ],
                        if (status != null) ...<Widget>[
                          const SizedBox(height: SvSpace.s4),
                          BpBadge(status),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (d.welcome case final String w) ...<Widget>[
              const SizedBox(height: SvSpace.s20),
              // Same notice pattern as Membership `RenewalNotice` (D70).
              Container(
                padding: const EdgeInsets.all(SvSpace.s12),
                decoration: BoxDecoration(
                  color: Bp.white,
                  borderRadius: BorderRadius.circular(SvRadius.lg),
                  border: Border.all(color: Bp.gold),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Icon(LucideIcons.info, size: 16, color: Bp.goldInk),
                    const SizedBox(width: SvSpace.s12),
                    Expanded(child: Text(w, style: Bp.sans(12))),
                  ],
                ),
              ),
            ],
            const SizedBox(height: SvSpace.s20),
            SvHeroCard(
              eyebrow: 'Nāda Upāsanā',
              title: first == null ? 'Namaskaram' : 'Namaskaram, $first',
              body: 'Your riyāz, classes and musical growth in one place.',
              actionLabel: 'Start Riyāz',
              onAction: () => scope.selectTab(StudentShell.practice),
            ),
            const SizedBox(height: SvSpace.s24),
            const SvSectionHeader(title: 'Daily Riyāz Sādhana'),
            const SizedBox(height: SvSpace.s8),
            _QuickStats(stats: d.stats),
            const SizedBox(height: SvSpace.s24),
            const SvSectionHeader(title: 'Class Schedule'),
            const SizedBox(height: SvSpace.s8),
            BpTitledCard(
              title: 'Current Enrollment',
              trailing: d.enrollment.isEmpty
                  ? null
                  : Text(
                      'ACTIVE',
                      style: Bp.sans(12, weight: Bp.semi, color: Bp.goldInk),
                    ),
              gap: 12,
              children: d.enrollment.isEmpty
                  ? <Widget>[
                      Text(
                        'Your course, batch, teacher and branch appear '
                        'here once the academy links your admission.',
                        style: Bp.sans(12, color: Bp.muted),
                      ),
                    ]
                  : <Widget>[
                      Column(
                        children: <Widget>[
                          for (int i = 0; i < d.enrollment.length; i++)
                            Padding(
                              padding: EdgeInsets.only(
                                top: i == SvSpace.s0 ? SvSpace.s0 : SvSpace.s8,
                              ),
                              child: BpKeyValue(
                                d.enrollment[i].$1,
                                d.enrollment[i].$2,
                              ),
                            ),
                        ],
                      ),
                    ],
            ),
            const SizedBox(height: SvSpace.s12),
            BpMenuItem(
              icon: LucideIcons.calendarDays,
              label: 'This week',
              description: 'Your classes and attendance',
              onTap: () {
                final StudentScope scope = StudentScope.of(context);
                final FamilyRepository? family = FamilyScope.of(context);
                final String? id = scope.studentId;
                bpOpen(
                  context,
                  family != null && id != null && !scope.data.synthetic
                      ? ChildSchedule(
                          studentId: id,
                          firstName: '',
                          repository: family,
                          forStudent: true,
                        )
                      : const AttendanceWeekView(),
                );
              },
            ),
            const SizedBox(height: SvSpace.s8),
            BpMenuItem(
              icon: LucideIcons.messageCircleQuestion,
              label: 'Ask your teacher',
              description: 'Your parent can read these questions',
              onTap: () => bpPending(
                context,
                'Ask your teacher',
                'Questions to your teacher open when teachers are '
                    'assigned to classes.',
              ),
            ),
            const SizedBox(height: SvSpace.s24),
            const SvSectionHeader(title: 'Musical Growth'),
            const SizedBox(height: SvSpace.s8),
            SvUpdateRow(
              icon: LucideIcons.sprout,
              title: 'Six areas of growth',
              subtitle: "Your teacher's observations, no scores",
              onTap: () => scope.selectTab(StudentShell.growth),
            ),
            const SvSectionHeader(title: 'Discover & Bulletins'),
            const SizedBox(height: SvSpace.s8),
            SvUpdateRow(
              icon: LucideIcons.megaphone,
              title: 'Academy notices',
              subtitle: 'Recitals, workshops and news',
              gold: true,
              onTap: () => DiscoverRoutes.community(context),
            ),
            const SizedBox(height: SvSpace.s12),
            const BpSectionTitle('Quick Services'),
            const SizedBox(height: SvSpace.s8),
            _QuickServices(services: d.services),
            const SizedBox(height: SvSpace.s20),
            for (final (IconData, String, String, void Function(BuildContext)) m
                in _menu) ...<Widget>[
              BpMenuItem(
                icon: m.$1,
                label: m.$2,
                description: m.$3,
                onTap: () => m.$4(context),
              ),
              const SizedBox(height: SvSpace.s8),
            ],
            // FooterContent: 12/24 padding, 12 gap.
            const SizedBox(height: SvSpace.s4),
            Center(
              child: TextButton(
                onPressed: () => bpSignOut(context),
                style: TextButton.styleFrom(minimumSize: const Size(96, 48)),
                child: Text('Sign out', style: Bp.sans(14, weight: Bp.semi)),
              ),
            ),
            if (d.synthetic)
              Center(
                child: TextButton(
                  onPressed: () => bpOpen(context, const SharedStatesGallery()),
                  child: Text(
                    'Preview: shared states',
                    style: Bp.sans(12, weight: Bp.semi, color: Bp.goldInk),
                  ),
                ),
              ),
            Text(
              version,
              textAlign: TextAlign.center,
              style: Bp.sans(10, color: Bp.muted),
            ),
            const SizedBox(height: SvSpace.s24),
          ],
        ),
      ),
    );
  }

  static void _module(BuildContext c, BpModule m) => openModule(c, m);

  static final List<(IconData, String, String, void Function(BuildContext))>
  _menu = <(IconData, String, String, void Function(BuildContext))>[
    (
      LucideIcons.user,
      'Personal Information',
      'Contact, address, parent details',
      (BuildContext c) => _module(c, BpModule.profile),
    ),
    (
      LucideIcons.sparkles,
      'Achievements',
      'Practice stats & milestone history',
      (BuildContext c) => _module(c, BpModule.achievements),
    ),
    (
      LucideIcons.settings,
      'Settings',
      'Notification & security controls',
      (BuildContext c) => _module(c, BpModule.settings),
    ),
    (
      LucideIcons.circleHelp,
      'Help & Feedback',
      'Contact center & FAQs',
      (BuildContext c) => _module(c, BpModule.helpFeedback),
    ),
  ];
}

/// `QuickStats`: four white tiles, 8 gap, Cormorant 22 value.
class _QuickStats extends StatelessWidget {
  const _QuickStats({required this.stats});

  final List<Stat> stats;

  static const List<String> _labels = <String>[
    'Attendance',
    'Streak',
    'Lessons',
    'Certificates',
  ];

  @override
  Widget build(BuildContext context) {
    final List<Stat> shown = stats.isNotEmpty
        ? stats
        : <Stat>[for (final String l in _labels) Stat('—', l, 'No data yet')];
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (int i = 0; i < shown.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(width: SvSpace.s8),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(SvSpace.s12),
                decoration: Bp.whiteCard(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(shown[i].value, style: Bp.serif(22)),
                    ),
                    const SizedBox(height: SvSpace.s4),
                    // Narrow phones: shrink, never break the word.
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        shown[i].label,
                        maxLines: 1,
                        style: Bp.sans(12, weight: Bp.semi),
                      ),
                    ),
                    Text(shown[i].sub, style: Bp.sans(10, color: Bp.muted)),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// `QuickServices`: 2×2 sand action cards (Attendance, Fee Status,
/// Certificates, Support).
class _QuickServices extends StatelessWidget {
  const _QuickServices({required this.services});

  final List<(String, String)> services;

  /// Tiles by label. Fee Status, Certificates and Support are hidden from
  /// navigation until approved (D97): a label without a target is not shown.
  static final Map<String, (IconData, void Function(BuildContext))> _targets =
      <String, (IconData, void Function(BuildContext))>{
        'Attendance': (
          LucideIcons.calendar,
          (BuildContext c) => bpOpen(c, const AttendanceOverview()),
        ),
      };

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints c) {
      final double w = (c.maxWidth - 8) / 2;
      final List<(String, String)> shown = <(String, String)>[
        for (final (String, String) s in services)
          if (_targets.containsKey(s.$1)) s,
      ];
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: <Widget>[
          for (final (String, String) s in shown.take(4))
            SizedBox(
              width: w,
              child: BpCard(
                sand: true,
                radius: 12,
                padding: 12,
                onTap: () => _targets[s.$1]!.$2(context),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 68),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Icon(_targets[s.$1]!.$1, size: 18, color: Bp.maroon),
                      const SizedBox(height: SvSpace.s8),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: SvSpace.s4,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              s.$1,
                              style: Bp.sans(
                                12,
                                weight: Bp.bold,
                                color: Bp.maroon,
                              ),
                            ),
                            const SizedBox(height: SvSpace.s4),
                            Text(s.$2, style: Bp.sans(10, color: Bp.muted)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}

/// Figma `Dashboard / Loading State` (`12558:77066`): the same layout as
/// skeleton blocks.
class DashboardLoading extends StatelessWidget {
  const DashboardLoading({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Loading your dashboard',
    child: ListView(
      padding: const EdgeInsets.all(SvSpace.s16),
      children: <Widget>[
        const BpSkeleton(height: 105, radius: 20),
        const SizedBox(height: SvSpace.s20),
        Row(
          children: <Widget>[
            for (int i = 0; i < 4; i++) ...<Widget>[
              if (i > 0) const SizedBox(width: SvSpace.s8),
              const Expanded(child: BpSkeleton(height: 89, radius: 12)),
            ],
          ],
        ),
        const SizedBox(height: SvSpace.s20),
        const BpSkeleton(height: 154, radius: 16),
        const SizedBox(height: SvSpace.s20),
        const BpSkeleton(height: 22, width: 140),
        const SizedBox(height: SvSpace.s8),
        const BpSkeleton(height: 192, radius: 12),
      ],
    ),
  );
}
