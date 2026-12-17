import 'dart:async';

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';

import '../../branches/data/branch_catalog.dart';
import '../../discover/discover_routes.dart';
import '../../identity/presentation/notifications_screen.dart';
import '../../identity/presentation/privacy_terms_screen.dart';
import '../../student/blueprint/bp_kit.dart';
import '../data/class_repository.dart';
import 'teacher_data.dart';
import 'tp_classes.dart';
import 'tp_kit.dart';
import 'tp_shell.dart';
import '../../messages/messages.dart';
import '../../messages/role_messages.dart';

// Figma page "Teacher Experience" (`12252:6970`), D79. Node ids name the
// frame each widget implements.

const List<String> _weekdays = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];
const List<String> _months = <String>[
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

String _today() {
  final DateTime d = DateTime.now();
  return '${_weekdays[d.weekday - 1]}, ${d.day} ${_months[d.month - 1]}';
}

void _snack(BuildContext context, String m) => showSvToast(context, m);

/// For flows whose Figma frames exist but are not built because they need
/// the academy's teaching structure in every build (D79).
Future<void> tpUnavailable(BuildContext context, String action) => showBpDialog(
  context,
  icon: LucideIcons.info,
  title: 'Not available yet',
  message:
      '$action is not available yet. It opens once the academy sets up '
      'classes and teaching assignments.',
  confirm: 'OK',
);

// ───────────────────────── Dashboard ─────────────────────────

/// `screen-teacher-home` (`12292:68482`).
class TeacherDashboard extends StatelessWidget {
  const TeacherDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final TeacherScope scope = TeacherScope.of(context);
    final TeacherData d = scope.data;
    final List<TeacherBatch> today = <TeacherBatch>[
      for (final TeacherBatch b in d.batches)
        if (b.today) b,
    ];
    final String? notice = d.notice;
    if (!d.synthetic) return const _RealToday();
    return _TeacherHomePage(
      children: <Widget>[
        SvGreeting(
          name: d.name,
          subtitle: 'Teacher · ${d.dateLine ?? _today()}',
        ),
        const SizedBox(height: SvSpace.s24),
        Row(
          children: <Widget>[
            Expanded(
              child: _QuickTile(
                icon: LucideIcons.check,
                label: 'Mark Attendance',
                onTap: () => scope.selectTab(TeacherShell.schedule),
              ),
            ),
            const SizedBox(width: SvSpace.s12),
            Expanded(
              child: _QuickTile(
                icon: LucideIcons.search,
                label: 'Review Practice',
                badge: d.submissions.isEmpty ? null : '${d.submissions.length}',
                onTap: () => tpOpen(context, const PracticeReviews()),
              ),
            ),
            // 'Assign HW' hidden until the owner sends its Figma frame (D97).
          ],
        ),
        TpSection(
          "Today's Batches",
          action: 'VIEW ALL',
          onAction: () => scope.selectTab(TeacherShell.schedule),
        ),
        if (today.isEmpty)
          BpCard(
            sand: true,
            child: Text(
              'No batches assigned yet. Your classes appear here once the '
              'academy assigns them to you.',
              style: Bp.sans(14, color: Bp.muted),
            ),
          ),
        for (int i = 0; i < today.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(height: SvSpace.s16),
          _BatchCard(batch: today[i], start: i == 0),
        ],
        if (d.attention.isNotEmpty) ...<Widget>[
          const TpSection('Students Needing Attention'),
          for (final AttentionNote a in d.attention) ...<Widget>[
            _AttentionCard(note: a),
            const SizedBox(height: SvSpace.s12),
          ],
        ],
        if (notice != null) ...<Widget>[
          const SizedBox(height: SvSpace.s12),
          BpCard(
            sand: true,
            padding: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const TpEyebrow('Academy Notice'),
                const SizedBox(height: SvSpace.s8),
                Text(notice, style: Bp.serif(20)),
              ],
            ),
          ),
        ],
        const SizedBox(height: SvSpace.s24),
        BpCard(
          sand: true,
          padding: 20,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                '“The teacher is the channel through which divine knowledge '
                'flows into the heart of the seeker.”',
                style: Bp.serif(19).copyWith(
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              const TpEyebrow('— Upanishadic Wisdom'),
            ],
          ),
        ),
      ],
    );
  }
}

/// Teacher home frame (Figma "Teacher Home" `12868:24614`, D99): brand bar
/// over the page.
class _TeacherHomePage extends StatelessWidget {
  const _TeacherHomePage({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final TeacherScope scope = TeacherScope.of(context);
    return Scaffold(
      backgroundColor: Bp.canvas,
      body: SvHomePage(
        bar: SvHomeBar(
          roleLabel: 'Teacher portal',
          initial: scope.data.name,
          onAvatar: () => scope.selectTab(TeacherShell.more),
        ),
        children: children,
      ),
    );
  }
}

/// T01 in the Stitch teacher-home layout: a real teacher's Today. Before
/// classes exist the hero says so and the priorities show their empty
/// states.
class _RealToday extends StatelessWidget {
  const _RealToday();

