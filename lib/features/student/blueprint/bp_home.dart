import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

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
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: Bp.bars,
      child: Material(
        color: Bp.canvas,
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              // HeaderCard: sand, radius 20, avatar 64 with gold ring.
              Container(
                padding: const EdgeInsets.all(16),
                decoration: Bp.sandCard(20),
                child: Row(
                  children: <Widget>[
                    BpAvatar(size: 64, asset: d.avatarHome, name: d.name),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(d.name, style: Bp.serif(22)),
                          if (id != null) ...<Widget>[
                            const SizedBox(height: 4),
                            Text(
                              'ID: $id',
                              style: Bp.sans(12, color: Bp.muted),
                            ),
                          ],
                          if (status != null) ...<Widget>[
                            const SizedBox(height: 4),
                            BpBadge(status),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (d.welcome case final String w) ...<Widget>[
                const SizedBox(height: 20),
                // Same notice pattern as Membership `RenewalNotice` (D70).
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Bp.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Bp.gold),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Icon(LucideIcons.info, size: 16, color: Bp.goldInk),
                      const SizedBox(width: 12),
                      Expanded(child: Text(w, style: Bp.sans(12))),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 20),
              _QuickStats(stats: d.stats),
              const SizedBox(height: 20),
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
                                padding: EdgeInsets.only(top: i == 0 ? 0 : 8),
                                child: BpKeyValue(
                                  d.enrollment[i].$1,
                                  d.enrollment[i].$2,
                                ),
                              ),
                          ],
                        ),
                      ],
              ),
              const SizedBox(height: 12),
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
              const SizedBox(height: 8),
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
              const SizedBox(height: 20),
              const BpSectionTitle('Quick Services'),
              const SizedBox(height: 8),
              _QuickServices(services: d.services),
              const SizedBox(height: 20),
              for (final (IconData, String, String, void Function(BuildContext))
                  m
                  in _menu) ...<Widget>[
                BpMenuItem(
                  icon: m.$1,
                  label: m.$2,
                  description: m.$3,
                  onTap: () => m.$4(context),
                ),
                const SizedBox(height: 8),
              ],
              // FooterContent: 12/24 padding, 12 gap.
              const SizedBox(height: 4),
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
                    onPressed: () =>
                        bpOpen(context, const SharedStatesGallery()),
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
              const SizedBox(height: 24),
            ],
          ),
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
      LucideIcons.idCard,
      'Membership',
      'Enrollment plan & benefits',
      bpFeesPending,
    ),
    (
      LucideIcons.sparkles,
      'Achievements',
      'Practice stats & milestone history',
      (BuildContext c) => _module(c, BpModule.achievements),
    ),
    (
      LucideIcons.download,
      'Downloads',
      'Invoices, syllabus, study guide PDFs',
      (BuildContext c) => _module(c, BpModule.downloads),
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
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: Bp.whiteCard(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(shown[i].value, style: Bp.serif(22)),
                    ),
                    const SizedBox(height: 4),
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

  static final List<(IconData, void Function(BuildContext))> _targets =
      <(IconData, void Function(BuildContext))>[
        (
          LucideIcons.calendar,
          (BuildContext c) => bpOpen(c, const AttendanceOverview()),
        ),
        (LucideIcons.creditCard, bpFeesPending),
        (
          LucideIcons.award,
          (BuildContext c) => openModule(c, BpModule.certificates),
        ),
        (
          LucideIcons.headset,
          (BuildContext c) => openModule(c, BpModule.support),
        ),
      ];

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints c) {
      final double w = (c.maxWidth - 8) / 2;
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: <Widget>[
          for (int i = 0; i < services.length && i < 4; i++)
            SizedBox(
              width: w,
              child: BpCard(
                sand: true,
                radius: 12,
                padding: 12,
                onTap: () => _targets[i].$2(context),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 68),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Icon(_targets[i].$1, size: 18, color: Bp.maroon),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              services[i].$1,
                              style: Bp.sans(
                                12,
                                weight: Bp.bold,
                                color: Bp.maroon,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              services[i].$2,
                              style: Bp.sans(10, color: Bp.muted),
                            ),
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
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        const BpSkeleton(height: 105, radius: 20),
        const SizedBox(height: 20),
        Row(
          children: <Widget>[
            for (int i = 0; i < 4; i++) ...<Widget>[
              if (i > 0) const SizedBox(width: 8),
              const Expanded(child: BpSkeleton(height: 89, radius: 12)),
            ],
          ],
        ),
        const SizedBox(height: 20),
        const BpSkeleton(height: 154, radius: 16),
        const SizedBox(height: 20),
        const BpSkeleton(height: 22, width: 140),
        const SizedBox(height: 8),
        const BpSkeleton(height: 192, radius: 12),
      ],
    ),
  );
}
