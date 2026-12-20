import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';
import '../../branches/data/branch_stitch.dart';
import '../../branches/presentation/branches_screen.dart' show callAcademy;
import '../../student/blueprint/bp_kit.dart';
import 'parent_data.dart';
import 'pp_home.dart' show ParentScopeSample;
import 'pp_shell.dart';

/// Google Stitch parent batch A: schedule, class details, class history,
/// schedule updates, attendance, learning progress and riyaz. Sample content
/// shows only on the owner's preview data; real accounts get the real
/// family screens or honest empty states.

/// Sample content shows for the first preview child only (pp_home rule).
bool parentHasSample(BuildContext context) =>
    ParentScope.of(context).sample != null;

/// Address of a branch from the Stitch branch list, if known.
String? parentBranchAddress(String branch) => BranchStitchContent.all
    .where((BranchStitch b) => b.name.startsWith(branch))
    .firstOrNull
    ?.address;

/// "Parent Space" eyebrow, the child being viewed with Switch, and the
/// illustrative-preview banner on sample data.
class ParentViewing extends StatelessWidget {
  const ParentViewing({super.key, required this.page});

  /// Re-opened after switching child, so it shows the new child.
  final Widget page;

  @override
  Widget build(BuildContext context) {
    final ParentScope scope = ParentScope.of(context);
    final SvColors c = SvColors.of(context);
    final ParentChild? cur = scope.current;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text('Parent Space', style: SvType.label.copyWith(color: c.gold700)),
        if (cur != null) ...<Widget>[
          const SizedBox(height: SvSpace.s8),
          BpCard(
            sand: true,
            padding: 12,
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    'Viewing ${cur.name} · ${cur.course} · ${cur.branch}',
                    style: SvType.caption.copyWith(color: c.textPrimary),
                  ),
                ),
                if (scope.data.children.length > 1)
                  SvTextAction(
                    label: 'Switch',
                    semanticLabel: 'Switch child',
                    onPressed: () => _switch(context, scope),
                  ),
              ],
            ),
          ),
        ],
        if (scope.data.synthetic) ...<Widget>[
          const SizedBox(height: SvSpace.s8),
          Text(
            'ILLUSTRATIVE PREVIEW — NOT LIVE ACADEMY DATA',
            style: SvType.overline.copyWith(color: c.textSecondaryAa),
          ),
        ],
      ],
    );
  }

  Future<void> _switch(BuildContext context, ParentScope scope) async {
    final NavigatorState nav = Navigator.of(context);
    final int? pick = await showBpSheet<int>(
      context,
      title: 'Switch Child',
      children: (BuildContext sheet) => <Widget>[
        for (int i = 0; i < scope.data.children.length; i++)
          SvNavRow(
            iconData: Icons.child_care_outlined,
            title: scope.data.children[i].name,
            subtitle: i == scope.childIndex
                ? 'Viewing now'
                : scope.data.children[i].course,
            onTap: () => Navigator.of(sheet).pop(i),
          ),
      ],
    );
    if (pick == null || pick == scope.childIndex) return;
    scope.selectChild(pick);
    // The shell rebuilds its scope next frame; reopen this page after it.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => nav.pushReplacement(MaterialPageRoute<void>(builder: (_) => page)),
    );
  }
}

/// A Stitch parent page: header block then [children].
Widget _page(Widget self, String title, List<Widget> children) => BpPage(
  title: title,
  gap: 16,
  children: <Widget>[
    ParentViewing(page: self),
    ...children,
  ],
);

/// Stitch empty block.
class ParentEmpty extends StatelessWidget {
  const ParentEmpty(this.icon, this.title, this.body, {super.key});
  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return BpCard(
      child: Column(
        children: <Widget>[
          SvIconTile(icon),
          const SizedBox(height: SvSpace.s8),
          Text(
            title,
            textAlign: TextAlign.center,
            style: SvType.bodyBold.copyWith(color: c.textPrimary),
          ),
          const SizedBox(height: SvSpace.s4),
          Text(
            body,
            textAlign: TextAlign.center,
            style: SvType.caption.copyWith(color: c.textSecondaryAa),
          ),
        ],
      ),
    );
  }
}

