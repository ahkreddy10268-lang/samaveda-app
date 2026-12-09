import 'dart:math' as math;

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';

import 'bp_kit.dart';
import 'bp_shell.dart';
import 'student_data.dart';

/// Blueprint section 4 — Attendance Tracking (17 frames). Overview is the
/// Progress tab root and Week View the Schedule tab root (D64).
/// Attendance records exist only as preview sample data until real
/// attendance is recorded; `synthetic` is compile-time false in release,
/// so the sample screens are dropped from release builds (D72).
AttendanceData? _att(BuildContext c) {
  final StudentData d = StudentScope.of(c).data;
  return d.synthetic ? d.attendance : null;
}

/// Figma `Attendance / Overview` (`12475:15596`) and, with no records,
/// `Attendance / Empty State` (`12516:86638`).
class AttendanceOverview extends StatefulWidget {
  const AttendanceOverview({super.key, this.tabRoot = false});

  final bool tabRoot;

  @override
  State<AttendanceOverview> createState() => _AttendanceOverviewState();
}

class _AttendanceOverviewState extends State<AttendanceOverview> {
  bool _warned = false;

  @override
  Widget build(BuildContext context) {
    final AttendanceData? a = _att(context);
    if (a == null) return AttendanceEmpty(tabRoot: widget.tabRoot);
    if (a.rate < a.minimumRate && !_warned) {
      _warned = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _warn(context, a));
    }
    return BpPage(
      title: 'Attendance',
      back: !widget.tabRoot,
      trailing: const AttendanceMenu(),
      children: <Widget>[
        _RateCard(rate: a.rate, title: a.rating, message: a.message),
        _CalendarCard(a: a),
        BpTitledCard(
          title: 'Monthly Summary',
          sand: true,
          children: <Widget>[
            Row(
              children: <Widget>[
                _Figure(a.attended, 'Attended', Bp.maroon),
                _Figure(a.missed, 'Missed', Bp.danger),
                _Figure(a.holidays, 'Holidays', Bp.ink),
              ],
            ),
            const Divider(height: 1, color: Bp.border),
            Text(
              a.insight,
              style: Bp.sans(12, weight: Bp.semi, color: Bp.goldInk),
            ),
          ],
        ),
        BpCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('Teacher Remarks', style: Bp.serif(16, color: Bp.goldInk)),
              const SizedBox(height: SvSpace.s8),
              Text(a.remark, style: Bp.sans(12)),
            ],
          ),
        ),
        BpCard(
          onTap: () => bpOpen(context, const AttendanceAnalytics()),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text('3-Month Trend', style: Bp.serif(18)),
              const SizedBox(height: SvSpace.s12),
              _TrendBars(trend: a.trend),
            ],
          ),
        ),
      ],
    );
  }

  static Future<void> _warn(BuildContext context, AttendanceData a) async {
    final bool schedule = await showBpDialog(
      context,
      icon: LucideIcons.triangleAlert,
      danger: true,
      title: 'Low Attendance Warning',
      message:
          'Your attendance has dropped to ${a.rate}%. The minimum required '
          'attendance is ${a.minimumRate}%. You need to attend the next 3 '
          'consecutive classes to maintain eligibility.',
      confirm: 'View Schedule',
      cancel: 'Understood',
    );
    if (schedule && context.mounted) {
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const AttendanceWeekView()),
      );
    }
  }
}

/// Added entry points (D66): the blueprint draws these screens but no
/// button that opens them from Overview.
class AttendanceMenu extends StatelessWidget {
  const AttendanceMenu({super.key});

  @override
  Widget build(BuildContext context) => PopupMenuButton<Widget>(
    tooltip: 'More attendance options',
    icon: const Icon(LucideIcons.ellipsisVertical, color: Bp.maroon),
    color: Bp.white,
    onSelected: (Widget page) => bpOpen(context, page),
    itemBuilder: (_) => <PopupMenuEntry<Widget>>[
      for (final (String label, Widget page) in <(String, Widget)>[
        ('Attendance Log', const AttendanceHistory()),
        ('Analytics', const AttendanceAnalytics()),
        ('Request Leave', const LeaveRequest()),
        ('Leave History', const LeaveHistory()),
        ('Attendance Policy', const AttendancePolicy()),
      ])
        PopupMenuItem<Widget>(
          value: page,
          child: Text(label, style: Bp.sans(14, weight: Bp.medium)),
        ),
    ],
  );
}

/// `ProgressSection`: 64 ring (sand track, maroon arc), title, message.
class _RateCard extends StatelessWidget {
  const _RateCard({
    required this.rate,
    required this.title,
    required this.message,
  });

  final int rate;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => BpCard(
    child: Row(
      children: <Widget>[
        SizedBox(
          width: SvSpace.s64,
          height: 64,
          child: CustomPaint(
            painter: _RingPainter(rate / 100),
            child: Center(
              child: Text(
                '$rate%',
                style: Bp.sans(14, weight: Bp.bold, color: Bp.maroon),
              ),
            ),
          ),
        ),
        const SizedBox(width: SvSpace.s16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(title, style: Bp.serif(20)),
              const SizedBox(height: SvSpace.s4),
              Text(message, style: Bp.sans(12, color: Bp.muted)),
            ],
          ),
        ),
      ],
    ),
  );
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.value);
  final double value;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect r = Offset.zero & size;
    final Paint track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..color = Bp.sand;
    canvas.drawArc(r.deflate(2), 0, math.pi * 2, false, track);
    canvas.drawArc(
      r.deflate(2),
      -math.pi / 2,
      math.pi * 2 * value,
      false,
      track
        ..color = Bp.maroon
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.value != value;
}

class _Figure extends StatelessWidget {
  const _Figure(this.value, this.label, this.color);
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(value, style: Bp.serif(22, color: color)),
        const SizedBox(height: SvSpace.s4),
        Text(label, style: Bp.sans(10, color: Bp.muted)),
      ],
    ),
  );
}