  static const List<String> _days = <String>[
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  @override
  Widget build(BuildContext context) {
    final TeacherScope scope = TeacherScope.of(context);
    final SvColors c = SvColors.of(context);
    final List<String> branches = <String>[
      for (final String id in scope.branches)
        BranchCatalog.byId(id)?.name ?? id,
    ];
    final String name = scope.data.name;
    final String who = name.trim().isEmpty ? 'Teacher' : name.trim();
    final DateTime now = DateTime.now();
    void tab(int i) => scope.selectTab(i);
    final List<Widget> children = <Widget>[
      // Header: branch line, greeting, account disc.
      Row(
        children: <Widget>[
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
                      [...branches, 'Faculty'].join(' · ').toUpperCase(),
                      style: SvType.overline.copyWith(
                        color: c.accent,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: SvSpace.s4),
                Semantics(
                  header: true,
                  child: Text(
                    'Pranam, $who',
                    style: SvType.h1.copyWith(color: c.textPrimary),
                  ),
                ),
              ],
            ),
          ),
          Semantics(
            button: true,
            label: 'Account',
            excludeSemantics: true,
            child: InkResponse(
              onTap: () => tab(TeacherShell.more),
              child: SvInitialsDisc(name),
            ),
          ),
        ],
      ),
      const SizedBox(height: SvSpace.s16),
      // Week strip: today and the next five days; opens the calendar.
      Row(
        children: <Widget>[
          for (int i = 0; i < 6; i++) ...<Widget>[
            if (i > 0) const SizedBox(width: SvSpace.s8),
            Expanded(
              child: _WeekDay(
                day: now.add(Duration(days: i)),
                label: _days[now.add(Duration(days: i)).weekday - 1],
                selected: i == 0,
                onTap: () => tab(TeacherShell.calendar),
              ),
            ),
          ],
        ],
      ),
      const SizedBox(height: SvSpace.s20),
      if (scope.classes != null)
        const _TodayClasses()
      else
        const _NoClassesHero(),
      const SizedBox(height: SvSpace.s24),
      SvSectionHeader(
        title: 'Today’s Priorities',
        actionLabel: 'Workbench',
        onAction: () => tab(TeacherShell.students),
      ),
      const SizedBox(height: SvSpace.s8),
      _PriorityGrid(
        items: <(IconData, String, String, VoidCallback)>[
          (
            LucideIcons.users,
            'My Students',
            'Awaiting class allocation.',
            () => tab(TeacherShell.students),
          ),
          (
            LucideIcons.clipboardCheck,
            'Attendance',
            'No class to mark.',
            () => tab(TeacherShell.calendar),
          ),
          (
            LucideIcons.audioLines,
            'Practice Reviews',
            'No recordings to review.',
            () => tpOpen(context, const PracticeReviews()),
          ),
          (
            LucideIcons.clipboardList,
            'Assignments',
            'No assignments published.',
            () => tpUnavailable(context, 'Assignments'),
          ),
        ],
      ),
      const SizedBox(height: SvSpace.s12),
      const SvSectionHeader(title: 'Academy Notices'),
      const SizedBox(height: SvSpace.s8),
      SvUpdateRow(
        icon: LucideIcons.megaphone,
        title: 'Faculty Announcements',
        subtitle: 'Latest notices from the academy.',
        onTap: () => DiscoverRoutes.community(context),
      ),
      const SizedBox(height: SvSpace.s24),
      Text(
        'TEACHING TOOLS',
        style: SvType.overline.copyWith(
          color: c.textSecondaryAa,
          letterSpacing: 1.2,
        ),
      ),
      const SizedBox(height: SvSpace.s12),
      Row(
        children: <Widget>[
          for (final (IconData, String, int) t in <(IconData, String, int)>[
            (LucideIcons.calendar, 'Calendar', TeacherShell.calendar),
            (LucideIcons.graduationCap, 'Students', TeacherShell.students),
            (LucideIcons.usersRound, 'Families', TeacherShell.families),
            (LucideIcons.user, 'Profile', TeacherShell.more),
          ]) ...<Widget>[
            if (t.$3 != TeacherShell.calendar)
              const SizedBox(width: SvSpace.s8),
            Expanded(
              child: SvBlushCard(
                onTap: () => tab(t.$3),
                semanticLabel: t.$2,
                padding: const EdgeInsets.symmetric(
                  vertical: SvSpace.s12,
                  horizontal: SvSpace.s4,
                ),
                child: Column(
                  children: <Widget>[
                    Icon(t.$1, size: 18, color: c.accent),
                    const SizedBox(height: SvSpace.s4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        t.$2,
                        style: SvType.bodyBold.copyWith(color: c.textPrimary),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    ];
    return Scaffold(
      backgroundColor: Bp.canvas,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            SvSpace.screen,
            SvSpace.s16,
            SvSpace.screen,
            SvSpace.s48,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (int i = 0; i < children.length; i++)
                SvEntrance(index: i, child: children[i]),
            ],
          ),
        ),
      ),
    );
  }
}

/// One day of the Stitch week strip.
class _WeekDay extends StatelessWidget {
  const _WeekDay({
    required this.day,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final DateTime day;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final Color ink = selected ? c.onBrand : c.textPrimary;
    final BorderRadius r = BorderRadius.circular(SvRadius.lg);
    return Semantics(
      button: true,
      selected: selected,
      label: '$label ${day.day}${selected ? ', today' : ''}',
      excludeSemantics: true,
      child: Material(
        color: selected ? c.brandFill : c.white,
        shape: RoundedRectangleBorder(
          borderRadius: r,
          side: selected ? BorderSide.none : BorderSide(color: c.divider),
        ),
        child: InkWell(
          borderRadius: r,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: SvSpace.s8),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                children: <Widget>[
                  Text(
                    label.toUpperCase(),
                    style: SvType.overline.copyWith(color: ink),
                  ),
                  Text(
                    '${day.day}'.padLeft(2, '0'),
                    style: SvType.title.copyWith(color: ink),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Stitch "Today's Priorities": two-column cards with an arrow.
class _PriorityGrid extends StatelessWidget {
  const _PriorityGrid({required this.items});

  final List<(IconData, String, String, VoidCallback)> items;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    Widget card((IconData, String, String, VoidCallback) it) => SvBlushCard(
      onTap: it.$4,
      semanticLabel: '${it.$2}, ${it.$3}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              SvIconTile(it.$1),
              const Spacer(),
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: c.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: c.divider),
                ),
                child: Icon(
                  LucideIcons.arrowRight,
                  size: 16,
                  color: c.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: SvSpace.s20),
          Text(it.$2, style: SvType.title.copyWith(color: c.textPrimary)),
          const SizedBox(height: SvSpace.s4),
          Text(it.$3, style: SvType.body.copyWith(color: c.textSecondaryAa)),
        ],
      ),
    );
    return Column(
      children: <Widget>[
        for (int i = 0; i < items.length; i += 2)
          Padding(
            padding: const EdgeInsets.only(bottom: SvSpace.s12),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Expanded(child: card(items[i])),
                  const SizedBox(width: SvSpace.s12),
                  Expanded(
                    child: i + 1 < items.length
                        ? card(items[i + 1])
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Stitch "Today's Schedule" hero: instruments photo under a maroon fade.
class _NoClassesHero extends StatelessWidget {
  const _NoClassesHero();

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: c.brandFill,
        borderRadius: BorderRadius.circular(SvRadius.xl),
        boxShadow: SvShadow.elevated,
      ),
      child: Stack(
        children: <Widget>[
          // Photo band fades to solid maroon before the text starts, so
          // the text stays above 4.5:1 at any text size.
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 120,
            child: Image.asset(
              'assets/stitch/teacher_hero.jpg',
              fit: BoxFit.cover,
              excludeFromSemantics: true,
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 121,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    c.brandFill.withValues(alpha: 0.15),
                    c.brandFill,
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              SvSpace.s20,
              112,
              SvSpace.s20,
              SvSpace.s20,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Wrap(
                  spacing: SvSpace.s8,
                  runSpacing: SvSpace.s8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Text(
                      'TODAY’S SCHEDULE',
                      style: SvType.overline.copyWith(
                        color: c.onBrand,
                        letterSpacing: 1.2,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: ShapeDecoration(
                        shape: StadiumBorder(
                          side: BorderSide(color: c.accentOnBrand),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: c.accentOnBrand,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: SvSpace.s4),
                          Flexible(
                            child: Text(
                              'Awaiting Allocation',
                              style: SvType.caption.copyWith(color: c.onBrand),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: SvSpace.s8),
                Text(
                  'No classes assigned yet.',
                  style: SvType.h1.copyWith(color: c.onBrand),
                ),
                const SizedBox(height: SvSpace.s8),
                Text(
                  'Your timetable appears when the academy assigns your '
                  'teaching groups.',
                  style: SvType.body.copyWith(color: c.onBrand),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Today's real classes on the Today tab (D90).
class _TodayClasses extends StatefulWidget {
  const _TodayClasses();

  @override
  State<_TodayClasses> createState() => _TodayClassesState();
}

class _TodayClassesState extends State<_TodayClasses> {
  Stream<List<ClassSession>>? _today;

  @override
  Widget build(BuildContext context) {
    final TeacherScope scope = TeacherScope.of(context);
    final String key = dayKey(DateTime.now());
    _today ??= scope.classes!.sessions(scope.uid, key, key);
    return StreamBuilder<List<ClassSession>>(
      stream: _today,
      builder: (BuildContext context, AsyncSnapshot<List<ClassSession>> snap) {
        final List<ClassSession> list = snap.data ?? const <ClassSession>[];
        if (snap.hasData && list.isEmpty) return const _NoClassesHero();
        if (list.isEmpty) {
          return BpCard(
            sand: true,
            child: Text(
              snap.hasError
                  ? "Your classes couldn't be loaded. Check your connection and try again."
                  : snap.hasData
                  ? 'No classes today. Your classes appear here once the academy assigns them to you.'
                  : 'Loading your classes…',
              style: Bp.sans(14, color: Bp.muted),
            ),
          );
        }
        return Column(
          children: <Widget>[
            const SvSectionHeader(title: 'Today’s classes'),
            const SizedBox(height: SvSpace.s12),
            for (final ClassSession c in list) ...<Widget>[
              ClassSessionRow(session: c),
              const SizedBox(height: SvSpace.s12),
            ],
          ],
        );
      },
    );
  }
}

class _QuickTile extends StatelessWidget {
  const _QuickTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.badge,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final String? b = badge;
    return Semantics(
      button: true,
      label: b == null ? label : '$label, $b waiting',
      excludeSemantics: true,
      child: Material(
        color: Bp.sand,
        borderRadius: BorderRadius.circular(SvRadius.xl),
        child: InkWell(
          borderRadius: BorderRadius.circular(SvRadius.xl),
          onTap: onTap,
          child: Stack(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 16,
                  horizontal: 6,
                ),
                child: Column(
                  children: <Widget>[
                    Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        color: Bp.navFill,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, size: 20, color: Bp.maroon),
                    ),
                    const SizedBox(height: SvSpace.s12),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: Bp.sans(12, weight: Bp.bold),
                    ),
                  ],
                ),
              ),
              if (b != null)
                Positioned(
                  top: 6,
                  right: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Bp.goldInk,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      b,
                      style: Bp.sans(11, weight: Bp.bold, color: Bp.white),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BatchCard extends StatelessWidget {
  const _BatchCard({required this.batch, this.start = false});

  final TeacherBatch batch;
  final bool start;

  @override
  Widget build(BuildContext context) => BpCard(
    sand: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(child: TpEyebrow(batch.title)),
            Text(
              batch.time.replaceFirst(RegExp('^0'), ''),
              style: Bp.sans(14, weight: Bp.semi, color: Bp.maroon),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          '${batch.students} Students  •  ${batch.room}',
          style: Bp.sans(14),
        ),
        if (start) ...<Widget>[
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerLeft,
            child: SizedBox(
              width: 140,
              child: BpButton(
                'Start Session',
                onPressed: () => tpOpen(context, LiveClass(batch: batch)),
              ),
            ),
          ),
        ],
      ],
    ),
  );
}

class _AttentionCard extends StatelessWidget {
  const _AttentionCard({required this.note});

  final AttentionNote note;

  @override
  Widget build(BuildContext context) {
    final TeacherStudent? s = TeacherScope.of(context).data.student(note.name);
    return BpCard(
      borderColor: Bp.danger.withValues(alpha: 0.2),
      onTap: s == null
          ? null
          : () => tpOpen(context, StudentProfile(student: s)),
      child: Row(
        children: <Widget>[
          BpAvatar(size: 40, asset: note.avatar, name: note.name),
          const SizedBox(width: SvSpace.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(note.name, style: Bp.serif(18)),
                Text(note.reason, style: Bp.sans(12, color: Bp.danger)),
              ],
            ),
          ),
          const Icon(LucideIcons.triangleAlert, size: 18, color: Bp.danger),
        ],
      ),
    );
  }
}

// ───────────────────────── Students ─────────────────────────

/// `screen-student-list-overview` (`12292:68778`); empty
/// `screen-empty-no-students` (`12292:70636`); no matches
/// `screen-student-empty-search` (`12352:3661`).
class MyStudents extends StatefulWidget {
  const MyStudents({super.key});

  @override
  State<MyStudents> createState() => _MyStudentsState();
}

class _MyStudentsState extends State<MyStudents> {
  static const List<String> _filters = <String>[
    'All',
    'Vocal',
    'Violin',
    'Beginner',
    'Intermediate',
  ];
  String _query = '';
  int _filter = 0;

  @override
  Widget build(BuildContext context) {
    final TeacherScope scope = TeacherScope.of(context);
    if (scope.classes != null && !scope.data.synthetic) {
      return const TeacherStudentsReal();
    }
    final List<TeacherStudent> all = scope.data.students;
    if (all.isEmpty) {
      // T05 (`12705:2699`).
      return const TpPage(
        children: <Widget>[
          TpHeader(title: 'Students', subtitle: 'Students assigned to you'),
          SizedBox(height: SvSpace.s16),
          TpEmpty(
            icon: LucideIcons.users,
            title: 'No students assigned yet',
            message:
                'Students appear here when the academy assigns them to your '
                'classes.',
          ),
        ],
      );
    }
    final String f = _filters[_filter];
    final List<TeacherStudent> shown = <TeacherStudent>[
      for (final TeacherStudent s in all)
        if (s.name.toLowerCase().contains(_query.toLowerCase()) &&
            (_filter == 0 || s.course == f || s.level == f))
          s,
    ];
    return TpPage(
      children: <Widget>[
        const TpHeader(title: 'My Students'),
        const SizedBox(height: SvSpace.s20),
        BpSearchField(
          hint: 'Search student by name...',
          onChanged: (String v) => setState(() => _query = v.trim()),
        ),
        const SizedBox(height: SvSpace.s16),
        BpChips(
          labels: _filters,
          selected: _filter,
          onSelected: (int i) => setState(() => _filter = i),
        ),
        const SizedBox(height: SvSpace.s20),
        if (shown.isEmpty)
          const BpEmpty(
            icon: LucideIcons.searchX,
            title: 'No students found',
            message: 'Try another name or clear the filter.',
          ),
        for (final TeacherStudent s in shown) ...<Widget>[
          BpCard(
            sand: true,
            onTap: () => tpOpen(context, StudentProfile(student: s)),
            child: Row(
              children: <Widget>[
                BpAvatar(
                  size: 40,
                  asset: 'assets/teacher/preview_student_girl.jpg',
                  name: s.name,
                ),
                const SizedBox(width: SvSpace.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(s.name, style: Bp.serif(18)),
                      Text(
                        '${s.course} • ${s.level}',
                        style: Bp.sans(12, color: Bp.muted),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Text(
                      '${s.attendance}%',
                      style: Bp.sans(14, weight: Bp.bold, color: Bp.maroon),
                    ),
                    Text(s.lastSeen, style: Bp.sans(11, color: Bp.muted)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

/// `screen-student-profile` (`12292:68929`) with its tabs: Progress =
/// `screen-journey` (`12292:69190`), Journal = `screen-guru-journal`
/// (`12292:69014`), Readiness = `screen-readiness` (`12292:69105`).
class StudentProfile extends StatefulWidget {
  const StudentProfile({super.key, required this.student});

  final TeacherStudent student;

  @override
  State<StudentProfile> createState() => _StudentProfileState();
}

class _StudentProfileState extends State<StudentProfile> {
  static const List<String> _tabs = <String>[
    'Overview',
    'Progress',
    'Journal',
    'Readiness',
  ];
  int _tab = 0;
  int _journalFilter = 0;

  @override
  Widget build(BuildContext context) {
    final TeacherSample? s = TeacherScope.of(context).data.sample;
    final TeacherStudent st = widget.student;
    if (s == null) {
      return const TpPage(
        back: true,
        children: <Widget>[
          TpEmpty(
            icon: LucideIcons.user,
            title: 'Profile unavailable',
            message: 'Student profiles open once students are assigned to you.',
          ),
        ],
      );
    }
    final String first = st.name;
    return TpPage(
      back: true,
      children: <Widget>[
        Row(
          children: <Widget>[
            BpAvatar(
              size: 64,
              asset: 'assets/teacher/preview_student_girl.jpg',
              name: st.name,
            ),
            const SizedBox(width: SvSpace.s16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Semantics(
                    header: true,
                    child: Text(st.name, style: Bp.serif(28)),
                  ),
                  Text(
                    'Carnatic ${st.course} • ${st.level}',
                    style: Bp.sans(14, color: Bp.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: SvSpace.s20),
        Row(
          children: <Widget>[
            for (int i = 0; i < s.stats.length; i++) ...<Widget>[
              if (i > 0) const SizedBox(width: 10),
              Expanded(
                child: BpCard(
                  sand: true,
                  padding: 12,
                  child: Column(
                    children: <Widget>[
                      FittedBox(
                        child: Text(
                          i == 0 ? '${st.attendance}%' : s.stats[i].$1,
                          style: Bp.serif(22),
                        ),
                      ),
                      const SizedBox(height: SvSpace.s4),
                      Text(
                        s.stats[i].$2,
                        textAlign: TextAlign.center,
                        style: Bp.sans(12, color: Bp.muted),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: SvSpace.s20),
        _Segments(
          labels: _tabs,
          selected: _tab,
          onSelected: (int i) => setState(() => _tab = i),
        ),
        const SizedBox(height: SvSpace.s20),
        ...switch (_tab) {
          0 => _overview(s),
          1 => _journey(s, first),
          2 => _journal(s),
          _ => _readiness(s),
        },
      ],
    );
  }

  List<Widget> _overview(TeacherSample s) => <Widget>[
    BpCard(
      sand: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const TpEyebrow('Current Syllabus'),
          const SizedBox(height: SvSpace.s8),
          Text(s.syllabusTitle, style: Bp.serif(20)),
          const SizedBox(height: 6),
          Text(s.syllabusBody, style: Bp.sans(14)),
        ],
      ),
    ),
    const TpSection('Recent Milestones'),
    Wrap(
      spacing: 10,
      runSpacing: 10,
      children: <Widget>[
        for (final String m in s.milestones)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: Bp.sandCard(10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(LucideIcons.star, size: 16, color: Bp.goldInk),
                const SizedBox(width: SvSpace.s8),
                Text(m, style: Bp.sans(13, weight: Bp.medium)),
              ],
            ),
          ),
      ],
    ),
    const SizedBox(height: SvSpace.s20),
    BpCard(
      sand: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const TpEyebrow('Parent Contact'),
          const SizedBox(height: SvSpace.s8),
          Text(s.parentName, style: Bp.serif(20)),
          const SizedBox(height: SvSpace.s4),
          Text(s.parentPhone, style: Bp.sans(14)),
        ],
      ),
    ),
    const SizedBox(height: SvSpace.s20),
    Row(
      children: <Widget>[
        Expanded(
          child: BpButton(
            'Message Parent',
            onPressed: () {
              final List<Conversation> c = TeacherScope.of(context)
                  .data
                  .conversations;
              tpOpen(context, ChatScreen(conversation: c.first));
            },
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: BpButton(
            'Edit Journal',
            outlined: true,
            onPressed: () => setState(() => _tab = 2),
          ),
        ),
      ],
    ),
  ];

  List<Widget> _journey(TeacherSample s, String first) => <Widget>[
    const TpEyebrow('Learning Timeline'),
    const SizedBox(height: 6),
    Text("$first's Journey", style: Bp.serif(28)),
    const SizedBox(height: SvSpace.s16),
    for (final (String at, String title, String body) in s.journey)
      Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(top: 4, right: 18),
              child: Icon(
                Icons.circle,
                size: 10,
                color: at == 'Current' ? Bp.goldInk : Bp.maroon,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    at,
                    style: Bp.sans(12, weight: Bp.bold, color: Bp.goldInk),
                  ),
                  Text(title, style: Bp.serif(19)),
                  Text(body, style: Bp.sans(13)),
                ],
              ),
            ),
          ],
        ),
      ),
  ];

  List<Widget> _journal(TeacherSample s) {
    const List<String> tags = <String>[
      'All',
      'Shruti',
      'Laya',
      'Technique',
      'Expression',
      'Confidence',
    ];
    final String t = tags[_journalFilter];
    return <Widget>[
      const TpEyebrow('Teacher Journal'),
      const SizedBox(height: SvSpace.s12),
      BpChips(
        labels: tags,
        selected: _journalFilter,
        onSelected: (int i) => setState(() => _journalFilter = i),
      ),
      const SizedBox(height: SvSpace.s16),
      for (final (String date, String mood, String text, List<String> tg)
          in s.journal)
        if (_journalFilter == 0 || tg.contains(t)) ...<Widget>[
          BpCard(
            sand: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(child: TpEyebrow(date)),
                    Text(mood, style: Bp.sans(13, color: Bp.muted)),
                  ],
                ),
                const SizedBox(height: 10),
                Text('“$text”', style: Bp.serif(18)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: <Widget>[
                    for (final String x in tg) TpPill(x, color: Bp.ink),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: SvSpace.s12),
        ],
      BpButton(
        'New Journal Entry',
        icon: LucideIcons.plus,
        onPressed: () => _snack(
          context,
          'Preview: journal entries are not saved in this preview.',
        ),
      ),
    ];
  }

  List<Widget> _readiness(TeacherSample s) => <Widget>[
    const TpEyebrow('Performance Assessment'),
    const SizedBox(height: 6),
    Text('Readiness Status', style: Bp.serif(24)),
    const SizedBox(height: SvSpace.s12),
    for (final (String label, String status) in s.readiness) ...<Widget>[
      BpCard(
        sand: true,
        child: Row(
          children: <Widget>[
            Expanded(child: Text(label, style: Bp.serif(18))),
            TpPill(
              status,
              color: status == 'Ready' ? Bp.success : Bp.ink,
              fill: status == 'Ready' ? Bp.successFill : Bp.white,
            ),
          ],
        ),
      ),
      const SizedBox(height: 10),
    ],
    const TpSection('Skill Assessment Matrix'),
    for (final (String label, int pct) in s.matrix) ...<Widget>[
      BpCard(
        sand: true,
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(child: Text(label, style: Bp.sans(14))),
                Text(
                  '$pct%',
                  style: Bp.sans(14, weight: Bp.bold, color: Bp.maroon),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TpBar(pct / 100),
          ],
        ),
      ),
      const SizedBox(height: 10),
    ],
    BpCard(
      sand: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const TpEyebrow('Teacher Recommendation'),
          const SizedBox(height: SvSpace.s8),
          Text('“${s.recommendation}”', style: Bp.serif(18)),
        ],
      ),
    ),
  ];
}

/// Sand segmented control (profile tabs, This Week / This Month).
class _Segments extends StatelessWidget {
  const _Segments({
    required this.labels,
    required this.selected,
    required this.onSelected,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(SvSpace.s4),
    decoration: Bp.sandCard(14),
    child: Row(
      children: <Widget>[
        for (int i = 0; i < labels.length; i++)
          Expanded(
            child: Semantics(
              button: true,
              selected: i == selected,
              label: labels[i],
              excludeSemantics: true,
              child: Material(
                color: i == selected ? Bp.white : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => onSelected(i),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 40),
                    child: Center(
                      child: FittedBox(
                        child: Text(
                          labels[i],
                          style: Bp.sans(
                            13,
                            weight: i == selected ? Bp.bold : Bp.medium,
                            color: i == selected ? Bp.maroon : Bp.muted,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

// ───────────────────────── Schedule ─────────────────────────

/// `screen-teacher-schedule` (`12292:68581`); empty
/// `screen-empty-no-classes` (`12292:70589`).
class TodaySchedule extends StatefulWidget {
  const TodaySchedule({super.key});

  @override
  State<TodaySchedule> createState() => _TodayScheduleState();
}

class _TodayScheduleState extends State<TodaySchedule> {
  static const List<String> _letters = <String>[
    'M',
    'T',
    'W',
    'T',
    'F',
    'S',
    'S',
  ];
  static const List<String> _names = <String>[
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];
  late final DateTime _now = DateUtils.dateOnly(DateTime.now());
  late DateTime _monday = _now.subtract(Duration(days: _now.weekday - 1));
  int? _day;

  // The week's sessions, re-queried only when the week changes.
  DateTime? _streamWeek;
  Stream<List<ClassSession>>? _week;

  Stream<List<ClassSession>> _weekOf(TeacherScope scope) {
    if (_streamWeek != _monday || _week == null) {
      _streamWeek = _monday;
      _week = scope.classes!.sessions(
        scope.uid,
        dayKey(_monday),
        dayKey(_monday.add(const Duration(days: 6))),
      );
    }
    return _week!;
  }

  @override
  Widget build(BuildContext context) {
    final TeacherScope scope = TeacherScope.of(context);
    final TeacherData d = scope.data;
    // The sample is printed for Tuesday 12; real weeks start today.
    final bool sample = d.synthetic;
    final bool real = !sample && scope.classes != null;
    // Real weeks show Sunday too (TE02); the sample frame shows Mon–Sat.
    final int days = sample ? 6 : 7;
    final int selected =
        _day ?? (sample ? 1 : (_now.weekday - 1).clamp(0, days - 1));
    final bool sampleDay = sample && selected == 1;
    return TpPage(
      children: <Widget>[
        TpHeader(
          // T02 (`12705:2528`) for real teachers; the sample keeps its frame.
          title: !sample ? 'Calendar' : "Today's Schedule",
          subtitle: sample
              ? null
              : _monday == _now.subtract(Duration(days: _now.weekday - 1))
              ? 'This week'
              : 'Week of ${dayLabel(dayKey(_monday))}',
          trailing: IconButton(
            tooltip: 'Pick a week',
            icon: const Icon(LucideIcons.calendar, color: Bp.maroon),
            onPressed: () async {
              final DateTime? p = await showDatePicker(
                context: context,
                initialDate: _monday.add(Duration(days: selected)),
                firstDate: _now.subtract(const Duration(days: 365)),
                lastDate: _now.add(const Duration(days: 365)),
              );
              if (p == null) return;
              setState(() {
                _monday = p.subtract(Duration(days: p.weekday - 1));
                _day = (p.weekday - 1).clamp(0, days - 1);
              });
            },
          ),
        ),
        const SizedBox(height: SvSpace.s20),
        Row(
          children: <Widget>[
            for (int i = 0; i < days; i++) ...<Widget>[
              if (i > 0) SizedBox(width: sample ? 8 : 6),
              Expanded(
                child: _DayChip(
                  letter: sample ? _letters[i] : _names[i],
                  day: sample ? 11 + i : _monday.add(Duration(days: i)).day,
                  on: i == selected,
                  onTap: () => setState(() => _day = i),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: SvSpace.s20),
        if (real)
          StreamBuilder<List<ClassSession>>(
            stream: _weekOf(scope),
            builder:
                (BuildContext context, AsyncSnapshot<List<ClassSession>> snap) {
                  if (snap.hasError) {
                    return BpCard(
                      sand: true,
                      child: Text(
                        "Your classes couldn't be loaded. Check your connection and try again.",
                        style: Bp.sans(14, color: Bp.muted),
                      ),
                    );
                  }
                  if (!snap.hasData) {
                    return const SvSkeleton();
                  }
                  if (snap.data!.isEmpty) return const _NoClassesWeek();
                  final String key = dayKey(
                    _monday.add(Duration(days: selected)),
                  );
                  final List<ClassSession> list = <ClassSession>[
                    for (final ClassSession c in snap.data!)
                      if (c.date == key) c,
                  ];
                  if (list.isEmpty) {
                    return BpCard(
                      sand: true,
                      child: Text(
                        'No classes on ${dayLabel(key)}.',
                        style: Bp.sans(14, color: Bp.muted),
                      ),
                    );
                  }
                  return Column(
                    children: <Widget>[
                      for (final ClassSession c in list) ...<Widget>[
                        ClassSessionRow(session: c),
                        const SizedBox(height: SvSpace.s12),
                      ],
                    ],
                  );
                },
          )
        else if (!sample)
          const _NoClassesWeek()
        else if (!sampleDay)
          TpEmpty(
            icon: LucideIcons.shapes,
            title: 'No Classes Today',
            message:
                'Your teaching schedule is clear for today. Use this peaceful '
                'interval to evaluate student practice submissions or update '
                'the curriculum tracker.',
            primary: 'Review Practice Submissions',
            onPrimary: () => tpOpen(context, const PracticeReviews()),
            secondary: 'Plan Upcoming Lessons',
            onSecondary: () => tpUnavailable(context, 'Lesson planning'),
          )
        else
          for (final TeacherBatch b in d.batches) ...<Widget>[
            _TimelineRow(batch: b),
            const SizedBox(height: SvSpace.s12),
          ],
      ],
    );
  }
}

/// T02 (`12705:2528`): the week before the academy publishes schedules.
class _NoClassesWeek extends StatelessWidget {
  const _NoClassesWeek();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      const TpEmpty(
        icon: LucideIcons.calendar,
        title: 'No classes this week',
        message:
            'Classes appear here once the academy publishes schedules and '
            'assigns you.',
      ),
      const SizedBox(height: SvSpace.s16),
      Text(
        'Tapping a class opens its Live Teaching Workspace.',
        style: SvType.support.copyWith(
          color: SvColors.of(context).textSecondaryAa,
        ),
      ),
    ],
  );
}

class _DayChip extends StatelessWidget {
  const _DayChip({
    required this.letter,
    required this.day,
    required this.on,
    required this.onTap,
  });

  final String letter;
  final int day;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: on,
    label: '$letter $day',
    excludeSemantics: true,
    child: Material(
      color: on ? Bp.maroon : Bp.sand,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text(
                letter,
                style: Bp.sans(
                  13,
                  weight: Bp.semi,
                  color: on ? Bp.white : Bp.muted,
                ),
              ),
              FittedBox(
                child: Text(
                  '$day',
                  style: Bp.serif(18, color: on ? Bp.white : Bp.maroon),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({required this.batch});

  final TeacherBatch batch;

  @override
  Widget build(BuildContext context) {
    final bool live = batch.status == BatchStatus.inProgress;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          width: 66,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                batch.time,
                style: Bp.sans(13, weight: Bp.bold, color: Bp.maroon),
              ),
              Text('45 Min', style: Bp.sans(11, color: Bp.muted)),
            ],
          ),
        ),
        Expanded(
          child: BpCard(
            sand: true,
            borderColor: live ? Bp.gold : null,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 8,
                  runSpacing: 6,
                  children: <Widget>[
                    Text(batch.title, style: Bp.serif(18)),
                    TpPill(
                      batch.status.label,
                      color: switch (batch.status) {
                        BatchStatus.completed => Bp.muted,
                        BatchStatus.inProgress => Bp.success,
                        BatchStatus.upcoming => Bp.goldInk,
                      },
                      fill: live ? Bp.successFill : Bp.white,
                    ),
                  ],
                ),
                const SizedBox(height: SvSpace.s8),
                Text(
                  batch.oneOnOne
                      ? batch.room
                      : '${batch.room} • ${batch.students} Students',
                  style: Bp.sans(13),
                ),
                if (live) ...<Widget>[
                  const SizedBox(height: SvSpace.s12),
                  SizedBox(
                    width: 160,
                    child: BpButton(
                      'Enter Classroom',
                      onPressed: () => tpOpen(context, LiveClass(batch: batch)),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// `screen-live-class` (`12292:68693`). Preview only: real accounts have
/// no batches to open.
class LiveClass extends StatefulWidget {
  const LiveClass({super.key, required this.batch});

  final TeacherBatch batch;

  @override
  State<LiveClass> createState() => _LiveClassState();
}

class _LiveClassState extends State<LiveClass> {
  late final List<bool> _present;
  late final List<bool> _objectives;
  final Stopwatch _clock = Stopwatch()..start();
  Timer? _tick;
  int _coach = 0; // seconds left on the coaching timer; 0 = stopped

  TeacherSample get _s => TeacherScope.of(context).data.sample!;

  @override
  void initState() {
    super.initState();
    final TeacherSample s = TeacherScope.active!.data.sample!;
    _present = <bool>[for (final (_, bool p, _) in s.roster) p];
    _objectives = <bool>[for (final (_, bool done) in s.objectives) done];
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        if (_coach > 0) _coach--;
      });
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  String _mmss(int sec) =>
      '${(sec ~/ 60).toString().padLeft(2, '0')}:${(sec % 60).toString().padLeft(2, '0')}';

  Future<void> _end() async {
    final bool ok = await showBpDialog(
      context,
      icon: LucideIcons.circleCheck,
      title: 'End this session?',
      message: 'Attendance for ${widget.batch.title} will be saved.',
      confirm: 'End Session',
    );
    if (!ok || !mounted) return;
    final int present = _present.where((bool p) => p).length;
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => AttendanceSaved(
          batch: widget.batch.title,
          present: present,
          absent: _present.length - present,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final TeacherSample s = _s;
    return Scaffold(
      backgroundColor: Bp.canvas,
      body: Column(
        children: <Widget>[
          Container(
            color: Bp.maroon,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  SvSpace.s4,
                  SvSpace.s4,
                  SvSpace.s16,
                  SvSpace.s16,
                ),
                child: Row(
                  children: <Widget>[
                    BpBackButton(
                      color: Bp.white,
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Semantics(
                            header: true,
                            child: Text(
                              widget.batch.title,
                              style: Bp.serif(24, color: Bp.white),
                            ),
                          ),
                          Text(
                            '${widget.batch.room.toUpperCase()} • ${s.guruLine}',
                            style: Bp.sans(
                              11,
                              weight: Bp.bold,
                              color: Bp.white,
                              spacing: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: SvSpace.s8,
                        vertical: SvSpace.s4,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: Bp.gold),
                        borderRadius: BorderRadius.circular(SvRadius.lg),
                      ),
                      child: Text(
                        _mmss(_clock.elapsed.inSeconds),
                        semanticsLabel:
                            'Session time ${_mmss(_clock.elapsed.inSeconds)}',
                        style: Bp.sans(13, weight: Bp.bold, color: Bp.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                SvSpace.s16,
                SvSpace.s0,
                SvSpace.s16,
                SvSpace.s24,
              ),
              children: <Widget>[
                TpSection(
                  'Active Attendance',
                  action: 'SELECT ALL',
                  onAction: () => setState(
                    () => _present.fillRange(0, _present.length, true),
                  ),
                ),
                GridView.count(
                  crossAxisCount: 3,
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.92,
                  children: <Widget>[
                    for (int i = 0; i < s.roster.length; i++)
                      _RosterTile(
                        name: s.roster[i].$1,
                        avatar: s.roster[i].$3,
                        present: _present[i],
                        onTap: () => setState(() => _present[i] = !_present[i]),
                      ),
                  ],
                ),
                const TpSection("Today's Lesson Objectives"),
                for (int i = 0; i < s.objectives.length; i++) ...<Widget>[
                  Semantics(
                    checked: _objectives[i],
                    label: s.objectives[i].$1,
                    excludeSemantics: true,
                    child: BpCard(
                      sand: true,
                      onTap: () =>
                          setState(() => _objectives[i] = !_objectives[i]),
                      child: Row(
                        children: <Widget>[
                          Icon(
                            _objectives[i]
                                ? LucideIcons.check
                                : LucideIcons.plus,
                            color: _objectives[i] ? Bp.maroon : Bp.muted,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              s.objectives[i].$1,
                              style: Bp.sans(14).copyWith(
                                decoration: _objectives[i]
                                    ? TextDecoration.underline
                                    : null,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 10),
                BpCard(
                  sand: true,
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            const TpEyebrow('Coaching Timer'),
                            const SizedBox(height: 6),
                            Text(
                              '${_mmss(_coach == 0 ? 480 : _coach)} Min Sing-along',
                              style: Bp.serif(20),
                            ),
                          ],
                        ),
                      ),
                      IconButton.filled(
                        tooltip: _coach == 0
                            ? 'Start coaching timer'
                            : 'Stop coaching timer',
                        style: IconButton.styleFrom(backgroundColor: Bp.maroon),
                        onPressed: () =>
                            setState(() => _coach = _coach == 0 ? 480 : 0),
                        icon: Icon(
                          _coach == 0
                              ? LucideIcons.chevronRight
                              : LucideIcons.square,
                          color: Bp.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const TpSection('Teacher Live Notes'),
                BpTextField(
                  label: 'Teacher Live Notes',
                  hint: s.liveNotesHint,
                  maxLines: 3,
                ),
                const SizedBox(height: SvSpace.s20),
                BpButton('End Classroom Session', onPressed: _end),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RosterTile extends StatelessWidget {
  const _RosterTile({
    required this.name,
    required this.avatar,
    required this.present,
    required this.onTap,
  });

  final String name;
  final String avatar;
  final bool present;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '$name, ${present ? 'present' : 'absent'}',
    hint: 'Double tap to mark ${present ? 'absent' : 'present'}',
    excludeSemantics: true,
    child: BpCard(
      sand: true,
      padding: 8,
      borderColor: present ? Bp.gold : null,
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          BpAvatar(size: 36, asset: avatar, name: name),
          const SizedBox(height: 6),
          FittedBox(
            child: Text(name, style: Bp.sans(12, weight: Bp.medium)),
          ),
          const SizedBox(height: 6),
          TpPill(
            present ? 'Present' : 'Absent',
            color: present ? Bp.success : Bp.danger,
            fill: present ? Bp.successFill : Bp.dangerFill,
          ),
        ],
      ),
    ),
  );
}

/// `screen-success-attendance` (`12292:70681`).
class AttendanceSaved extends StatelessWidget {
  const AttendanceSaved({
    super.key,
    required this.batch,
    required this.present,
    required this.absent,
  });

  final String batch;
  final int present;
  final int absent;

  @override
  Widget build(BuildContext context) => TpPage(
    children: <Widget>[
      TpSuccess(
        title: 'Attendance Saved',
        message: 'Preview: sample register only. Nothing is stored.',
        eyebrow: 'Batch Details',
        heading: batch,
        lines: <String>['$present Present • $absent Absent'],
        primary: 'Back to Schedule',
        onPrimary: () {
          Navigator.of(context).popUntil((Route<dynamic> r) => r.isFirst);
          TeacherScope.of(context).selectTab(TeacherShell.schedule);
        },
      ),
    ],
  );
}

// ───────────────────────── Messages ─────────────────────────

/// `screen-conversation-list` (`12401:78336`); empty
/// `screen-messages-empty` (`12429:69847`).
class AllConversations extends StatefulWidget {
  const AllConversations({super.key});

  @override
  State<AllConversations> createState() => _AllConversationsState();
}

class _AllConversationsState extends State<AllConversations> {
  static const List<String> _filters = <String>[
    'All',
    'Students',
    'Parents',
    'Staff',
    'Priority',
  ];
  int _filter = 0;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final TeacherScope scope = TeacherScope.of(context);
    final MessagesRepository? messages = MessagesScope.of(context);
    final ClassRepository? classes = scope.classes;
    if (classes != null && messages != null && !scope.data.synthetic) {
      return TeacherInbox(
        uid: scope.uid,
        repository: messages,
        classes: classes,
      );
    }
    final List<Conversation> all = scope.data.conversations;
    if (all.isEmpty) {
      // T10 (`12705:2973`).
      return const TpPage(
        children: <Widget>[
          TpHeader(title: 'Families', subtitle: 'Family Engagement Hub'),
          SizedBox(height: SvSpace.s16),
          TpEmpty(
            icon: LucideIcons.messageSquare,
            title: 'No conversations yet',
            message:
                'Message the families of your students here once students are '
                'assigned and the Hub opens.',
          ),
          SizedBox(height: SvSpace.s12),
          SvPendingCard(
            feature: 'Announcements to a class',
            purpose: 'Send one update to every family in a class.',
            opensWhen: 'Opens when classes and the Hub are set up.',
          ),
        ],
      );
    }
    final List<Conversation> shown = <Conversation>[
      for (final Conversation c in all)
        if (c.name.toLowerCase().contains(_query.toLowerCase()) &&
            (_filter == 0 ||
                (_filter == 4 ? c.starred : c.group == _filters[_filter])))
          c,
    ];
    return TpPage(
      children: <Widget>[
        const TpHeader(title: 'All Conversations', size: 32),
        const SizedBox(height: SvSpace.s20),
        BpSearchField(
          hint: 'Search messages...',
          onChanged: (String v) => setState(() => _query = v.trim()),
        ),
        const SizedBox(height: SvSpace.s16),
        BpChips(
          labels: _filters,
          selected: _filter,
          onSelected: (int i) => setState(() => _filter = i),
        ),
        const SizedBox(height: SvSpace.s16),
        Row(
          children: <Widget>[
            Expanded(
              child: Text('Sort by:', style: Bp.sans(13, color: Bp.muted)),
            ),
            Text(
              'Recent',
              style: Bp.sans(13, weight: Bp.bold, color: Bp.maroon),
            ),
          ],
        ),
        const SizedBox(height: SvSpace.s12),
        if (shown.isEmpty)
          const BpEmpty(
            icon: LucideIcons.searchX,
            title: 'No conversations found',
            message: 'Try another name or filter.',
          ),
        for (final Conversation c in shown) ...<Widget>[
          BpCard(
            sand: true,
            onTap: () => tpOpen(context, ChatScreen(conversation: c)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                BpAvatar(size: 44, asset: c.avatar, name: c.name),
                const SizedBox(width: SvSpace.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(child: Text(c.name, style: Bp.serif(18))),
                          if (c.starred)
                            const Padding(
                              padding: EdgeInsets.only(right: SvSpace.s4),
                              child: Icon(
                                LucideIcons.star,
                                size: 14,
                                color: Bp.goldInk,
                              ),
                            ),
                          Text(c.when, style: Bp.sans(11, color: Bp.muted)),
                        ],
                      ),
                      const SizedBox(height: SvSpace.s4),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: <Widget>[
                          TpPill(c.tag, color: Bp.white, fill: Bp.goldInk),
                          if (c.unread > 0)
                            TpPill(
                              '${c.unread}',
                              color: Bp.white,
                              fill: Bp.maroon,
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        c.preview,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: c.preview == 'typing...'
                            ? Bp.sans(14, weight: Bp.bold, color: Bp.maroon)
                            : Bp.sans(13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

/// `screen-chat-conversation` (`12401:78441`). Preview: messages typed
/// here stay on this screen; nothing is sent.
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.conversation});

  final Conversation conversation;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _text = TextEditingController();
  final List<(String, bool, String)> _added = <(String, bool, String)>[];

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _send() {
    final String t = _text.text.trim();
    if (t.isEmpty) return;
    setState(() {
      _added.add((t, true, 'Now'));
      _text.clear();
    });
    _snack(context, 'Preview: nothing is sent.');
  }

  @override
  Widget build(BuildContext context) {
    final Conversation c = widget.conversation;
    final TeacherSample? s = TeacherScope.of(context).data.sample;
    final List<(String, bool, String)> msgs = <(String, bool, String)>[
      if (s != null && c.group == 'Parents') ...s.chat,
      if (s != null && c.group != 'Parents') (c.preview, false, c.when),
      ..._added,
    ];
    return Scaffold(
      backgroundColor: Bp.canvas,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Container(
              color: Bp.sand,
              padding: const EdgeInsets.fromLTRB(
                SvSpace.s4,
                SvSpace.s8,
                SvSpace.s16,
                SvSpace.s12,
              ),
              child: Row(
                children: <Widget>[
                  BpBackButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  BpAvatar(size: 44, asset: c.avatar, name: c.name),
                  const SizedBox(width: SvSpace.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Semantics(
                          header: true,
                          child: Text(c.name, style: Bp.serif(20)),
                        ),
                        const SizedBox(height: SvSpace.s4),
                        TpPill(c.tag, color: Bp.white, fill: Bp.goldInk),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(SvSpace.s16),
                children: <Widget>[
                  for (final (String text, bool mine, String time) in msgs)
                    Align(
                      alignment: mine
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Column(
                          crossAxisAlignment: mine
                              ? CrossAxisAlignment.end
                              : CrossAxisAlignment.start,
                          children: <Widget>[
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 290),
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: mine ? Bp.maroon : Bp.sand,
                                  borderRadius: BorderRadius.circular(
                                    SvRadius.xl,
                                  ),
                                ),
                                child: Text(
                                  text,
                                  style: Bp.sans(
                                    14,
                                    color: mine ? Bp.white : Bp.ink,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: SvSpace.s4),
                            Text(time, style: Bp.sans(11, color: Bp.muted)),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Container(
              color: Bp.sand,
              padding: const EdgeInsets.fromLTRB(
                SvSpace.s16,
                SvSpace.s8,
                SvSpace.s8,
                SvSpace.s8,
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: TextField(
                      controller: _text,
                      onSubmitted: (_) => _send(),
                      decoration: const InputDecoration(
                        hintText: 'Type a message...',
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  IconButton.filled(
                    tooltip: 'Send',
                    style: IconButton.styleFrom(backgroundColor: Bp.maroon),
                    onPressed: _send,
                    icon: const Icon(
                      LucideIcons.send,
                      color: Bp.white,
                      size: 18,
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

// ───────────────────────── Practice reviews ─────────────────────────

/// `screen-practice-review-overview` (`12292:69736`).
class PracticeReviews extends StatefulWidget {
  const PracticeReviews({super.key});

  @override
  State<PracticeReviews> createState() => _PracticeReviewsState();
}

class _PracticeReviewsState extends State<PracticeReviews> {
  int _range = 0;

  @override
  Widget build(BuildContext context) {
    final List<PracticeSubmission> subs = TeacherScope.of(context)
        .data
        .submissions;
    return TpPage(
      back: true,
      children: <Widget>[
        const TpHeader(
          eyebrow: 'Riyaz Evaluation',
          title: 'Practice Reviews',
          subtitle: 'Student submissions awaiting review',
        ),
        if (subs.isEmpty)
          const TpEmpty(
            icon: LucideIcons.mic,
            title: 'Nothing to Review',
            message:
                'Practice recordings from your students appear here once '
                'students are assigned to you.',
          )
        else ...<Widget>[
          const SizedBox(height: SvSpace.s16),
          BpCard(
            sand: true,
            child: Column(
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const Expanded(
                      child: TpEyebrow('Weekly Batch Practice Health'),
                    ),
                    Text(
                      TeacherScope.of(context).data.sample!.practiceHealth,
                      style: Bp.sans(12, weight: Bp.bold, color: Bp.maroon),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TpBar(
                  TeacherScope.of(context).data.sample!.practiceHealthValue,
                ),
              ],
            ),
          ),
          const SizedBox(height: SvSpace.s12),
          _Segments(
            labels: const <String>['This Week', 'This Month'],
            selected: _range,
            onSelected: (int i) => setState(() => _range = i),
          ),
          const SizedBox(height: SvSpace.s12),
          for (final PracticeSubmission p in subs) ...<Widget>[
            BpCard(
              sand: true,
              child: Column(
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      BpAvatar(size: 44, asset: p.avatar, name: p.name),
                      const SizedBox(width: SvSpace.s12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(p.name, style: Bp.serif(19)),
                            Text(p.detail, style: Bp.sans(12, color: Bp.muted)),
                          ],
                        ),
                      ),
                      TpStars(p.stars, label: '${p.name} practice'),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: <Widget>[
                      const Icon(
                        LucideIcons.trendingUp,
                        size: 16,
                        color: Bp.success,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          p.trend,
                          style: Bp.sans(12, weight: Bp.semi),
                        ),
                      ),
                      SizedBox(
                        width: 170,
                        child: BpButton(
                          'Review Submission',
                          onPressed: () =>
                              tpOpen(context, ReviewWorkspace(submission: p)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: SvSpace.s12),
          ],
        ],
      ],
    );
  }
}

/// `screen-review-workspace` (`12397:72155`); submitted =
/// `screen-review-success` (`12302:73357`).
class ReviewWorkspace extends StatefulWidget {
  const ReviewWorkspace({super.key, required this.submission});

  final PracticeSubmission submission;

  @override
  State<ReviewWorkspace> createState() => _ReviewWorkspaceState();
}

class _ReviewWorkspaceState extends State<ReviewWorkspace> {
  late final List<int> _ratings = <int>[
    for (final (_, int r) in TeacherScope.active!.data.sample!.ratings) r,
  ];

  @override
  Widget build(BuildContext context) {
    final TeacherSample s = TeacherScope.of(context).data.sample!;
    final PracticeSubmission p = widget.submission;
    final double avg =
        _ratings.reduce((int a, int b) => a + b) / _ratings.length;
    return TpPage(
      back: true,
      bottom: Row(
        children: <Widget>[
          Expanded(
            child: BpButton(
              'Save Draft',
              outlined: true,
              onPressed: () =>
                  _snack(context, 'Preview: drafts are not saved.'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: BpButton(
              'Submit Review',
              onPressed: () => Navigator.of(context).pushReplacement(
                MaterialPageRoute<void>(
                  builder: (_) => TpPage(
                    children: <Widget>[
                      TpSuccess(
                        title: 'Review Submitted',
                        message: 'Preview: nothing is sent to the student.',
                        eyebrow: 'Practice Review',
                        heading: p.name,
                        lines: <String>[
                          s.reviewAssignment,
                          'Overall ${avg.toStringAsFixed(1)} / 5.0',
                        ],
                        primary: 'Back to Reviews',
                        onPrimary: () => Navigator.of(context).maybePop(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      children: <Widget>[
        const TpHeader(
          eyebrow: 'Evaluation Desk',
          title: 'Review Workspace',
          subtitle: 'Grade and provide feedback on student work',
          size: 30,
        ),
        const SizedBox(height: SvSpace.s16),
        BpCard(
          sand: true,
          child: Row(
            children: <Widget>[
              BpAvatar(size: 44, asset: p.avatar, name: p.name),
              const SizedBox(width: SvSpace.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(p.name, style: Bp.serif(19)),
                    Text(
                      s.reviewStudentLine,
                      style: Bp.sans(12, color: Bp.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: SvSpace.s8),
        Text(
          'Assignment: ${s.reviewAssignment}',
          style: Bp.sans(12, weight: Bp.bold, color: Bp.goldInk),
        ),
        const SizedBox(height: SvSpace.s16),
        const TpEyebrow('Student Recording'),
        const SizedBox(height: SvSpace.s8),
        BpCard(
          sand: true,
          child: Row(
            children: <Widget>[
              const Icon(LucideIcons.circlePlay, size: 32, color: Bp.maroon),
              const SizedBox(width: SvSpace.s12),
              Expanded(
                child: Text(s.reviewFile, style: Bp.sans(13, weight: Bp.semi)),
              ),
              Text('03:00', style: Bp.sans(12, color: Bp.muted)),
            ],
          ),
        ),
        Text(
          'Sample only: this preview has no audio.',
          style: Bp.sans(12, color: Bp.muted),
        ),
        const SizedBox(height: SvSpace.s16),
        const TpEyebrow('Performance Ratings'),
        const SizedBox(height: SvSpace.s8),
        BpCard(
          sand: true,
          child: Column(
            children: <Widget>[
              for (int i = 0; i < _ratings.length; i++)
                Row(
                  children: <Widget>[
                    Expanded(child: Text(s.ratings[i].$1, style: Bp.sans(14))),
                    TpStars(
                      _ratings[i],
                      label: s.ratings[i].$1,
                      onRate: (int v) => setState(() => _ratings[i] = v),
                    ),
                  ],
                ),
              const SizedBox(height: SvSpace.s12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Overall Calculated Score',
                      style: Bp.sans(15, weight: Bp.bold),
                    ),
                  ),
                  Text(
                    '${avg.toStringAsFixed(1)} / 5.0',
                    style: Bp.serif(20, color: Bp.goldInk),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: SvSpace.s16),
        const TpEyebrow('Teacher Notes & Recommendations'),
        const SizedBox(height: SvSpace.s8),
        for (final (String label, String text) in s.reviewNotes) ...<Widget>[
          BpTextField(
            label: label,
            controller: TextEditingController(text: text),
            maxLines: 3,
          ),
          const SizedBox(height: SvSpace.s12),
        ],
      ],
    );
  }
}

// ───────────────────────── Assignments ─────────────────────────

/// `screen-assignments-overview` (`12292:69893`).
class Assignments extends StatefulWidget {
  const Assignments({super.key});

  @override
  State<Assignments> createState() => _AssignmentsState();
}

class _AssignmentsState extends State<Assignments> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final List<Assignment> all = TeacherScope.of(context).data.assignments;
    final List<Assignment> shown = <Assignment>[
      for (final Assignment a in all)
        if (_tab == 0 || (_tab == 1) == (a.done < a.total)) a,
    ];
    return TpPage(
      back: true,
      fab: FloatingActionButton(
        tooltip: 'New assignment',
        backgroundColor: Bp.maroon,
        shape: const CircleBorder(),
        onPressed: () => tpUnavailable(context, 'Creating assignments'),
        child: const Icon(LucideIcons.plus, color: Bp.white),
      ),
      children: <Widget>[
        const TpHeader(
          eyebrow: 'Curriculum Focus',
          title: 'Assignments',
          subtitle: 'Manage weekly tasks & homeworks',
        ),
        const SizedBox(height: SvSpace.s12),
        _Segments(
          labels: const <String>['Active', 'Pending', 'Completed'],
          selected: _tab,
          onSelected: (int i) => setState(() => _tab = i),
        ),
        const SizedBox(height: SvSpace.s12),
        if (all.isEmpty)
          const TpEmpty(
            icon: LucideIcons.clipboardList,
            title: 'No Assignments Yet',
            message:
                'Homework you set for your batches appears here once the '
                'academy assigns your classes.',
          )
        else if (shown.isEmpty)
          const BpEmpty(
            icon: LucideIcons.clipboardCheck,
            title: 'Nothing here yet',
            message: 'No assignments in this list.',
          ),
        for (int i = 0; i < shown.length; i++) ...<Widget>[
          BpCard(
            sand: true,
            borderColor: i == 0 && _tab == 0 ? Bp.gold : null,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(child: TpEyebrow(shown[i].batch)),
                    Text(shown[i].due, style: Bp.sans(12, color: Bp.muted)),
                  ],
                ),
                const SizedBox(height: 10),
                Text(shown[i].title, style: Bp.serif(20)),
                const SizedBox(height: SvSpace.s12),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'Submissions',
                        style: Bp.sans(12, color: Bp.muted),
                      ),
                    ),
                    Text(
                      '${shown[i].done} / ${shown[i].total}',
                      style: Bp.sans(12, weight: Bp.bold, color: Bp.maroon),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                TpBar(shown[i].done / shown[i].total),
              ],
            ),
          ),
          const SizedBox(height: SvSpace.s12),
        ],
      ],
    );
  }
}

// ───────────────────────── Profile ─────────────────────────

/// `screen-profile-dashboard` (`12408:69937`), plus Notifications,
/// Privacy, Discover and Log Out rows (needed in every role, D79).
class TeacherWorkspace extends StatelessWidget {
  const TeacherWorkspace({super.key});

  @override
  Widget build(BuildContext context) {
    final TeacherScope scope = TeacherScope.of(context);
    final TeacherData d = scope.data;
    final TeacherSample? s = d.sample;
    final String? emp = d.employeeId;
    final List<TeacherBatch> today = <TeacherBatch>[
      for (final TeacherBatch b in d.batches)
        if (b.today) b,
    ];
    final List<(String, String)> stats =
        s?.profileStats ??
        <(String, String)>[
          ('${d.students.length}', 'Active Students'),
          ('${d.batches.length}', 'Total Batches'),
        ];
    return TpPage(
      back: true, // opened from More (D86)
      children: <Widget>[
        TpHeader(
          eyebrow: 'Teacher Companion',
          title: 'Teacher Workspace',
          subtitle: '${d.name} • Profile Dashboard',
        ),
        const SizedBox(height: SvSpace.s20),
        BpCard(
          sand: true,
          child: Row(
            children: <Widget>[
              BpAvatar(size: 72, asset: d.avatar, name: d.name),
              const SizedBox(width: SvSpace.s16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(d.name, style: Bp.serif(22)),
                    Text(d.role, style: Bp.sans(13, color: Bp.muted)),
                    if (emp != null)
                      Text(emp, style: Bp.sans(12, color: Bp.muted)),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (s != null) ...<Widget>[
          const SizedBox(height: SvSpace.s16),
          BpCard(
            sand: true,
            child: Row(
              children: <Widget>[
                SizedBox(
                  width: SvSpace.s32,
                  height: 32,
                  child: CircularProgressIndicator(
                    value: s.profileCompleteValue,
                    strokeWidth: 3,
                    color: Bp.gold,
                    backgroundColor: Bp.border,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        s.profileComplete,
                        style: Bp.sans(14, weight: Bp.bold, color: Bp.maroon),
                      ),
                      Text(
                        s.profileCompleteHint,
                        style: Bp.sans(12, color: Bp.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: SvSpace.s16),
        for (int r = 0; r < stats.length; r += 2) ...<Widget>[
          if (r > 0) const SizedBox(height: SvSpace.s12),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (int i = r; i < r + 2; i++) ...<Widget>[
                  if (i > r) const SizedBox(width: SvSpace.s12),
                  Expanded(
                    child: i >= stats.length
                        ? const SizedBox.shrink()
                        : BpCard(
                            sand: true,
                            child: Column(
                              children: <Widget>[
                                Text(stats[i].$1, style: Bp.serif(22)),
                                Text(
                                  stats[i].$2,
                                  textAlign: TextAlign.center,
                                  style: Bp.sans(12, color: Bp.muted),
                                ),
                              ],
                            ),
                          ),
                  ),
                ],
              ],
            ),
          ),
        ],
        TpSection(
          "Today's Batches",
          action: 'VIEW ALL',
          onAction: () => scope.selectTab(TeacherShell.schedule),
        ),
        if (today.isEmpty)
          BpCard(
            sand: true,
            child: Text(
              'No batches assigned yet.',
              style: Bp.sans(14, color: Bp.muted),
            ),
          ),
        for (final TeacherBatch b in today) ...<Widget>[
          _BatchCard(batch: b),
          const SizedBox(height: SvSpace.s12),
        ],
        if (s != null) ...<Widget>[
          const TpSection('Recent Activity'),
          for (final (String what, String at) in s.activity)
            Padding(
              padding: const EdgeInsets.only(bottom: SvSpace.s12),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(
                      color: Bp.sand,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      LucideIcons.check,
                      size: 16,
                      color: Bp.maroon,
                    ),
                  ),
                  const SizedBox(width: SvSpace.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(what, style: Bp.sans(14)),
                        Text(at, style: Bp.sans(11, color: Bp.muted)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
        const SizedBox(height: SvSpace.s16),
        Row(
          children: <Widget>[
            Expanded(
              child: _QuickTile(
                icon: LucideIcons.settings,
                label: 'Edit Profile',
                onTap: () => showBpDialog(
                  context,
                  icon: LucideIcons.info,
                  title: 'Managed by the academy',
                  message:
                      'Your name, role and branch are set by the academy. '
                      'Ask the academy office to change them.',
                  confirm: 'OK',
                ),
              ),
            ),
            const SizedBox(width: SvSpace.s12),
            Expanded(
              child: _QuickTile(
                icon: LucideIcons.calendar,
                label: 'View Schedule',
                onTap: () => scope.selectTab(TeacherShell.schedule),
              ),
            ),
            const SizedBox(width: SvSpace.s12),
            Expanded(
              child: _QuickTile(
                icon: LucideIcons.file,
                label: 'Documents',
                onTap: () => tpUnavailable(context, 'Documents'),
              ),
            ),
          ],
        ),
        const SizedBox(height: SvSpace.s24),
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