/// Card with a title, a status chip and its body.
class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.title,
    required this.status,
    required this.children,
    this.tone = SvChipTone.neutral,
    this.onTap,
  });

  final String title;
  final String status;
  final SvChipTone tone;
  final List<Widget> children;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return BpCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Wrap(
            spacing: SvSpace.s8,
            runSpacing: SvSpace.s4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Text(title, style: SvType.h3.copyWith(color: c.textPrimary)),
              SvChip(label: status, tone: tone),
            ],
          ),
          const SizedBox(height: SvSpace.s8),
          ...children,
        ],
      ),
    );
  }
}

Widget _line(BuildContext context, String text) => Padding(
  padding: const EdgeInsets.only(bottom: SvSpace.s4),
  child: Text(
    text,
    style: SvType.body.copyWith(color: SvColors.of(context).textSecondaryAa),
  ),
);

// ------------------------------------------------------------ schedule

/// Stitch parent-my-child-s-schedule (sample data).
class ParentScheduleScreen extends StatelessWidget {
  const ParentScheduleScreen({super.key});

  static const List<(String, String, String)> agenda =
      <(String, String, String)>[
        ('Saturday, 19 Dec', '3:00 PM – 4:00 PM', 'In-Person · Confirmed'),
        ('Wednesday, 23 Dec', '5:00 PM – 6:00 PM', 'Online · Awaiting access'),
        ('Saturday, 26 Dec', '3:00 PM – 4:00 PM', 'In-Person · Confirmed'),
      ];

  @override
  Widget build(BuildContext context) {
    final ParentChild cur = ParentScope.of(context).current!;
    if (!parentHasSample(context)) {
      return _page(this, "My Child's Schedule", const <Widget>[
        ParentEmpty(
          Icons.calendar_today_outlined,
          "Your class schedule isn't confirmed yet.",
          'Awaiting Academy Confirmation · Pending',
        ),
        SvSectionHeader(title: 'Attendance'),
        ParentEmpty(
          Icons.event_available_outlined,
          'No Attendance Records',
          'Attendance appears here once classes begin.',
        ),
      ]);
    }
    return _page(this, "My Child's Schedule", <Widget>[
      _StatusCard(
        title: 'Next Confirmed Class',
        status: 'Confirmed',
        tone: SvChipTone.positive,
        onTap: () => ppOpen(context, const ParentClassDetails()),
        children: <Widget>[
          _line(context, 'Saturday, 19 Dec 2026 · 3:00 PM – 4:00 PM'),
          _line(context, '${cur.course} · In-Person · ${cur.branch}'),
          SvTextAction(
            label: 'Class Details',
            onPressed: () => ppOpen(context, const ParentClassDetails()),
          ),
        ],
      ),
      const SvSectionHeader(title: 'Weekly Agenda (Preview)'),
      for (final (String day, String time, String meta) in agenda)
        SvNavRow(
          iconData: meta.startsWith('Online')
              ? Icons.videocam_outlined
              : Icons.event_outlined,
          title: day,
          subtitle: '$time · $meta',
          onTap: () => ppOpen(
            context,
            ParentClassDetails(online: meta.startsWith('Online')),
          ),
        ),
      const SvSectionHeader(title: 'More'),
      SvNavRow(
        iconData: Icons.update_outlined,
        title: 'Schedule Updates',
        subtitle: 'Time changes and cancellations',
        onTap: () => ppOpen(context, const ParentScheduleUpdates()),
      ),
      SvNavRow(
        iconData: Icons.history_outlined,
        title: 'Class History',
        subtitle: 'Past classes',
        onTap: () => ppOpen(context, const ParentClassHistory()),
      ),
      SvNavRow(
        iconData: Icons.event_available_outlined,
        title: 'Attendance',
        subtitle: 'Present and absent days',
        onTap: () => ppOpen(context, const ParentAttendance()),
      ),
    ]);
  }
}