class _TrendBars extends StatelessWidget {
  const _TrendBars({required this.trend});
  final List<(String, int)> trend;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
    crossAxisAlignment: CrossAxisAlignment.end,
    children: <Widget>[
      for (int i = 0; i < trend.length; i++)
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 32,
                height: 64.0 + (trend[i].$2 - trend.first.$2) * 3,
                decoration: BoxDecoration(
                  color: i == trend.length - 1
                      ? Bp.maroon
                      : Bp.chevron.withValues(alpha: 0.6 + 0.2 * i),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(SvRadius.sm),
                  ),
                ),
              ),
              const SizedBox(height: SvSpace.s4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '${trend[i].$1} ${trend[i].$2}%',
                  style: Bp.sans(12, color: Bp.muted),
                ),
              ),
            ],
          ),
        ),
    ],
  );
}

/// `CalendarCard`: month title (opens `Sheet — Select Month`), weekday
/// header, 7-column grid, legend. Tapping a class day opens `Sheet —
/// Session Summary`.
class _CalendarCard extends StatelessWidget {
  const _CalendarCard({required this.a});
  final AttendanceData a;

  static const List<String> _wd = <String>[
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
    final int lead = a.firstWeekday - 1;
    final int cells = ((lead + a.daysInMonth + 6) ~/ 7) * 7;
    return Container(
      padding: const EdgeInsets.all(SvSpace.s16),
      decoration: BoxDecoration(
        color: Bp.sand,
        borderRadius: BorderRadius.circular(SvRadius.xl),
        border: Border.all(color: Bp.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Flexible(
                child: InkWell(
                  onTap: () => showSelectMonthSheet(context, a),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 40),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Flexible(child: Text(a.month, style: Bp.serif(18))),
                        const Icon(
                          LucideIcons.chevronDown,
                          size: 16,
                          color: Bp.maroon,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const Spacer(),
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Bp.maroon,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: SvSpace.s8),
              Text('Present', style: Bp.sans(10, color: Bp.muted)),
            ],
          ),
          const SizedBox(height: SvSpace.s12),
          Row(
            children: <Widget>[
              for (final String w in _wd)
                Expanded(
                  child: Text(
                    w,
                    textAlign: TextAlign.center,
                    style: Bp.sans(12, weight: Bp.semi, color: Bp.muted),
                  ),
                ),
            ],
          ),
          const SizedBox(height: SvSpace.s8),
          for (int row = 0; row < cells ~/ 7; row++)
            Padding(
              padding: const EdgeInsets.only(bottom: SvSpace.s8),
              child: Row(
                children: <Widget>[
                  for (int col = 0; col < 7; col++)
                    Expanded(child: _day(context, row * 7 + col - lead + 1)),
                ],
              ),
            ),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: <Widget>[
              _legend(Bp.dangerFill, 'Class Day'),
              _legend(Bp.holiday, 'Festival/Holiday'),
              _legend(Bp.gold, 'Today'),
              _legend(Bp.maroon, 'Event', dot: true),
            ],
          ),
        ],
      ),
    );
  }

  Widget _day(BuildContext context, int day) {
    final bool inMonth = day >= 1 && day <= a.daysInMonth;
    final int shown = inMonth
        ? day
        : (day > a.daysInMonth ? day - a.daysInMonth : 0);
    if (shown == 0) return const SizedBox(height: 44);
    final bool absent = inMonth && a.absentDays.contains(day);
    final bool present = inMonth && a.presentDays.contains(day);
    final bool today = inMonth && day == a.today;
    final Color ink = !inMonth
        ? Bp.muted
        : absent
        ? Bp.danger
        : today
        ? Bp.goldInk
        : Bp.ink;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 1),
      child: Semantics(
        button: present || absent,
        label:
            '$shown${absent
                ? ', absent'
                : present
                ? ', present'
                : ''}${today ? ', today' : ''}',
        excludeSemantics: true,
        child: Material(
          color: absent ? Bp.dangerFill : Bp.sand,
          borderRadius: BorderRadius.circular(SvRadius.lg),
          child: InkWell(
            borderRadius: BorderRadius.circular(SvRadius.lg),
            onTap: present || absent
                ? () => showSessionSummarySheet(context, day, absent: absent)
                : null,
            child: SizedBox(
              height: 44,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Text(
                      '$shown',
                      style: Bp.sans(
                        14,
                        weight: today ? Bp.bold : Bp.semi,
                        color: ink,
                      ),
                    ),
                    if (present || today)
                      Container(
                        margin: const EdgeInsets.only(top: 2),
                        width: today ? 6 : 4,
                        height: today ? 6 : 4,
                        decoration: BoxDecoration(
                          color: today ? Bp.gold : Bp.maroon,
                          shape: BoxShape.circle,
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

  static Widget _legend(Color c, String label, {bool dot = false}) => Row(
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      Container(
        width: dot ? 6 : 10,
        height: dot ? 6 : 10,
        decoration: BoxDecoration(
          color: c,
          borderRadius: dot ? null : BorderRadius.circular(SvRadius.sm),
          shape: dot ? BoxShape.circle : BoxShape.rectangle,
        ),
      ),
      const SizedBox(width: SvSpace.s8),
      Flexible(
        child: Text(
          label,
          style: Bp.sans(12, weight: Bp.semi, color: Bp.muted),
        ),
      ),
    ],
  );
}

/// Figma `Attendance / Sheet — Select Month` (`12516:86964`). Choosing
/// June opens `Dialog — Session Info` (the June summary the blueprint
/// draws); months without records say so.
Future<void> showSelectMonthSheet(BuildContext context, AttendanceData a) =>
    showBpSheet<void>(
      context,
      title: 'Select Month',
      children: (BuildContext sheet) => <Widget>[
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final String m in const <String>[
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
            ])
              ChoiceChip(
                label: Text('$m 2024'),
                selected: a.month == '$m 2024',
                selectedColor: Bp.maroon,
                backgroundColor: Bp.white,
                side: const BorderSide(color: Bp.border),
                labelStyle: Bp.sans(
                  12,
                  weight: Bp.semi,
                  color: a.month == '$m 2024' ? Bp.white : Bp.ink,
                ),
                onSelected: (_) {
                  Navigator.pop(sheet);
                  if (m == 'June') {
                    _monthSummary(context);
                  } else if ('$m 2024' != a.month) {
                    showSvToast(context, 'No records for $m 2024.');
                  }
                },
              ),
          ],
        ),
        const SizedBox(height: SvSpace.s16),
        Text(
          'Select Year',
          style: Bp.sans(12, weight: Bp.semi, color: Bp.muted),
        ),
        const SizedBox(height: SvSpace.s8),
        const BpBadge('2024', radius: 8, size: 12),
      ],
    );

