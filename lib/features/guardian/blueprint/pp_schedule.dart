import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';

import '../../discover/discover_routes.dart';
import '../../student/blueprint/bp_kit.dart';
import '../../teacher/blueprint/tp_kit.dart';
import 'parent_data.dart';
import 'pp_comms.dart';
import 'pp_home.dart';
import 'pp_learning.dart';
import 'pp_shell.dart';

const Color _cream = Color(0xFFFFF9E8);
const Color _absentFill = Color(0xFFFCE8E8);

/// Figma `Attendance / Dialog — Request Leave` (`12590:78531`), then the
/// `Leave Request Submitted` success state. Preview only: the academy's
/// leave policy is not approved, so real accounts are told why.
Future<void> requestLeave(BuildContext context) => ppAct(
  context,
  action: 'Requesting leave',
  reason: 'It opens once the academy approves its leave process.',
  simulate: () => showDialog<void>(
    context: context,
    builder: (BuildContext ctx) => const _LeaveDialog(),
  ),
);

class _LeaveDialog extends StatefulWidget {
  const _LeaveDialog();

  @override
  State<_LeaveDialog> createState() => _LeaveDialogState();
}

class _LeaveDialogState extends State<_LeaveDialog> {
  static const List<String> _reasons = <String>[
    'Medical',
    'Family Event',
    'Travel',
    'Personal',
    'Other',
  ];
  int? _reason;
  DateTime? _date;
  bool _tried = false;

  Future<void> _pick() async {
    final DateTime now = DateTime.now();
    final DateTime? d = await showDatePicker(
      context: context,
      firstDate: now,
      lastDate: now.add(const Duration(days: 90)),
      initialDate: now.add(const Duration(days: 1)),
    );
    if (d != null) setState(() => _date = d);
  }