/// Stitch parent-class-details (sample data).
class ParentClassDetails extends StatelessWidget {
  const ParentClassDetails({super.key, this.online = false});

  /// Stitch class-details-confirmed-online-preview.
  final bool online;

  @override
  Widget build(BuildContext context) {
    final ParentChild cur = ParentScope.of(context).current!;
    final String? address = online ? null : parentBranchAddress(cur.branch);
    return _page(this, 'Class Details', <Widget>[
      _StatusCard(
        title: 'Confirmed Session',
        status: 'Confirmed',
        tone: SvChipTone.positive,
        children: <Widget>[
          SvInfoRow(
            label: 'Date',
            value: online ? 'Wednesday, 23 Dec 2026' : 'Saturday, 19 Dec 2026',
          ),
          SvInfoRow(
            label: 'Time',
            value: online ? '5:00 PM – 6:00 PM' : '3:00 PM – 4:00 PM',
          ),
          SvInfoRow(
            label: 'Mode',
            value: online ? 'Online · Video call' : 'In-Person',
          ),
          SvInfoRow(label: 'Course', value: cur.course),
          const SvInfoRow(label: 'Teacher', value: 'Ananya Lakshmi (Sample)'),
          if (!online)
            SvInfoRow(label: 'Branch', value: '${cur.branch} Branch'),
          if (address != null) SvInfoRow(label: 'Address', value: address),
        ],
      ),
      _StatusCard(
        title: 'Online Class Access',
        status: 'Awaiting Access',
        tone: SvChipTone.warning,
        children: <Widget>[
          _line(
            context,
            online
                ? 'Join opens 10 minutes before class, once the academy '
                      'shares the link. Use headphones and a quiet room.'
                : 'The class link appears here once the academy shares it. '
                      'Nothing to set up yet.',
          ),
          if (online)
            const SvPill(
              label: 'Join Class',
              icon: Icons.videocam_outlined,
              onPressed: null,
            ),
        ],
      ),
      BpCard(
        sand: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Class Preparation',
              style: SvType.h3.copyWith(
                color: SvColors.of(context).textPrimary,
              ),
            ),
            const SizedBox(height: SvSpace.s8),
            _line(context, '• Arrive 10 minutes early.'),
            _line(context, '• Bring the practice notebook.'),
            _line(context, '• Practise the assigned exercises at home.'),
          ],
        ),
      ),
      SvPill(
        label: 'Call the Academy',
        icon: Icons.call_outlined,
        style: SvPillStyle.outlined,
        onPressed: () => callAcademy(context),
      ),
    ]);
  }
}

/// Stitch parent-class-history: sample list, or empty on real accounts.
class ParentClassHistory extends StatelessWidget {
  const ParentClassHistory({super.key});

  static const List<(String, String)> sample = <(String, String)>[
    ('Saturday, 12 Dec 2026 · 3:00 PM', 'Present'),
    ('Wednesday, 9 Dec 2026 · 5:00 PM', 'Present'),
    ('Saturday, 5 Dec 2026 · 3:00 PM', 'Absent'),
    ('Wednesday, 2 Dec 2026 · 5:00 PM', 'Present'),
  ];

  @override
  Widget build(BuildContext context) {
    final bool synthetic = parentHasSample(context);
    return _page(this, 'Class History', <Widget>[
      if (!synthetic)
        const ParentEmpty(
          Icons.history_outlined,
          'No class history yet',
          'Past classes appear here once the academy records them.',
        )
      else
        for (final (String at, String status) in sample)
          SvNavRow(
            iconData: status == 'Present'
                ? Icons.check_circle_outline_rounded
                : Icons.cancel_outlined,
            title: at,
            subtitle: '$status (Sample)',
            onTap: null,
          ),
    ]);
  }
}

/// Stitch parent-schedule-updates: three previews, or empty.
class ParentScheduleUpdates extends StatelessWidget {
  const ParentScheduleUpdates({super.key});