Future<void> _monthSummary(BuildContext context) => showDialog<void>(
  context: context,
  barrierColor: Colors.black.withValues(alpha: 0.4),
  builder: (BuildContext ctx) => Dialog(
    backgroundColor: Bp.white,
    insetPadding: const EdgeInsets.symmetric(horizontal: SvSpace.s32),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(SvRadius.xl),
    ),
    child: Padding(
      padding: const EdgeInsets.all(SvSpace.s24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text('June 2024 — Summary', style: Bp.serif(20)),
          const SizedBox(height: SvSpace.s16),
          for (final (String k, String v) in const <(String, String)>[
            ('Total Classes', '22'),
            ('Present', '20'),
            ('Absent', '1'),
            ('Late', '1'),
            ('Excused', '0'),
            ('Attendance Rate', '90%'),
          ]) ...<Widget>[
            BpKeyValue(k, v, size: 14),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 10),
          BpButton('View Full Month', onPressed: () => Navigator.pop(ctx)),
        ],
      ),
    ),
  ),
);

/// Figma `Attendance / Sheet — Session Summary` (`12516:87166`).
Future<void> showSessionSummarySheet(
  BuildContext context,
  int day, {
  required bool absent,
}) => showBpSheet<void>(
  context,
  title: 'July $day, 2024',
  children: (BuildContext sheet) => <Widget>[
    Align(
      alignment: Alignment.centerLeft,
      child: BpBadge.status(absent ? 'Absent' : 'Present'),
    ),
    const SizedBox(height: SvSpace.s16),
    for (final (String k, String v) in const <(String, String)>[
      ('COURSE', 'Carnatic Vocal — Grade 3'),
      ('TIME', '10:00 AM – 11:30 AM (1h 30m)'),
      ('TEACHER', 'Your Vocal teacher'),
    ]) ...<Widget>[
      Text(
        k,
        style: Bp.sans(10, weight: Bp.bold, color: Bp.muted),
      ),
      const SizedBox(height: SvSpace.s4),
      Text(v, style: Bp.sans(14, weight: Bp.semi)),
      const SizedBox(height: SvSpace.s12),
    ],
    Container(
      padding: const EdgeInsets.all(SvSpace.s12),
      decoration: Bp.sandCard(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Session Note',
            style: Bp.sans(12, weight: Bp.bold, color: Bp.maroon),
          ),
          const SizedBox(height: SvSpace.s4),
          Text(
            '"Raga practice — Shankarabharanam. Focus on higher octave '
            'transition pitches."',
            style: Bp.sans(12),
          ),
        ],
      ),
    ),
    const SizedBox(height: SvSpace.s20),
    BpButton(
      'View Full Details',
      onPressed: () {
        Navigator.pop(sheet);
        bpOpen(context, const SessionDetail());
      },
    ),
    const SizedBox(height: SvSpace.s12),
    BpButton('Close', outlined: true, onPressed: () => Navigator.pop(sheet)),
  ],
);

/// Figma `Attendance / Week View` (`12516:86292`): Month/Week toggle,
/// week selector, 7 day cells, Week Summary, Classes This Week.
class AttendanceWeekView extends StatefulWidget {
  const AttendanceWeekView({super.key, this.tabRoot = false, this.today});

  final bool tabRoot;
  final DateTime? today;

  @override
  State<AttendanceWeekView> createState() => _AttendanceWeekViewState();
}

class _AttendanceWeekViewState extends State<AttendanceWeekView> {
  int _offset = 0;

  static const List<String> _wd = <String>[
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];
  static const List<String> _mon = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  @override
  Widget build(BuildContext context) {
    final AttendanceData? a = _att(context);
    final bool sample = a != null && _offset == 0;
    final List<(String, String, String)> days;
    final String label;
    if (sample) {
      days = a.week;
      label = a.weekLabel;
    } else {
      final DateTime base = a != null
          ? DateTime(2024, 7, 15)
          : _monday(widget.today ?? DateTime.now());
      final DateTime mon = base.add(Duration(days: 7 * _offset));
      final DateTime sun = mon.add(const Duration(days: 6));
      days = <(String, String, String)>[
        for (int i = 0; i < 7; i++)
          (_wd[i], '${mon.add(Duration(days: i)).day}', 'none'),
      ];
      label =
          '${_mon[mon.month - 1]} ${mon.day}–'
          '${sun.month == mon.month ? '' : '${_mon[sun.month - 1]} '}'
          '${sun.day}, ${sun.year}';
    }
    return BpPage(
      title: 'Attendance',
      back: !widget.tabRoot,
      gap: 16,
      trailing: a == null ? null : const AttendanceMenu(),
      children: <Widget>[
        _ViewToggle(
          // Week and month replace each other, so Back returns to Home.
          onMonth: () => Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(builder: (_) => const AttendanceOverview()),
          ),
        ),
        Row(
          children: <Widget>[
            Expanded(child: Text(label, style: Bp.serif(18))),
            _RoundIcon(
              LucideIcons.arrowLeft,
              'Previous week',
              () => setState(() => _offset--),
            ),
            const SizedBox(width: SvSpace.s8),
            _RoundIcon(
              LucideIcons.arrowRight,
              'Next week',
              () => setState(() => _offset++),
            ),
          ],
        ),
        Row(
          children: <Widget>[
            for (int i = 0; i < 7; i++) ...<Widget>[
              if (i > 0) const SizedBox(width: SvSpace.s4),
              Expanded(child: _WeekCell(days[i])),
            ],
          ],
        ),
        if (sample) ...<Widget>[
          BpTitledCard(
            title: 'Week Summary',
            children: <Widget>[
              Row(
                children: <Widget>[
                  for (final (String v, String l) in a.weekSummary)
                    _Figure(v, l, switch (l) {
                      'Present' => Bp.success,
                      'Late' => Bp.goldInk,
                      'Absent' => Bp.danger,
                      _ => Bp.ink,
                    }),
                ],
              ),
            ],
          ),
          BpTitledCard(
            title: 'Classes This Week',
            sand: true,
            gap: 8,
            children: <Widget>[
              for (final (String c, String d) in a.classesThisWeek)
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(c, style: Bp.sans(14, weight: Bp.semi)),
                    ),
                    Text(d, style: Bp.sans(12, color: Bp.muted)),
                  ],
                ),
            ],
          ),
        ] else
          BpTitledCard(
            title: 'Classes This Week',
            sand: true,
            children: <Widget>[
              Text(
                a == null
                    ? 'Your class days and times appear here once the '
                          'academy publishes schedules and assigns you to a '
                          'batch.'
                    : 'No records for this week.',
                style: Bp.sans(12, color: Bp.muted),
              ),
            ],
          ),
      ],
    );
  }

  static DateTime _monday(DateTime d) =>
      DateTime(d.year, d.month, d.day - (d.weekday - 1));
}