  @override
  Widget build(BuildContext context) {
    final DateTime? d = _date;
    final bool valid = d != null && _reason != null;
    return Dialog(
      backgroundColor: Bp.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: SvSpace.s24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(SvRadius.xl),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(SvSpace.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text('Request Leave', style: Bp.serif(22)),
            const SizedBox(height: 6),
            Text(
              'Submit a leave request for an upcoming class. Your teacher will '
              'be notified immediately.',
              style: Bp.sans(13, color: Bp.muted),
            ),
            const PpCaps('DATE', top: 16),
            OutlinedButton.icon(
              onPressed: _pick,
              icon: const Icon(LucideIcons.calendar, size: 16),
              label: Text(
                d == null
                    ? 'Select date'
                    : MaterialLocalizations.of(context).formatMediumDate(d),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: Bp.maroon,
                minimumSize: const Size.fromHeight(48),
              ),
            ),
            const PpCaps('REASON', top: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (int i = 0; i < _reasons.length; i++)
                  ChoiceChip(
                    label: Text(_reasons[i]),
                    selected: _reason == i,
                    onSelected: (_) => setState(() => _reason = i),
                    selectedColor: Bp.maroon,
                    labelStyle: Bp.sans(
                      12,
                      color: _reason == i ? Bp.white : Bp.ink,
                    ),
                  ),
              ],
            ),
            const PpCaps('ADDITIONAL NOTES', top: 16),
            const TextField(
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Add a note for your teacher...',
                border: OutlineInputBorder(),
              ),
            ),
            if (_tried && !valid) ...<Widget>[
              const SizedBox(height: SvSpace.s8),
              Text(
                'Choose a date and a reason.',
                style: Bp.sans(12, color: Bp.danger),
              ),
            ],
            const SizedBox(height: SvSpace.s20),
            Row(
              children: <Widget>[
                Expanded(
                  child: BpButton(
                    'Cancel',
                    outlined: true,
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                const SizedBox(width: SvSpace.s12),
                Expanded(
                  child: BpButton(
                    'Submit Request',
                    onPressed: () {
                      if (!valid) return setState(() => _tried = true);
                      Navigator.pop(context);
                      ppOpen(
                        context,
                        _LeaveSubmitted(
                          date: MaterialLocalizations.of(context)
                              .formatMediumDate(d),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// `States / Success States` › Leave Request Submitted (`12578:20908`).
class _LeaveSubmitted extends StatelessWidget {
  const _LeaveSubmitted({required this.date});

  final String date;

  @override
  Widget build(BuildContext context) => TpPage(
    back: true,
    children: <Widget>[
      TpSuccess(
        title: 'Leave Request Submitted',
        message:
            'Your leave request for $date has been sent to your Vocal teacher for '
            'approval.',
        eyebrow: 'Preview',
        heading: 'Nothing was sent',
        lines: const <String>[
          'This is the preview flow; no request reached the academy.',
        ],
        primary: 'View Leave Status',
        onPrimary: () => Navigator.pop(context),
      ),
    ],
  );
}

/// Figma `Communication / Dialog — Contact Teacher` (`12584:78025`).
Future<void> contactTeacher(BuildContext context) {
  final ParentSample? s = ParentScope.of(context).sample;
  return showBpSheet<void>(
    context,
    title: 'Contact Teacher',
    children: (BuildContext sheet) => <Widget>[
      Text(
        'Choose how to reach ${s?.teacherName ?? 'the teacher'}',
        style: Bp.sans(13, color: Bp.muted),
      ),
      BpSheetAction(
        icon: LucideIcons.messageCircle,
        label: 'In-App Message',
        onTap: () {
          Navigator.pop(sheet);
          s == null
              ? ppUnavailable(context, 'Messaging a teacher')
              : ppOpen(context, const MessageDetail());
        },
      ),
      BpSheetAction(
        icon: LucideIcons.calendarPlus,
        label: 'Schedule PTM',
        onTap: () {
          Navigator.pop(sheet);
          ppUnavailable(
            context,
            'Booking a parent-teacher meeting',
            'Meeting slots open once the academy sets them up.',
          );
        },
      ),
      BpSheetAction(
        icon: LucideIcons.mail,
        label: 'Email via Academy',
        onTap: () {
          Navigator.pop(sheet);
          ppUnavailable(context, 'Email through the academy');
        },
      ),
    ],
  );
}

/// Figma `Attendance / Attendance` (`12578:20179`), the Schedule tab.
class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  int _period = 1;

  @override
  Widget build(BuildContext context) {
    final ParentScope scope = ParentScope.of(context);
    final ParentSample? s = scope.sample;
    return TpPage(
      back: true, // opened from the child profile (D85)
      children: <Widget>[
        Semantics(header: true, child: Text('Attendance', style: Bp.serif(32))),
        if (s == null) ...<Widget>[
          const TpEmpty(
            icon: LucideIcons.calendarCheck,
            title: 'No Attendance Records',
            message:
                "Attendance data will appear once your child's classes begin.",
          ),
          const SizedBox(height: SvSpace.s16),
          PpTile(
            title: 'View Events',
            body: 'Upcoming performances',
            fill: Bp.sand,
            onTap: () => ppOpen(context, const ParentEvents()),
          ),
        ] else
          ..._sample(context, s, scope.current!),
      ],
    );
  }

  List<Widget> _sample(
    BuildContext context,
    ParentSample s,
    ParentChild child,
  ) => <Widget>[
    const SizedBox(height: SvSpace.s16),
    BpChips(
      labels: const <String>['Weekly', 'Monthly', 'Quarterly', 'Academic Year'],
      selected: _period,
      onSelected: (int i) => setState(() => _period = i),
    ),
    PpCard(
      fill: Bp.white,
      title: 'Attendance Summary',
      trailing: const TpPill('94% ATTENDANCE', color: Bp.goldInk, fill: _cream),
      children: <Widget>[
        Row(
          children: <Widget>[
            const PpCircle('94%'),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    '15 Present • 1 Absent',
                    style: Bp.sans(13, weight: Bp.semi),
                  ),
                  const SizedBox(height: SvSpace.s4),
                  Text(
                    'Improved 3% from last month • Consistently Active',
                    style: Bp.sans(11, color: Bp.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    ),
    const SizedBox(height: SvSpace.s16),
    PpGrid(<Widget>[
      for (final (String k, String v, String sub) in s.attendanceStats)
        PpStat(v, k, sub: sub),
    ], columns: 3),
    PpCard(
      fill: Bp.white,
      title: 'October 2024',
      children: <Widget>[_Calendar(s.october)],
    ),
    PpCard(
      fill: _cream,
      children: <Widget>[
        Text(
          '💡 ${child.firstName} has excellent attendance records on Saturday '
          'slots. Perfect continuity is helping her pitch memory!',
          style: Bp.sans(12),
        ),
      ],
    ),
    TpSection(
      'Recent Classes',
      action: 'VIEW ALL',
      onAction: () => ppUnavailable(context, 'The full class history'),
    ),
    for (final (String time, String who, bool present) in s.recentClasses)
      PpTile(
        title: time,
        body: who,
        fill: present ? Bp.sand : _absentFill,
        meta: TpPill(
          present ? 'Present' : 'Absent',
          color: present ? Bp.success : Bp.danger,
          fill: present ? Bp.successFill : Bp.white,
        ),
      ),
    PpCard(
      title: 'Monthly Trends',
      children: <Widget>[
        PpBars(
          <double>[for (final (_, double v) in s.trends) v],
          <String>[for (final (String m, _) in s.trends) m],
          top: <String>[
            for (final (_, double v) in s.trends)
              v > 0 ? '${(v * 100).round()}%' : '',
          ],
          highlight: 3,
          height: 80,
        ),
        const SizedBox(height: 10),
        Text(
          '+2% improvement this month. ${child.firstName} is on an upward '
          'trend!',
          style: Bp.sans(11, color: Bp.muted),
        ),
      ],
    ),
    PpCard(
      fill: Bp.white,
      title: 'Missed Classes',
      trailing: Text('1 this month', style: Bp.sans(11, color: Bp.muted)),
      children: <Widget>[
        PpTile(
          title: 'Oct 18, Friday 4:30 PM',
          body:
              'your Vocal teacher - Raga Yaman Practice\nMakeup class eligible - Oct '
              '20, Sat 11:00 AM',
          fill: _absentFill,
          meta: const TpPill('Medical', color: Bp.danger, fill: Bp.white),
        ),
      ],
    ),
    PpCard(
      fill: _cream,
      title: 'Leave Records',
      trailing: PpLink('Request Leave', onTap: () => requestLeave(context)),
      children: <Widget>[
        for (final (String d, String why, String st) in s.leaves)
          PpTile(
            title: d,
            body: why,
            meta: TpPill(
              st,
              color: st == 'Approved' ? Bp.success : Bp.late,
              fill: st == 'Approved' ? Bp.successFill : Bp.lateFill,
            ),
          ),
      ],
    ),
    const TpSection('Attendance Insights'),
    for (int i = 0; i < s.attendanceInsights.length; i++)
      PpTile(
        title: s.attendanceInsights[i].$1,
        body: s.attendanceInsights[i].$2,
        fill: i.isEven ? _cream : Bp.sand,
      ),
    PpCard(
      title: 'Attendance vs Progress',
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(width: 10, height: 10, color: Bp.maroon),
            Text(' Attendance   ', style: Bp.sans(10)),
            Container(width: 10, height: 10, color: Bp.gold),
            Text(' Progress', style: Bp.sans(10)),
          ],
        ),
        const SizedBox(height: 10),
        Semantics(
          label: 'Attendance and progress rose together from July to October',
          excludeSemantics: true,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              for (final (String m, double a, double p)
                  in const <(String, double, double)>[
                    ('Jul', 0.88, 0.6),
                    ('Aug', 0.92, 0.66),
                    ('Sep', 0.9, 0.7),
                    ('Oct', 0.94, 0.75),
                  ])
                Expanded(
                  child: Column(
                    children: <Widget>[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: <Widget>[
                          Container(
                            width: 14,
                            height: 70 * a,
                            color: Bp.maroon,
                          ),
                          const SizedBox(width: SvSpace.s4),
                          Container(width: 14, height: 70 * p, color: Bp.gold),
                        ],
                      ),
                      const SizedBox(height: SvSpace.s4),
                      Text(m, style: Bp.sans(10, color: Bp.muted)),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: SvSpace.s8),
        Text(
          'Higher attendance correlates with faster skill acquisition',
          style: Bp.sans(11, color: Bp.muted),
        ),
      ],
    ),
    const TpSection('Quick Actions'),
    PpGrid(<Widget>[
      PpTile(
        title: 'Learning Progress',
        body: 'View learning metrics',
        onTap: () => ppGo(context, ParentShell.progress),
      ),
      PpTile(
        title: 'Practice (Riyaz)',
        body: 'Track daily practice',
        onTap: () => ppOpen(context, const PracticeOverview()),
      ),
      PpTile(
        title: 'Schedule',
        body: 'View upcoming classes',
        onTap: () => ppOpen(context, const TodayClassDetail()),
      ),
      PpTile(
        title: 'Request Leave',
        body: 'Submit leave request',
        onTap: () => requestLeave(context),
      ),
      PpTile(
        title: 'Contact Teacher',
        body: 'Message ${s.teacherShort}',
        onTap: () => contactTeacher(context),
      ),
      PpTile(
        title: 'View Events',
        body: 'Upcoming performances',
        onTap: () => ppOpen(context, const ParentEvents()),
      ),
    ]),
  ];
}

class _Calendar extends StatelessWidget {
  const _Calendar(this.days);

  final List<String> days;

  @override
  Widget build(BuildContext context) => Semantics(
    label:
        'October 2024: present on most days, absent on the 18th, leave on '
        'the 24th',
    excludeSemantics: true,
    child: Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            for (final String d in const <String>[
              'M',
              'T',
              'W',
              'T',
              'F',
              'S',
              'S',
            ])
              Expanded(
                child: Center(
                  child: Text(d, style: Bp.sans(11, color: Bp.muted)),
                ),
              ),
          ],
        ),
        const SizedBox(height: SvSpace.s8),
        for (int r = 0; r < days.length; r += 7)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: <Widget>[
                for (int i = r; i < r + 7; i++)
                  Expanded(
                    child: Center(
                      child: i >= days.length
                          ? const SizedBox(height: 34)
                          : _day(i == 0 ? 30 : i, days[i]),
                    ),
                  ),
              ],
            ),
          ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 12,
          children: <Widget>[
            for (final (String l, Color c) in const <(String, Color)>[
              ('Present', Bp.maroon),
              ('Absent', Color(0xFFB42828)),
              ('Leave', Bp.gold),
              ('Holiday', Color(0xFFBDB5AA)),
            ])
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(Icons.circle, size: 8, color: c),
                  Text(' $l', style: Bp.sans(10, color: Bp.muted)),
                ],
              ),
          ],
        ),
      ],
    ),
  );

  Widget _day(int n, String kind) {
    final (Color fill, Color text, Color? ring) = switch (kind) {
      'p' => (Bp.maroon, Bp.white, null),
      'a' => (_absentFill, Bp.maroon, null),
      'l' => (Colors.transparent, Bp.goldInk, null),
      't' => (Colors.transparent, Bp.maroon, Bp.gold),
      'o' => (Bp.white, Bp.maroon, Bp.maroon),
      _ => (Colors.transparent, Bp.muted, null),
    };
    final Color? r = ring;
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: fill,
        shape: BoxShape.circle,
        border: r == null ? null : Border.all(color: r, width: 1.5),
      ),
      alignment: Alignment.center,
      child: Text(
        '$n',
        style: Bp.sans(12, weight: Bp.semi, color: text),
      ),
    );
  }
}

/// Figma `Events / Events` (`12578:20341`). Registration stays closed in
/// every build (owner decision: no event-registration success).
class ParentEvents extends StatefulWidget {
  const ParentEvents({super.key});

  @override
  State<ParentEvents> createState() => _ParentEventsState();
}

class _ParentEventsState extends State<ParentEvents> {
  int _chip = 0;

  @override
  Widget build(BuildContext context) {
    final ParentSample? s = ParentScope.of(context).sample;
    const String registration =
        'Event registration opens once the academy confirms its events.';
    if (s == null) {
      return TpPage(
        back: true,
        children: <Widget>[
          const TpHeader(title: 'Events & Sabhas'),
          TpEmpty(
            icon: LucideIcons.calendar,
            title: 'No Events',
            message:
                'There are no upcoming events. Check back for recitals, '
                'workshops, and sabhas.',
            primary: 'Browse Past Events',
            onPrimary: () => DiscoverRoutes.community(context),
          ),
        ],
      );
    }
    final bool all = _chip == 0;
    return TpPage(
      back: true,
      children: <Widget>[
        const TpHeader(title: 'Events & Sabhas'),
        const SizedBox(height: SvSpace.s16),
        BpChips(
          labels: const <String>[
            'All',
            'Sabhas',
            'Workshops',
            'Performances',
            'PTM',
          ],
          selected: _chip,
          onSelected: (int i) => setState(() => _chip = i),
        ),
        if (all || _chip == 1)
          PpCard(
            fill: Bp.maroon,
            children: <Widget>[
              Text(
                'FEATURED EVENT',
                style: Bp.sans(
                  10,
                  weight: Bp.bold,
                  color: Bp.gold,
                  spacing: 1.2,
                ),
              ),
              const SizedBox(height: SvSpace.s8),
              Text(
                'Annual SaMaVeDa Sabha 2024',
                style: Bp.serif(24, color: Bp.white),
              ),
              const SizedBox(height: SvSpace.s4),
              Text(
                'December 15 • Chowdiah Memorial Hall',
                style: Bp.sans(12, color: Bp.sand),
              ),
            ],
          ),
        if (all || _chip == 4) ...<Widget>[
          const TpSection('Upcoming Schedule'),
          for (final (String m, String d, String t, String b)
              in s.eventSchedule)
            if (all || t.contains('Parent'))
              PpTile(title: t, body: b, fill: Bp.sand, leading: PpDate(d, m)),
        ],
        if (all || _chip == 1 || _chip == 3) ...<Widget>[
          const TpSection('Your Registered Events'),
          for (final (String m, String d, String t, String b, String st)
              in s.registered)
            PpTile(
              title: t,
              body: b,
              fill: Bp.sand,
              leading: PpDate(d, m),
              meta: TpPill(st, color: Bp.success, fill: Bp.successFill),
            ),
        ],
        if (all || _chip == 2) ...<Widget>[
          const TpSection('Workshops & Masterclasses'),
          for (final (String k, String t, String who, String time, String seats)
              in s.workshops)
            PpCard(
              fill: Bp.white,
              children: <Widget>[
                TpEyebrow(k),
                const SizedBox(height: 6),
                Text(t, style: Bp.serif(20)),
                Text(who, style: Bp.sans(12, color: Bp.muted)),
                const SizedBox(height: 6),
                Text(time, style: Bp.sans(12, weight: Bp.medium)),
                Text(seats, style: Bp.sans(11, color: Bp.late)),
                const SizedBox(height: SvSpace.s12),
                BpButton(
                  'Register Now',
                  onPressed: () => ppUnavailable(
                    context,
                    'Event registration',
                    registration,
                  ),
                ),
              ],
            ),
        ],
        if (all) ...<Widget>[
          const TpSection('Completed Events'),
          for (final (String m, String d, String t, String b, String link)
              in s.pastEvents)
            PpTile(
              title: t,
              body: b,
              fill: Bp.sand,
              leading: PpDate(d, m),
              meta: TextButton(
                onPressed: () => ppUnavailable(context, 'Event $link'.trim()),
                child: Text(
                  link,
                  style: Bp.sans(12, weight: Bp.bold, color: Bp.maroon),
                ),
              ),
            ),
          PpLink(
            'View All Past Events ›',
            onTap: () => DiscoverRoutes.community(context),
          ),
        ],
      ],
    );
  }
}