  @override
  Widget build(BuildContext context) {
    final bool synthetic = parentHasSample(context);
    return _page(this, 'Schedule Updates', <Widget>[
      if (!synthetic)
        const ParentEmpty(
          Icons.event_note_outlined,
          'No schedule changes',
          'Time changes and cancellations from the academy appear here.',
        )
      else ...<Widget>[
        _StatusCard(
          title: 'Time change',
          status: 'Preview',
          children: <Widget>[
            _line(context, 'Wednesday, 23 Dec: 5:00 PM moved to 6:00 PM.'),
          ],
        ),
        _StatusCard(
          title: 'Cancelled',
          status: 'Awaiting replacement',
          tone: SvChipTone.warning,
          children: <Widget>[
            _line(context, 'Saturday, 2 Jan: teacher on leave.'),
          ],
        ),
        _StatusCard(
          title: 'Replacement confirmed',
          status: 'Confirmed',
          tone: SvChipTone.positive,
          children: <Widget>[
            _line(context, 'Sunday, 3 Jan · 3:00 PM – 4:00 PM.'),
          ],
        ),
      ],
      BpCard(
        sand: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Need Schedule Assistance?',
              style: SvType.h3.copyWith(
                color: SvColors.of(context).textPrimary,
              ),
            ),
            _line(context, 'The academy office can help with class times.'),
            SvTextAction(
              label: 'Message the Academy',
              onPressed: () => ppGo(context, ParentShell.hub),
            ),
            SvTextAction(
              label: 'Call 9866513521',
              onPressed: () => callAcademy(context),
            ),
          ],
        ),
      ),
    ]);
  }
}

// ---------------------------------------------------------- attendance

/// Stitch parent-attendance (sample data).
class ParentAttendance extends StatefulWidget {
  const ParentAttendance({super.key});

  @override
  State<ParentAttendance> createState() => _ParentAttendanceState();
}

class _ParentAttendanceState extends State<ParentAttendance> {
  int _range = 0;

  static const List<(String, String, int, int, List<(String, String)>)>
  _ranges = <(String, String, int, int, List<(String, String)>)>[
    (
      '94%',
      'December 2026 (Preview)',
      15,
      1,
      <(String, String)>[
        ('Sat, 12 Dec', 'Present'),
        ('Wed, 9 Dec', 'Present'),
        ('Sat, 5 Dec', 'Absent'),
      ],
    ),
    (
      '100%',
      'November 2026 (Preview)',
      16,
      0,
      <(String, String)>[
        ('Sat, 28 Nov', 'Present'),
        ('Wed, 25 Nov', 'Present'),
      ],
    ),
    (
      '97%',
      'All records (Preview)',
      31,
      1,
      <(String, String)>[
        ('Sat, 12 Dec', 'Present'),
        ('Sat, 5 Dec', 'Absent'),
        ('Sat, 28 Nov', 'Present'),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    if (!parentHasSample(context)) {
      return _page(widget, 'Attendance', const <Widget>[
        ParentEmpty(
          Icons.event_available_outlined,
          'No Attendance Records',
          'Attendance appears here once classes begin.',
        ),
      ]);
    }
    final (
      String rate,
      String label,
      int present,
      int absent,
      List<(String, String)> log,
    ) = _ranges[_range];
    return _page(widget, 'Attendance', <Widget>[
      SvSegmented(
        options: const <String>['This Month', 'Last Month', 'All Records'],
        selected: _range,
        onChanged: (int i) => setState(() => _range = i),
      ),
      BpCard(
        sand: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(label, style: SvType.bodyBold.copyWith(color: c.primary)),
            Text(rate, style: SvType.statNumber.copyWith(color: c.primary)),
            Text(
              '$present Present · $absent Absent',
              style: SvType.body.copyWith(color: c.textSecondaryAa),
            ),
          ],
        ),
      ),
      const SvSectionHeader(title: 'Records'),
      for (final (String day, String status) in log)
        SvNavRow(
          iconData: status == 'Present'
              ? Icons.check_circle_outline_rounded
              : Icons.cancel_outlined,
          title: day,
          subtitle: status,
          onTap: null,
        ),
      _StatusCard(
        title: 'Leave Requests',
        status: 'Unavailable',
        children: <Widget>[
          _line(context, 'Preview only — no leave request is sent.'),
          _line(context, 'To report an absence, call or message the academy.'),
        ],
      ),
    ]);
  }
}