class _ViewToggle extends StatelessWidget {
  const _ViewToggle({required this.onMonth});
  final VoidCallback onMonth;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(SvSpace.s4),
    decoration: Bp.sandCard(12),
    child: Row(
      children: <Widget>[
        Expanded(
          child: Semantics(
            button: true,
            selected: false,
            child: InkWell(
              onTap: onMonth,
              borderRadius: BorderRadius.circular(SvRadius.md),
              child: SizedBox(
                height: 51,
                child: Center(
                  child: Text(
                    'Month',
                    style: Bp.sans(14, weight: Bp.medium, color: Bp.muted),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: SvSpace.s4),
        Expanded(
          child: Semantics(
            selected: true,
            child: Container(
              height: 51,
              decoration: BoxDecoration(
                color: Bp.white,
                borderRadius: BorderRadius.circular(SvRadius.md),
              ),
              alignment: Alignment.center,
              child: Text(
                'Week',
                style: Bp.sans(14, weight: Bp.bold, color: Bp.maroon),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _RoundIcon extends StatelessWidget {
  const _RoundIcon(this.icon, this.tooltip, this.onTap);
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: onTap,
    style: IconButton.styleFrom(
      backgroundColor: Bp.sand,
      minimumSize: const Size(40, 40),
    ),
    icon: Icon(icon, size: 16, color: Bp.maroon),
  );
}

class _WeekCell extends StatelessWidget {
  const _WeekCell(this.d);
  final (String, String, String) d;

  @override
  Widget build(BuildContext context) {
    final (String day, String date, String state) = d;
    final (Color fill, Widget? mark) = switch (state) {
      'present' => (
        Bp.success.withValues(alpha: 0.06),
        const Icon(LucideIcons.check, size: 16, color: Bp.success),
      ),
      'absent' => (
        Bp.holiday.withValues(alpha: 0.06),
        Text(
          '×',
          style: Bp.sans(14, weight: Bp.bold, color: Bp.danger),
        ),
      ),
      'holiday' => (Bp.sand, Text('-', style: Bp.sans(14, color: Bp.muted))),
      _ => (Bp.sand, null),
    };
    return Semantics(
      label: '$day $date${state == 'none' ? '' : ', $state'}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: SvSpace.s8),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(SvRadius.lg),
        ),
        child: Column(
          children: <Widget>[
            Text(
              day,
              style: Bp.sans(12, weight: Bp.semi, color: Bp.muted),
            ),
            const SizedBox(height: SvSpace.s8),
            Text(date, style: Bp.sans(16, weight: Bp.bold)),
            const SizedBox(height: SvSpace.s8),
            SizedBox(
              height: SvSpace.s24,
              child: Center(child: mark),
            ),
          ],
        ),
      ),
    );
  }
}

/// Figma `Attendance / History` (`12516:84903`) with `States / Filter
/// Sheet` (`12516:86226`).
class AttendanceHistory extends StatefulWidget {
  const AttendanceHistory({super.key});

  @override
  State<AttendanceHistory> createState() => _AttendanceHistoryState();
}

class _AttendanceHistoryState extends State<AttendanceHistory> {
  static const List<String> _f = <String>[
    'All',
    'Present',
    'Absent',
    'Late',
    'Excused',
  ];
  int _filter = 0;
  bool _oldestFirst = false;

  @override
  Widget build(BuildContext context) {
    final AttendanceData a = _att(context)!;
    List<SessionRecord> rows = <SessionRecord>[
      for (final SessionRecord r in a.log)
        if (_filter == 0 || r.status == _f[_filter]) r,
    ];
    if (_oldestFirst) rows = rows.reversed.toList();
    return BpPage(
      title: 'Attendance Log',
      gap: 16,
      trailing: IconButton(
        tooltip: 'Filter attendance',
        onPressed: () => _filterSheet(context),
        icon: const Icon(LucideIcons.listFilter, color: Bp.maroon),
      ),
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: BpChips(
                labels: _f,
                selected: _filter,
                onSelected: (int i) => setState(() => _filter = i),
              ),
            ),
            IconButton(
              tooltip: _oldestFirst ? 'Newest first' : 'Oldest first',
              onPressed: () => setState(() => _oldestFirst = !_oldestFirst),
              style: IconButton.styleFrom(
                backgroundColor: Bp.white,
                side: const BorderSide(color: Bp.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(SvRadius.md),
                ),
              ),
              icon: const Icon(
                LucideIcons.arrowUpDown,
                size: 16,
                color: Bp.maroon,
              ),
            ),
          ],
        ),
        for (final SessionRecord r in rows)
          BpCard(
            radius: 12,
            padding: 12,
            onTap: () => bpOpen(context, const DayDetail()),
            child: Row(
              children: <Widget>[
                Container(
                  width: 48,
                  height: 48,
                  decoration: Bp.sandCard(8),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Text(
                        r.month,
                        style: Bp.sans(12, weight: Bp.bold, color: Bp.muted),
                      ),
                      Text(r.day, style: Bp.serif(18)),
                    ],
                  ),
                ),
                const SizedBox(width: SvSpace.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(r.course, style: Bp.serif(16, color: Bp.ink)),
                      const SizedBox(height: SvSpace.s4),
                      Text(r.time, style: Bp.sans(12, color: Bp.muted)),
                    ],
                  ),
                ),
                BpBadge.status(r.status),
              ],
            ),
          ),
        Column(
          children: <Widget>[
            Text(a.logFooter, style: Bp.sans(12, color: Bp.muted)),
            const SizedBox(height: SvSpace.s8),
            OutlinedButton(
              onPressed: () => showSvToast(
                context,
                'Preview: all sample records are shown.',
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: Bp.maroon,
                side: const BorderSide(color: Bp.maroon),
                minimumSize: const Size(93, 40),
              ),
              child: Text(
                'Load More',
                style: Bp.sans(12, weight: Bp.bold, color: Bp.maroon),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _filterSheet(BuildContext context) => showBpSheet<void>(
    context,
    title: 'Filter Attendance',
    children: (BuildContext sheet) => <Widget>[
      Text(
        'DATE RANGE',
        style: Bp.sans(10, weight: Bp.bold, color: Bp.muted),
      ),
      const SizedBox(height: SvSpace.s8),
      const BpKeyValue('From:', '2024-07-01', size: 14),
      const SizedBox(height: SvSpace.s8),
      const BpKeyValue('To:', '2024-07-31', size: 14),
      const SizedBox(height: SvSpace.s16),
      Text(
        'COURSE',
        style: Bp.sans(10, weight: Bp.bold, color: Bp.muted),
      ),
      for (final String c in const <String>[
        'Carnatic Vocal — Grade 3',
        'Keyboard Practice',
        'Music Theory Basics',
      ])
        CheckboxListTile(
          value: true,
          onChanged: (_) {},
          activeColor: Bp.maroon,
          contentPadding: EdgeInsets.zero,
          title: Text(c, style: Bp.sans(14)),
        ),
      const SizedBox(height: SvSpace.s8),
      Text(
        'STATUS',
        style: Bp.sans(10, weight: Bp.bold, color: Bp.muted),
      ),
      const SizedBox(height: SvSpace.s8),
      StatefulBuilder(
        builder: (BuildContext c, StateSetter set) => BpChips(
          labels: _f.sublist(1),
          selected: _filter == 0 ? -1 : _filter - 1,
          onSelected: (int i) => set(() => _filter = i + 1),
        ),
      ),
      const SizedBox(height: SvSpace.s20),
      Row(
        children: <Widget>[
          Expanded(
            child: BpButton(
              'Reset',
              outlined: true,
              onPressed: () {
                setState(() => _filter = 0);
                Navigator.pop(sheet);
              },
            ),
          ),
          const SizedBox(width: SvSpace.s12),
          Expanded(
            child: BpButton(
              'Apply Filters',
              onPressed: () {
                setState(() {});
                Navigator.pop(sheet);
              },
            ),
          ),
        ],
      ),
    ],
  );
}

/// Figma `Attendance / Day Detail` (`12516:84760`).
class DayDetail extends StatelessWidget {
  const DayDetail({super.key});

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Attendance Detail',
    children: <Widget>[
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Session Record',
            style: Bp.sans(14, weight: Bp.semi, color: Bp.muted),
          ),
          const SizedBox(height: SvSpace.s4),
          Text('Monday, July 15, 2024', style: Bp.serif(24)),
        ],
      ),
      BpCard(
        radius: 20,
        padding: 20,
        onTap: () => bpOpen(context, const SessionDetail()),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text('Carnatic Vocal — Grade 3', style: Bp.serif(22)),
                ),
                const BpBadge(
                  'Present',
                  fill: Bp.success,
                  radius: 32,
                  size: 12,
                ),
              ],
            ),
            const SizedBox(height: SvSpace.s16),
            const Divider(height: 1, color: Bp.border),
            const SizedBox(height: SvSpace.s16),
            for (final (IconData i, String k, String v)
                in const <(IconData, String, String)>[
                  (LucideIcons.user, 'Teacher', 'Your Vocal teacher'),
                  (LucideIcons.clock, 'Time', '10:00 AM – 11:30 AM (1h 30m)'),
                  (LucideIcons.mapPin, 'Branch / Location', 'Jayanagar Branch'),
                  (LucideIcons.qrCode, 'Verification Method', 'QR Code Scan'),
                ]) ...<Widget>[
              _IconDetail(i, k, v),
              const SizedBox(height: SvSpace.s12),
            ],
          ],
        ),
      ),
      BpCard(
        padding: 20,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Teacher Remarks / Session Notes',
              style: Bp.serif(18, color: Bp.goldInk),
            ),
            const SizedBox(height: SvSpace.s12),
            Text(
              '"Practiced Shankarabharanam raga. Good improvement in gamakam. '
              'Focus on pitch stability in higher octaves."',
              style: Bp.sans(14),
            ),
          ],
        ),
      ),
      const _TipCard(
        icon: LucideIcons.flame,
        text: 'Attendance Streak: 15 days strong!',
      ),
    ],
  );
}

