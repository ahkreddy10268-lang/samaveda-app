import '../../engagement/raga_of_week.dart';

import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';

import '../../family/child_schedule.dart';
import '../../family/family_repository.dart';
import 'bp_attendance.dart';
import 'bp_kit.dart';
import 'student_stitch_more.dart';
import 'bp_modules.dart';
import 'bp_shell.dart';
import 'bp_states.dart';
import 'student_data.dart';

/// Student Home — Google Stitch `student-home`: greeting, Today's Class,
/// Quick Actions, My Learning, Musical Growth, floating nav.
class DashboardHome extends StatelessWidget {
  const DashboardHome({super.key});

  static const String version = 'SaMaVeDa Music Academy v1.0.0';

  @override
  Widget build(BuildContext context) {
    final StudentScope scope = StudentScope.of(context);
    final StudentData d = scope.data;
    final SvColors c = SvColors.of(context);
    final String first = d.name == 'Student'
        ? 'Student'
        : d.name.split(' ').first;
    final String? course = d.enrollment.isEmpty ? null : d.enrollment.first.$2;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: Bp.bars,
      child: Material(
        color: Bp.canvas,
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              SvSpace.s20,
              SvSpace.s12,
              SvSpace.s20,
              SvSpace.s48,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SvEntrance(
                  index: 0,
                  child: _Header(
                    first: first,
                    name: d.name,
                    onAvatar: () => scope.selectTab(StudentShell.me),
                    onBell: () =>
                        bpOpen(context, const StudentNotificationsScreen()),
                  ),
                ),
                // Stitch st-courseswitch: the sample student has two courses.
                if (d.history)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: SvTextAction(
                      label: 'Violin ▾ · 2 courses',
                      semanticLabel: 'Switch course, 2 courses',
                      onPressed: () => showCourseSwitcher(context),
                    ),
                  ),
                if (d.welcome case final String w) ...<Widget>[
                  const SizedBox(height: SvSpace.s16),
                  Container(
                    padding: const EdgeInsets.all(SvSpace.s12),
                    decoration: BoxDecoration(
                      color: c.white,
                      borderRadius: BorderRadius.circular(SvRadius.lg),
                      border: Border.all(color: c.gold300),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Icon(LucideIcons.info, size: 16, color: c.accent),
                        const SizedBox(width: SvSpace.s12),
                        Expanded(child: Text(w, style: Bp.sans(12))),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: SvSpace.s16),
                SvEntrance(
                  index: 1,
                  child: _TodayCard(
                    course: course,
                    onSchedule: () => _openWeek(context),
                    onTanpura: () => scope.selectTab(StudentShell.practice),
                  ),
                ),
                const SizedBox(height: SvSpace.s24),
                const RagaOfWeekCard(),
                const SizedBox(height: SvSpace.s24),
                const SvSectionHeader(title: 'Quick Actions'),
                const SizedBox(height: SvSpace.s8),
                Row(
                  children: <Widget>[
                    for (final (IconData, String, VoidCallback) q
                        in <(IconData, String, VoidCallback)>[
                          (
                            LucideIcons.music,
                            'Practice',
                            () => scope.selectTab(StudentShell.practice),
                          ),
                          (
                            LucideIcons.calendarCheck,
                            'Attendance',
                            () => _openWeek(context),
                          ),
                          (
                            LucideIcons.bookOpen,
                            'Resources',
                            () => scope.selectTab(StudentShell.learning),
                          ),
                          (
                            LucideIcons.headset,
                            'Support',
                            () => openModule(context, BpModule.helpFeedback),
                          ),
                        ]) ...<Widget>[
                      if (q.$2 != 'Practice') const SizedBox(width: SvSpace.s8),
                      Expanded(
                        child: _QuickAction(
                          icon: q.$1,
                          label: q.$2,
                          onTap: q.$3,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: SvSpace.s24),
                SvSectionHeader(
                  title: 'My Learning',
                  actionLabel: 'Overview',
                  onAction: () => scope.selectTab(StudentShell.learning),
                ),
                const SizedBox(height: SvSpace.s8),
                SvUpdateRow(
                  icon: LucideIcons.audioLines,
                  title: 'Practice',
                  subtitle: 'No practice sessions logged yet.',
                  onTap: () => scope.selectTab(StudentShell.practice),
                ),
                SvUpdateRow(
                  icon: LucideIcons.clipboardList,
                  title: 'Assignments',
                  subtitle: 'No assignments shared by your guru yet.',
                  onTap: () => scope.selectTab(StudentShell.learning),
                ),
                SvUpdateRow(
                  icon: LucideIcons.chartSpline,
                  title: 'Progress',
                  subtitle: 'Learning records appear once classes begin.',
                  onTap: () => scope.selectTab(StudentShell.growth),
                ),
                const SizedBox(height: SvSpace.s12),
                Row(
                  children: <Widget>[
                    const Expanded(
                      child: SvSectionHeader(title: 'Musical Growth'),
                    ),
                    Flexible(child: _Chip('Awaiting Updates', filled: true)),
                  ],
                ),
                const SizedBox(height: SvSpace.s8),
                for (final (int, IconData, String, String) g
                    in <(int, IconData, String, String)>[
                      (
                        1,
                        LucideIcons.slidersHorizontal,
                        'Shruti',
                        'Pitch & intonation',
                      ),
                      (2, LucideIcons.timer, 'Laya', 'Rhythm & tala'),
                      (3, LucideIcons.piano, 'Technique', 'Posture & craft'),
                      (
                        4,
                        LucideIcons.sparkles,
                        'Expression',
                        'Bhava & phrasing',
                      ),
                    ])
                  _GrowthRow(
                    number: g.$1,
                    icon: g.$2,
                    title: g.$3,
                    subtitle: g.$4,
                    onTap: () => scope.selectTab(StudentShell.growth),
                  ),
                const SizedBox(height: SvSpace.s16),
                Center(
                  child: TextButton(
                    onPressed: () => bpSignOut(context),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(96, 48),
                    ),
                    child: Text(
                      'Sign out',
                      style: Bp.sans(14, weight: Bp.semi),
                    ),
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
                const SizedBox(height: SvSpace.s24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static void _openWeek(BuildContext context) {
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
  }
}

/// Avatar, "YOUR MUSIC JOURNEY", "Namaste, {first}", bell.
class _Header extends StatelessWidget {
  const _Header({
    required this.first,
    required this.name,
    required this.onAvatar,
    required this.onBell,
  });

  final String first;
  final String name;
  final VoidCallback onAvatar;
  final VoidCallback onBell;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Row(
      children: <Widget>[
        Semantics(
          button: true,
          label: 'Account',
          excludeSemantics: true,
          child: InkResponse(onTap: onAvatar, child: SvInitialsDisc(name)),
        ),
        const SizedBox(width: SvSpace.s12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Wrap(
                spacing: SvSpace.s8,
                runSpacing: SvSpace.s4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  const SvLogo(height: SvLogo.compact),
                  Text(
                    'YOUR MUSIC JOURNEY',
                    style: SvType.overline.copyWith(
                      color: c.accent,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
              Semantics(
                header: true,
                child: Text(
                  'Namaste, $first',
                  style: SvType.h1.copyWith(color: c.textPrimary),
                ),
              ),
            ],
          ),
        ),
        Semantics(
          button: true,
          label: 'Notifications',
          excludeSemantics: true,
          child: IconButton(
            onPressed: onBell,
            style: IconButton.styleFrom(
              backgroundColor: c.white,
              side: BorderSide(color: c.divider),
            ),
            icon: Icon(LucideIcons.bell, size: 18, color: c.textPrimary),
          ),
        ),
      ],
    );
  }
}

/// Stitch "Today's Class": studio photo under a maroon fade.
class _TodayCard extends StatelessWidget {
  const _TodayCard({
    required this.course,
    required this.onSchedule,
    required this.onTanpura,
  });

  final String? course;
  final VoidCallback onSchedule;
  final VoidCallback onTanpura;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final String? k = course;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: c.brandFill,
        borderRadius: BorderRadius.circular(SvRadius.xl),
        boxShadow: SvShadow.elevated,
      ),
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: Image.asset(
              'assets/stitch/student_hero.jpg',
              fit: BoxFit.cover,
              alignment: Alignment.centerRight,
              excludeFromSemantics: true,
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  // Solid behind the text so gold stays above 4.5:1.
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  stops: const <double>[0, 0.6, 1],
                  colors: <Color>[
                    c.brandFill,
                    c.brandFill,
                    c.brandFill.withValues(alpha: 0.35),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(SvSpace.s20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'SAMAVEDA STUDIO',
                        style: SvType.overline.copyWith(
                          color: c.accentOnBrand,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                    if (k != null)
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: SvSpace.s8,
                            vertical: SvSpace.s4,
                          ),
                          decoration: BoxDecoration(
                            color: c.white,
                            borderRadius: BorderRadius.circular(SvRadius.full),
                          ),
                          child: Text(
                            k,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: SvType.overline.copyWith(color: c.primary),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: SvSpace.s20),
                Semantics(
                  header: true,
                  child: Text(
                    "Today's Class",
                    style: SvType.h1.copyWith(color: c.onBrand),
                  ),
                ),
                const SizedBox(height: SvSpace.s4),
                Text(
                  'No class published yet',
                  style: SvType.body.copyWith(color: c.onBrand),
                ),
                const SizedBox(height: SvSpace.s16),
                Wrap(
                  spacing: SvSpace.s8,
                  runSpacing: SvSpace.s8,
                  children: <Widget>[
                    _OnBrandButton(
                      label: 'View Schedule',
                      icon: LucideIcons.calendar,
                      gold: true,
                      onTap: onSchedule,
                    ),
                    _OnBrandButton(
                      label: 'Tanpura Sa',
                      icon: LucideIcons.audioLines,
                      gold: false,
                      onTap: onTanpura,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OnBrandButton extends StatelessWidget {
  const _OnBrandButton({
    required this.label,
    required this.icon,
    required this.gold,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool gold;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final Color fg = gold ? c.brandFill : c.onBrand;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: SvPressScale(
        enabled: true,
        child: Material(
          color: gold ? c.gold300 : c.brandFill.withValues(alpha: 0),
          shape: StadiumBorder(
            side: gold
                ? BorderSide.none
                : BorderSide(color: c.onBrand.withValues(alpha: 0.5)),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: SvTarget.min),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: SvSpace.s16),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(icon, size: 16, color: fg),
                    const SizedBox(width: SvSpace.s8),
                    Flexible(
                      child: Text(
                        label,
                        style: SvType.buttonSmall.copyWith(color: fg),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Quick Action tile: gold icon circle over a label.
class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return SvBlushCard(
      onTap: onTap,
      semanticLabel: label,
      padding: const EdgeInsets.symmetric(
        horizontal: SvSpace.s4,
        vertical: SvSpace.s12,
      ),
      child: Column(
        children: <Widget>[
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: c.iconTile,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 18, color: c.accent),
          ),
          const SizedBox(height: SvSpace.s8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: SvType.label.copyWith(color: c.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

/// Small status chip ("Awaiting Updates", "Pending").
class _Chip extends StatelessWidget {
  const _Chip(this.label, {this.filled = false});

  final String label;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: SvSpace.s8,
        vertical: SvSpace.s4,
      ),
      decoration: BoxDecoration(
        color: filled ? c.surface : c.white,
        borderRadius: BorderRadius.circular(SvRadius.full),
        border: Border.all(color: c.divider),
      ),
      child: Text(
        label,
        style: SvType.overline.copyWith(color: c.textSecondaryAa),
      ),
    );
  }
}

/// Musical Growth row: numbered icon tile, title, meta, Pending chip.
class _GrowthRow extends StatelessWidget {
  const _GrowthRow({
    required this.number,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final int number;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: SvSpace.s8),
      child: SvBlushCard(
        onTap: onTap,
        semanticLabel: '$title. $subtitle. Pending',
        padding: const EdgeInsets.all(SvSpace.s12),
        child: Row(
          children: <Widget>[
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: c.iconTile,
                borderRadius: BorderRadius.circular(SvRadius.md),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    number.toString().padLeft(2, '0'),
                    style: SvType.overline.copyWith(color: c.accent),
                  ),
                  Icon(icon, size: 14, color: c.accent),
                ],
              ),
            ),
            const SizedBox(width: SvSpace.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: SvType.title.copyWith(color: c.textPrimary),
                  ),
                  Text(
                    subtitle,
                    style: SvType.meta.copyWith(color: c.textSecondaryAa),
                  ),
                ],
              ),
            ),
            const _Chip('Pending'),
          ],
        ),
      ),
    );
  }
}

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