// ------------------------------------------------------------ progress

/// Stitch parent-learning-progress (sample data).
class ParentLearningProgress extends StatefulWidget {
  const ParentLearningProgress({super.key});

  @override
  State<ParentLearningProgress> createState() => _ParentLearningProgressState();
}

class _ParentLearningProgressState extends State<ParentLearningProgress> {
  int _period = 3;

  static const List<String> _periods = <String>[
    'Weekly',
    'Monthly',
    'Quarterly',
    'All Time',
  ];
  static const List<(int, int)> _lessons = <(int, int)>[
    (2, 2),
    (8, 9),
    (20, 24),
    (24, 36),
  ];
  static const List<(String, double)> _skills = <(String, double)>[
    ('Shruti (pitch)', 0.7),
    ('Laya (rhythm)', 0.6),
    ('Swara clarity', 0.75),
    ('Repertoire', 0.5),
  ];

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    if (!parentHasSample(context)) {
      return _page(widget, 'Learning Progress', const <Widget>[
        ParentEmpty(
          Icons.auto_graph_outlined,
          'No progress shared yet',
          "The teacher's observations appear here once shared.",
        ),
      ]);
    }
    final (int done, int total) = _lessons[_period];
    final int pct = (done * 100 / total).round();
    return _page(widget, 'Learning Progress', <Widget>[
      BpChips(
        labels: _periods,
        selected: _period,
        onSelected: (int i) => setState(() => _period = i),
      ),
      BpCard(
        sand: true,
        child: Row(
          children: <Widget>[
            Text('$pct%', style: SvType.statNumber.copyWith(color: c.primary)),
            const SizedBox(width: SvSpace.s12),
            Expanded(
              child: Text(
                '$done of $total lessons (${_periods[_period]})',
                style: SvType.body.copyWith(color: c.textPrimary),
              ),
            ),
          ],
        ),
      ),
      const SvSectionHeader(title: 'Teacher Observations'),
      BpCard(
        child: _line(
          context,
          '"Steady sruti alignment in the lower octave; keep practising the '
          'sarali varisai daily." — Ananya Lakshmi (Sample)',
        ),
      ),
      const SvSectionHeader(title: 'Learning Milestones'),
      for (final (String m, bool done) in const <(String, bool)>[
        ('Sarali varisai complete', true),
        ('Janta varisai in progress', false),
        ('First geetham', false),
      ])
        SvNavRow(
          iconData: done
              ? Icons.check_circle_outline_rounded
              : Icons.flag_outlined,
          title: m,
          subtitle: done ? 'Reached (Sample)' : 'Next (Sample)',
          onTap: null,
        ),
      const SvSectionHeader(title: 'Musical Development'),
      for (final (String s, double v) in _skills)
        Padding(
          padding: const EdgeInsets.only(bottom: SvSpace.s8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(s, style: SvType.body.copyWith(color: c.textPrimary)),
              const SizedBox(height: SvSpace.s4),
              Semantics(
                label: '$s ${(v * 100).round()} percent',
                child: LinearProgressIndicator(
                  value: v,
                  minHeight: 6,
                  color: c.primary,
                  backgroundColor: c.divider,
                  borderRadius: BorderRadius.circular(SvRadius.full),
                ),
              ),
            ],
          ),
        ),
      const SvSectionHeader(title: 'Continue Exploring'),
      SvNavRow(
        iconData: Icons.event_available_outlined,
        title: 'Attendance',
        onTap: () => ppOpen(context, const ParentAttendance()),
      ),
      SvNavRow(
        iconData: Icons.music_note_outlined,
        title: 'Riyaz & Practice',
        onTap: () => ppOpen(context, const ParentRiyaz()),
      ),
      SvNavRow(
        iconData: Icons.calendar_month_outlined,
        title: 'Schedule',
        onTap: () => ppOpen(context, const ParentScheduleScreen()),
      ),
      SvNavRow(
        iconData: Icons.chat_bubble_outline,
        title: 'Messages',
        onTap: () => ppGo(context, ParentShell.hub),
      ),
    ]);
  }
}