class _IconDetail extends StatelessWidget {
  const _IconDetail(this.icon, this.label, this.value);
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      Icon(icon, size: 18, color: Bp.maroon),
      const SizedBox(width: SvSpace.s12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              label,
              style: Bp.sans(12, weight: Bp.medium, color: Bp.muted),
            ),
            const SizedBox(height: SvSpace.s4),
            Text(value, style: Bp.sans(14, weight: Bp.semi)),
          ],
        ),
      ),
    ],
  );
}

/// `TipCard` / `StreakCard`: #FAF5EF fill, #E6DFD5 hairline.
class _TipCard extends StatelessWidget {
  const _TipCard({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(SvSpace.s16),
    decoration: BoxDecoration(
      color: Bp.tipFill,
      borderRadius: BorderRadius.circular(SvRadius.lg),
      border: Border.all(color: Bp.tipBorder),
    ),
    child: Row(
      children: <Widget>[
        Icon(icon, size: 20, color: Bp.goldInk),
        const SizedBox(width: SvSpace.s12),
        Expanded(
          child: Text(
            text,
            style: Bp.sans(14, weight: Bp.semi, color: Bp.maroon),
          ),
        ),
      ],
    ),
  );
}

/// Figma `Attendance / Session Detail` (`12516:86076`).
class SessionDetail extends StatelessWidget {
  const SessionDetail({super.key});

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Session Detail',
    children: <Widget>[
      BpCard(
        padding: 20,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text('Carnatic Vocal — Grade 3', style: Bp.serif(22)),
            const SizedBox(height: SvSpace.s16),
            Row(
              children: <Widget>[
                const CircleAvatar(
                  radius: 20,
                  backgroundColor: Bp.maroon,
                  child: Text(
                    'GL',
                    style: TextStyle(
                      color: Bp.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: SvSpace.s12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('Teacher', style: Bp.sans(12, color: Bp.muted)),
                    Text(
                      'Your Vocal teacher',
                      style: Bp.sans(14, weight: Bp.semi),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: SvSpace.s16),
            const _IconDetail(
              LucideIcons.calendar,
              'Date',
              'Monday, July 15, 2024',
            ),
            const SizedBox(height: SvSpace.s12),
            const _IconDetail(
              LucideIcons.clock,
              'Time & Duration',
              '10:00 AM – 11:30 AM (1h 30m)',
            ),
            const SizedBox(height: SvSpace.s12),
            const _IconDetail(
              LucideIcons.mapPin,
              'Location',
              'Jayanagar Branch — Room 3',
            ),
          ],
        ),
      ),
      const BpTitledCard(
        title: 'Session Content',
        gap: 8,
        children: <Widget>[
          Text('• Shankarabharanam raga — alapana practice'),
          Text('• Gamakam exercises (ascending pattern)'),
          Text('• Krithi: Vatapi Ganapathim'),
        ],
      ),
      BpCard(
        sand: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('Teacher Notes', style: Bp.serif(18, color: Bp.goldInk)),
            const SizedBox(height: SvSpace.s8),
            Text(
              '"Pitch stability has improved significantly. Focus on speed '
              'variations in the next class."',
              style: Bp.sans(14),
            ),
          ],
        ),
      ),
      const BpTitledCard(
        title: 'Homework / Practice',
        gap: 8,
        children: <Widget>[
          Text('1. Practice alapana for 20 minutes daily'),
          Text('2. Record and submit gamakam exercise by Friday'),
        ],
      ),
    ],
  );
}

/// Figma `Attendance / Analytics` (`12516:85092`).
class AttendanceAnalytics extends StatelessWidget {
  const AttendanceAnalytics({super.key});

  @override
  Widget build(BuildContext context) {
    final AttendanceData a = _att(context)!;
    return BpPage(
      title: 'Analytics',
      children: <Widget>[
        _RateCard(rate: a.rate, title: '${a.rating} Score', message: a.message),
        Row(
          children: <Widget>[
            Expanded(
              child: _StreakTile('Current Streak', a.currentStreak, Bp.maroon),
            ),
            const SizedBox(width: SvSpace.s12),
            Expanded(
              child: _StreakTile('Longest Streak', a.longestStreak, Bp.goldInk),
            ),
          ],
        ),
        BpTitledCard(
          title: 'Monthly Attendance Trend',
          titleSize: 16,
          sand: true,
          children: <Widget>[
            for (int i = 0; i < a.monthly.length; i++)
              Row(
                children: <Widget>[
                  SizedBox(
                    width: SvSpace.s32,
                    child: Text(
                      a.monthly[i].$1,
                      style: Bp.sans(12, weight: Bp.semi, color: Bp.muted),
                    ),
                  ),
                  const SizedBox(width: SvSpace.s8),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(SvRadius.sm),
                      child: LinearProgressIndicator(
                        value: a.monthly[i].$2 / 100,
                        minHeight: 10,
                        backgroundColor: Bp.white,
                        color: i == a.monthly.length - 1
                            ? Bp.maroon
                            : Bp.chevron,
                      ),
                    ),
                  ),
                  const SizedBox(width: SvSpace.s8),
                  Text(
                    '${a.monthly[i].$2}%',
                    style: Bp.sans(12, weight: Bp.bold),
                  ),
                ],
              ),
          ],
        ),
        const BpSectionTitle('Course-wise Attendance'),
        for (final (String c, int v) in a.courses)
          BpCard(
            radius: 12,
            padding: 12,
            onTap: () => bpOpen(context, CourseAttendance(course: c, rate: v)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(c, style: Bp.sans(14, weight: Bp.semi)),
                    ),
                    Text(
                      '$v%',
                      style: Bp.sans(14, weight: Bp.bold, color: Bp.maroon),
                    ),
                  ],
                ),
                const SizedBox(height: SvSpace.s8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(SvRadius.sm),
                  child: LinearProgressIndicator(
                    value: v / 100,
                    minHeight: 6,
                    backgroundColor: Bp.sand,
                    color: Bp.gold,
                  ),
                ),
              ],
            ),
          ),
        _TipCard(icon: LucideIcons.lightbulb, text: a.analyticsTip),
      ],
    );
  }
}

class _StreakTile extends StatelessWidget {
  const _StreakTile(this.label, this.value, this.color);
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => BpCard(
    radius: 12,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: Bp.sans(12, weight: Bp.semi, color: Bp.muted),
        ),
        const SizedBox(height: SvSpace.s8),
        Text(value, style: Bp.serif(22, color: color)),
      ],
    ),
  );
}