// --------------------------------------------------------------- riyaz

/// Personal practice timer: counts on this device only; nothing is saved
/// or sent.
class DevicePracticeTimer extends StatefulWidget {
  const DevicePracticeTimer({super.key});

  @override
  State<DevicePracticeTimer> createState() => _DevicePracticeTimerState();
}

class _DevicePracticeTimerState extends State<DevicePracticeTimer> {
  int _seconds = 0;
  Timer? _tick;

  bool get _running => _tick?.isActive ?? false;

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  void _toggle() {
    SvHaptics.select();
    setState(() {
      if (_running) {
        _tick?.cancel();
      } else {
        _tick = Timer.periodic(
          const Duration(seconds: 1),
          (_) => setState(() => _seconds++),
        );
      }
    });
  }

  void _reset() => setState(() {
    _tick?.cancel();
    _seconds = 0;
  });

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final Duration d = Duration(seconds: _seconds);
    final String time =
        '${d.inMinutes.toString().padLeft(2, '0')}:'
        '${(d.inSeconds % 60).toString().padLeft(2, '0')}';
    return BpCard(
      sand: true,
      child: Column(
        children: <Widget>[
          Text(
            'Personal Practice · This Device Only',
            textAlign: TextAlign.center,
            style: SvType.label.copyWith(color: c.gold700),
          ),
          const SizedBox(height: SvSpace.s8),
          Semantics(
            liveRegion: true,
            label: 'Timer $time',
            excludeSemantics: true,
            child: Text(
              time,
              style: SvType.statNumber.copyWith(color: c.primary),
            ),
          ),
          const SizedBox(height: SvSpace.s12),
          Row(
            children: <Widget>[
              Expanded(
                child: SvPill(
                  label: _running ? 'Pause' : 'Start',
                  onPressed: _toggle,
                ),
              ),
              const SizedBox(width: SvSpace.s8),
              Expanded(
                child: SvPill(
                  label: 'Reset',
                  style: SvPillStyle.outlined,
                  onPressed: d == Duration.zero ? null : _reset,
                ),
              ),
            ],
          ),
          const SizedBox(height: SvSpace.s8),
          Text(
            'Not saved or sent to the teacher.',
            textAlign: TextAlign.center,
            style: SvType.caption.copyWith(color: c.textSecondaryAa),
          ),
        ],
      ),
    );
  }
}

/// Stitch parent-riyaz-practice: the device-only timer, teacher practice
/// and guidance.
class ParentRiyaz extends StatelessWidget {
  const ParentRiyaz({super.key});

  @override
  Widget build(BuildContext context) {
    final bool synthetic = parentHasSample(context);
    return _page(this, 'Riyaz & Practice', <Widget>[
      const DevicePracticeTimer(),
      const SvSectionHeader(title: 'Teacher-Assigned Practice'),
      const ParentEmpty(
        Icons.library_music_outlined,
        'No practice updates yet',
        'Practice the teacher assigns appears here.',
      ),
      const SvSectionHeader(title: 'Teacher Feedback'),
      if (synthetic)
        BpCard(
          child: _line(
            context,
            '"Good effort on the akaram this week. Ten minutes of sruti '
            'practice each morning will help." — Ananya Lakshmi (Sample)',
          ),
        )
      else
        const ParentEmpty(
          Icons.rate_review_outlined,
          'No feedback yet',
          "The teacher's notes appear here once shared.",
        ),
      const SvSectionHeader(title: 'Riyaz Guidance & Shrutis'),
      BpCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _line(context, '• Practise at the same time each day.'),
            _line(context, '• Start with the tanpura at your shruti.'),
            _line(context, '• Short daily practice beats one long session.'),
          ],
        ),
      ),
    ]);
  }
}