/// Figma `Attendance / Course Detail` (`12516:87710`).
class CourseAttendance extends StatelessWidget {
  const CourseAttendance({super.key, required this.course, required this.rate});

  final String course;
  final int rate;

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Course Attendance',
    children: <Widget>[
      Container(
        padding: const EdgeInsets.all(SvSpace.s20),
        decoration: BoxDecoration(
          color: Bp.maroon,
          borderRadius: BorderRadius.circular(SvRadius.xl),
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(course, style: Bp.serif(20, color: Bp.white)),
                  const SizedBox(height: SvSpace.s4),
                  Text(
                    'Your Vocal teacher',
                    style: Bp.sans(12, color: Bp.white),
                  ),
                ],
              ),
            ),
            Column(
              children: <Widget>[
                Text('$rate%', style: Bp.serif(28, color: Bp.white)),
                Text(
                  'PRESENT',
                  style: Bp.sans(10, weight: Bp.bold, color: Bp.gold),
                ),
              ],
            ),
          ],
        ),
      ),
      GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 2.2,
        children: <Widget>[
          for (final (String k, String v) in const <(String, String)>[
            ('CLASSES TAKEN', '45 / 48'),
            ('ABSENT SESSIONS', '2'),
            ('LATE ARRIVALS', '1'),
            ('REMAINING', '3'),
          ])
            BpCard(
              radius: 12,
              padding: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    k,
                    style: Bp.sans(10, weight: Bp.bold, color: Bp.muted),
                  ),
                  const SizedBox(height: SvSpace.s4),
                  Text(v, style: Bp.serif(20)),
                ],
              ),
            ),
        ],
      ),
      BpTitledCard(
        title: 'Monthly Breakdown',
        sand: true,
        children: <Widget>[
          _TrendBars(
            trend: const <(String, int)>[
              ('Feb', 88),
              ('Mar', 90),
              ('Apr', 92),
              ('May', 89),
              ('Jun', 95),
              ('Jul', 94),
            ],
          ),
        ],
      ),
      const BpSectionTitle('Recent Sessions'),
      for (final (String d, String t, String s)
          in const <(String, String, String)>[
            ('Mon, Jul 15', '10:00 AM', 'Present'),
            ('Thu, Jul 11', '10:00 AM', 'Present'),
            ('Mon, Jul 08', '10:00 AM', 'Late'),
            ('Thu, Jul 04', '10:00 AM', 'Absent'),
          ])
        BpCard(
          radius: 12,
          padding: 12,
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(d, style: Bp.sans(14, weight: Bp.semi)),
              ),
              Text(t, style: Bp.sans(12, color: Bp.muted)),
              const SizedBox(width: SvSpace.s12),
              BpBadge.status(s),
            ],
          ),
        ),
    ],
  );
}

/// Figma `Attendance / Leave Request` (`12516:85271`).
class LeaveRequest extends StatefulWidget {
  const LeaveRequest({super.key});

  @override
  State<LeaveRequest> createState() => _LeaveRequestState();
}

class _LeaveRequestState extends State<LeaveRequest> {
  DateTime _date = DateTime(2024, 7, 25);
  String _reason = 'Medical / Sickness';
  bool _attached = false;
  final TextEditingController _notes = TextEditingController(
    text:
        'Have a severe cold and throat infection. Advised bed rest by '
        'doctor. Will practice at home once recovered.',
  );

  static const List<String> _months = <String>[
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

  String get _dateLabel =>
      '${_months[_date.month - 1]} ${_date.day}, ${_date.year}';

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Request Leave',
    children: <Widget>[
      Text(
        'Please submit your leave requests at least 24 hours prior to class '
        'scheduling. All requests go through verification.',
        style: Bp.sans(14, color: Bp.muted),
      ),
      BpSelectField(
        label: 'Select Date',
        value: _dateLabel,
        icon: LucideIcons.calendar,
        onTap: () async {
          final DateTime? d = await showDatePicker(
            context: context,
            initialDate: _date,
            firstDate: DateTime(2024),
            lastDate: DateTime(2030),
          );
          if (d != null) setState(() => _date = d);
        },
      ),
      BpSelectField(
        label: 'Reason for Leave',
        value: _reason,
        onTap: () => showBpSheet<void>(
          context,
          title: 'Reason for Leave',
          children: (BuildContext sheet) => <Widget>[
            for (final String r in const <String>[
              'Medical / Sickness',
              'Family Event / Festival',
              'School Exam Prep',
              'Travel / Out of station',
            ]) ...<Widget>[
              BpOptionCard(
                title: r,
                selected: r == _reason,
                onTap: () {
                  setState(() => _reason = r);
                  Navigator.pop(sheet);
                },
              ),
              const SizedBox(height: SvSpace.s12),
            ],
          ],
        ),
      ),
      BpTextField(label: 'Additional Notes', controller: _notes, maxLines: 4),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'Attach Document (Optional)',
            style: Bp.sans(12, weight: Bp.bold, color: Bp.maroon),
          ),
          const SizedBox(height: SvSpace.s8),
          BpCard(
            radius: 12,
            padding: 20,
            onTap: () => bpAct(
              context,
              action: 'Attaching a document',
              simulate: () => setState(() => _attached = !_attached),
            ),
            child: Column(
              children: <Widget>[
                Icon(
                  _attached ? LucideIcons.fileCheck : LucideIcons.fileText,
                  size: 24,
                  color: Bp.maroon,
                ),
                const SizedBox(height: SvSpace.s8),
                Text(
                  _attached
                      ? 'medical_certificate.pdf (preview)'
                      : 'Upload Medical Certificate',
                  style: Bp.sans(14, weight: Bp.semi, color: Bp.maroon),
                ),
                const SizedBox(height: SvSpace.s4),
                Text(
                  'PDF, JPG or PNG up to 5MB',
                  style: Bp.sans(10, color: Bp.muted),
                ),
              ],
            ),
          ),
        ],
      ),
      BpButton(
        'Submit Request',
        onPressed: () => bpAct(
          context,
          action: 'Requesting leave',
          simulate: () => Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) =>
                  LeaveConfirmation(date: _dateLabel, reason: _reason),
            ),
          ),
        ),
      ),
    ],
  );
}

/// Figma `Attendance / Leave Confirmation` (`12516:85402`).
class LeaveConfirmation extends StatelessWidget {
  const LeaveConfirmation({
    super.key,
    required this.date,
    required this.reason,
  });

  final String date;
  final String reason;

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Request Leave',
    children: <Widget>[
      BpResultView(
        success: true,
        title: 'Request Submitted',
        message:
            'Your leave request has been submitted for review. You will be '
            'notified once a decision has been approved by your teacher.',
        detailsTitle: 'Summary Details',
        details: <(String, String)>[
          ('Date requested', date),
          ('Reason', reason),
          ('Status', 'Pending'),
        ],
        primary: 'Back to Attendance',
        onPrimary: () => Navigator.of(context).maybePop(),
        secondary: 'View Request History',
        onSecondary: () => Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(builder: (_) => const LeaveHistory()),
        ),
      ),
    ],
  );
}

/// Figma `Attendance / Leave History` (`12516:85528`) with `Dialog —
/// Cancel Leave` (`12516:87353`).
class LeaveHistory extends StatefulWidget {
  const LeaveHistory({super.key});

  @override
  State<LeaveHistory> createState() => _LeaveHistoryState();
}

class _LeaveHistoryState extends State<LeaveHistory> {
  static const List<String> _f = <String>[
    'All',
    'Pending',
    'Approved',
    'Rejected',
  ];
  int _filter = 0;
  final Set<String> _cancelled = <String>{};

  @override
  Widget build(BuildContext context) {
    final List<LeaveRecord> all = <LeaveRecord>[
      for (final LeaveRecord l
          in _att(context)?.leaves ?? const <LeaveRecord>[])
        if (!_cancelled.contains(l.date)) l,
    ];
    return BpPage(
      title: 'Leave History',
      gap: 12,
      children: <Widget>[
        BpChips(
          labels: _f,
          selected: _filter,
          onSelected: (int i) => setState(() => _filter = i),
        ),
        for (final LeaveRecord l in all)
          if (_filter == 0 || l.status == _f[_filter])
            BpCard(
              radius: 12,
              onTap: l.status == 'Pending' ? () => _cancel(l) : null,
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(l.date, style: Bp.sans(14, weight: Bp.bold)),
                        const SizedBox(height: SvSpace.s4),
                        Text(l.reason, style: Bp.sans(12, color: Bp.muted)),
                      ],
                    ),
                  ),
                  BpBadge.status(l.status),
                ],
              ),
            ),
        Text(
          'No more archived requests found.',
          textAlign: TextAlign.center,
          style: Bp.sans(12, color: Bp.muted),
        ),
      ],
    );
  }

  Future<void> _cancel(LeaveRecord l) async {
    final bool ok = await showBpDialog(
      context,
      icon: LucideIcons.calendarX,
      danger: true,
      title: 'Cancel Leave Request?',
      message:
          'Are you sure you want to cancel your leave request for '
          '${l.date}? This action cannot be undone.',
      confirm: 'Cancel Leave',
      cancel: 'Keep Request',
    );
    if (ok && mounted) {
      await bpAct(
        context,
        action: 'Cancelling a leave request',
        simulate: () => setState(() => _cancelled.add(l.date)),
      );
    }
  }
}

/// Figma `Attendance / Policy` (`12516:86508`). The policy text is the
/// blueprint's sample and is shown only with synthetic data.
class AttendancePolicy extends StatelessWidget {
  const AttendancePolicy({super.key});

  @override
  Widget build(BuildContext context) {
    if (!StudentScope.of(context).data.synthetic) {
      return const BpPage(
        title: 'Attendance Policy',
        children: <Widget>[
          BpEmpty(
            icon: LucideIcons.fileText,
            title: 'Policy not published yet',
            message: 'The academy has not published its attendance policy in the app yet.',
          ),
        ],
      );
    }
    return BpPage(
      title: 'Attendance Policy',
      gap: 16,
      children: <Widget>[
        for (final (String h, List<String> body)
            in const <(String, List<String>)>[
              (
                '1. Minimum Requirement',
                <String>[
                  'Students must maintain a minimum of 75% attendance across all enrolled courses.',
                ],
              ),
              (
                '2. Marking Attendance',
                <String>[
                  'Attendance is marked via QR code scan at the beginning of each class. Students arriving more than 10 minutes late will be marked as Late.',
                ],
              ),
              (
                '3. Leave Policy',
                <String>[
                  'Leave requests must be submitted at least 24 hours in advance. Medical emergencies may be submitted retroactively with documentation.',
                ],
              ),
              (
                '4. Consequences',
                <String>[
                  '• Below 75%: Warning notification sent to student and parent.',
                  '• Below 60%: Course enrollment may be suspended.',
                  '• 3 consecutive absences: Teacher consultation required.',
                ],
              ),
              (
                '5. Appeals',
                <String>[
                  'Students may appeal attendance records within 7 days of the marked session through the support center.',
                ],
              ),
            ])
          BpTitledCard(
            title: h,
            titleSize: 16,
            gap: 8,
            children: <Widget>[
              for (final String b in body) Text(b, style: Bp.sans(14)),
            ],
          ),
      ],
    );
  }
}

/// Figma `Attendance / Empty State` (`12516:86638`).
class AttendanceEmpty extends StatelessWidget {
  const AttendanceEmpty({super.key, this.tabRoot = false});

  final bool tabRoot;

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Attendance',
    back: !tabRoot,
    children: <Widget>[
      BpEmpty(
        icon: LucideIcons.calendarX,
        title: 'No Attendance Records Yet',
        message:
            'Your attendance will appear here once classes begin. Check your '
            'schedule for upcoming classes.',
        primary: 'View Schedule',
        onPrimary: () => Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(builder: (_) => const AttendanceWeekView()),
        ),
        link: 'Learn about attendance policy',
        onLink: () => bpOpen(context, const AttendancePolicy()),
      ),
    ],
  );
}
