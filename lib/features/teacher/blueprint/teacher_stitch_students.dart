import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';
import '../../student/blueprint/bp_kit.dart';
import 'teacher_stitch_today.dart';
import 'tp_shell.dart';

/// Google Stitch teacher batch B on the owner's preview data: Students,
/// Student Workspace, Add Observation and Practice Review. Nothing here
/// saves or sends anything; real teachers keep the real-records screens.

Widget _muted(BuildContext context, String s) => Text(
  s,
  style: SvType.body.copyWith(color: SvColors.of(context).textSecondaryAa),
);

Widget _bold(BuildContext context, String s) => Text(
  s,
  style: SvType.bodyBold.copyWith(color: SvColors.of(context).textPrimary),
);

Widget _eyebrow(BuildContext context, String s) =>
    Text(s, style: SvType.label.copyWith(color: SvColors.of(context).gold700));

// ------------------------------------------------------------- students

/// Stitch t-students: roster pending allocation, plus the sample roster.
class TeacherStudentsStitch extends StatelessWidget {
  const TeacherStudentsStitch({super.key});

  @override
  Widget build(BuildContext context) {
    final List<(String, String)> roster = tpWeek
        .firstWhere((TpClass c) => c.status == 'Next')
        .students;
    return BpPage(
      title: 'My Students',
      back: false,
      gap: 16,
      children: <Widget>[
        _eyebrow(context, 'Faculty · Roster'),
        _muted(
          context,
          'Student rosters, attendance marking, and practice observations '
          'unlock once teaching groups are allocated under Academy '
          'Decision 5.',
        ),
        BpCard(
          sand: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _bold(context, 'Awaiting Class Allocation'),
              const SizedBox(height: SvSpace.s4),
              _muted(
                context,
                'No students are assigned to your faculty roster yet. Once '
                "allocated, each student's Shruti, Laya, Technique, and "
                'Expression notes live here.',
              ),
            ],
          ),
        ),
        const SvSectionHeader(title: 'Preview: Student Workspace'),
        for (final (String name, String practice) in roster)
          SvNavRow(
            iconData: Icons.person_outline,
            title: name,
            subtitle: 'Violin Foundation A · Practice $practice',
            onTap: () => tpOpen(context, TeacherStudentWorkspace(name: name)),
          ),
      ],
    );
  }
}

// ------------------------------------------------------------ workspace

/// Stitch t-studentworkspace (sample values for every preview student).
class TeacherStudentWorkspace extends StatefulWidget {
  const TeacherStudentWorkspace({super.key, required this.name});
  final String name;

  @override
  State<TeacherStudentWorkspace> createState() =>
      _TeacherStudentWorkspaceState();
}

class _TeacherStudentWorkspaceState extends State<TeacherStudentWorkspace> {
  int _tab = 0;

  static const List<(String, String)> _tasks = <(String, String)>[
    ('Janta Varisai 1–2 (Sample)', 'Due Sat'),
    ('Sarali Varisai medium speed (Sample)', 'In progress'),
  ];
  static const List<(String, String)> _clips = <(String, String)>[
    ('Sarali 1–4 · 1:45 (Sample)', 'Not reviewed'),
    ('Open strings · 1:10 (Sample)', 'Reviewed'),
  ];

  @override
  Widget build(BuildContext context) {
    final String name = widget.name;
    final String first = name.split(' ').first;
    final Widget observation = BpCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _eyebrow(context, 'Latest observation · 12 Dec'),
          _bold(context, 'Sarali Varisai clean at slow speed… (Sample)'),
          const SizedBox(height: SvSpace.s8),
          SvPill(
            label: 'Add Observation',
            style: SvPillStyle.outlined,
            onPressed: () => tpOpen(context, TeacherAddObservation(name: name)),
          ),
        ],
      ),
    );
    final List<Widget> tasks = <Widget>[
      const SvSectionHeader(title: 'Current practice tasks'),
      for (final (String t, String s) in _tasks)
        SvNavRow(
          iconData: Icons.task_alt_outlined,
          title: t,
          subtitle: s,
          onTap: null,
        ),
    ];
    final List<Widget> clips = <Widget>[
      const SvSectionHeader(title: 'Recent practice clips'),
      for (final (String t, String s) in _clips)
        SvNavRow(
          iconData: Icons.play_circle_outline,
          title: t,
          subtitle: '$s · Review',
          onTap: () => tpOpen(context, const TeacherPracticeReviewStitch()),
        ),
    ];
    return BpPage(
      title: name,
      gap: 16,
      children: <Widget>[
        _muted(context, 'Violin · Foundation · Gachibowli · Batch A'),
        _muted(context, 'Parent: Sample Parent · linked'),
        BpChips(
          labels: const <String>[
            'Overview',
            'Practice',
            'Growth',
            'Attendance',
          ],
          selected: _tab,
          onSelected: (int i) => setState(() => _tab = i),
        ),
        if (_tab == 0) ...<Widget>[
          Wrap(
            spacing: SvSpace.s8,
            runSpacing: SvSpace.s8,
            children: <Widget>[
              for (final (String l, String v) in const <(String, String)>[
                ('Attendance', '92%'),
                ('Practice', '2 h 10 m'),
                ('Stage', 'Foundation · 3/5'),
              ])
                SizedBox(
                  width: 150,
                  child: BpCard(
                    sand: true,
                    padding: 12,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[_muted(context, l), _bold(context, v)],
                    ),
                  ),
                ),
            ],
          ),
          ...tasks,
          observation,
          ...clips,
        ],
        if (_tab == 1) ...<Widget>[...tasks, ...clips],
        if (_tab == 2) observation,
        if (_tab == 3)
          BpCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _bold(context, 'Attendance 92% (Sample)'),
                _muted(context, '11 of 12 classes this term · 1 absent (Sick)'),
              ],
            ),
          ),
        SvPill(
          label: 'Message Family',
          style: SvPillStyle.outlined,
          onPressed: () {
            final TeacherScope scope = TeacherScope.of(context);
            Navigator.of(context).popUntil((Route<dynamic> r) => r.isFirst);
            scope.selectTab(TeacherShell.families);
          },
        ),
        SvPill(
          label: 'Give Practice Task',
          onPressed: () =>
              tpPracticeTask(context, '$first · Violin Foundation'),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------- observation

/// Stitch t-addobservation (sample): saved on this phone only.
class TeacherAddObservation extends StatefulWidget {
  const TeacherAddObservation({super.key, required this.name});
  final String name;

  @override
  State<TeacherAddObservation> createState() => _TeacherAddObservationState();
}

class _TeacherAddObservationState extends State<TeacherAddObservation> {
  static const List<String> _levels = <String>['Growing', 'Steady', 'Strong'];
  static const List<String> _skills = <String>[
    'Shruti (pitch)',
    'Tala (rhythm)',
    'Bowing',
    'Posture',
    'Listening',
  ];
  static const List<String> _taskNames = <String>[
    'Sarali Varisai 1–4 (Sample)',
    'Janta Varisai 1–2 (Sample)',
  ];

  final List<int> _level = <int>[1, 0, 1, 2, 0];
  final TextEditingController _well = TextEditingController(
    text: 'Sarali Varisai is clean at slow speed.',
  );
  final TextEditingController _next = TextEditingController(
    text: 'Medium speed with the metronome at 60.',
  );
  final TextEditingController _milestone = TextEditingController();
  int? _task = 0;
  bool _share = true;
  bool _mark = false;
  bool _saved = false;

  @override
  void dispose() {
    _well.dispose();
    _next.dispose();
    _milestone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    if (_saved) {
      return BpPage(
        title: 'Add Observation',
        gap: 16,
        children: <Widget>[
          BpCard(
            sand: true,
            child: Column(
              children: <Widget>[
                Icon(Icons.check_circle_outline, size: 40, color: c.successAa),
                const SizedBox(height: SvSpace.s8),
                Text(
                  'Observation saved',
                  textAlign: TextAlign.center,
                  style: SvType.h3.copyWith(color: c.textPrimary),
                ),
                const SizedBox(height: SvSpace.s4),
                Text(
                  'Saved on this phone only (preview). Nothing was shared '
                  'with ${widget.name.split(' ').first} or the family.',
                  textAlign: TextAlign.center,
                  style: SvType.caption.copyWith(color: c.textSecondaryAa),
                ),
              ],
            ),
          ),
          SvPill(
            label: 'Back to Student',
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ],
      );
    }
    return BpPage(
      title: 'Add Observation',
      gap: 12,
      children: <Widget>[
        _eyebrow(context, '${widget.name} · Violin Foundation'),
        const SvSectionHeader(title: 'Skills'),
        for (int i = 0; i < _skills.length; i++) ...<Widget>[
          _bold(context, _skills[i]),
          SvSegmented(
            options: _levels,
            selected: _level[i],
            onChanged: (int v) {
              SvHaptics.select();
              setState(() => _level[i] = v);
            },
          ),
        ],
        SvField(label: 'What went well', controller: _well, maxLines: 3),
        SvField(label: 'Next focus', controller: _next, maxLines: 3),
        const SvSectionHeader(title: 'Link a practice task (optional)'),
        Wrap(
          spacing: SvSpace.s8,
          runSpacing: SvSpace.s4,
          children: <Widget>[
            for (int i = 0; i < _taskNames.length; i++)
              ChoiceChip(
                label: Text(_taskNames[i]),
                selected: _task == i,
                onSelected: (bool on) => setState(() => _task = on ? i : null),
              ),
          ],
        ),
        SvToggleRow(
          title: 'Share with student and family',
          helper: "They'll see this in Musical Growth (not in preview)",
          value: _share,
          onChanged: (bool v) => setState(() => _share = v),
        ),
        SvToggleRow(
          title: 'Mark a milestone',
          value: _mark,
          onChanged: (bool v) => setState(() => _mark = v),
        ),
        if (_mark) SvField(label: 'Milestone name', controller: _milestone),
        SvPill(
          label: 'Save Observation',
          onPressed: () {
            SvHaptics.success();
            setState(() => _saved = true);
          },
        ),
      ],
    );
  }
}

// -------------------------------------------------------------- review

typedef _Clip = ({String who, String piece, String meta, String place});

/// Stitch t-practicereview (sample): coach a clip, then move to the next.
class TeacherPracticeReviewStitch extends StatefulWidget {
  const TeacherPracticeReviewStitch({super.key});

  @override
  State<TeacherPracticeReviewStitch> createState() =>
      _TeacherPracticeReviewStitchState();
}

class _TeacherPracticeReviewStitchState
    extends State<TeacherPracticeReviewStitch> {
  static const List<_Clip> _clips = <_Clip>[
    (
      who: 'Riya Sharma',
      piece: 'Sarali Varisai 1–4 (Sample)',
      meta: '1:45 · today',
      place: 'Gachibowli',
    ),
    (
      who: 'Arjun K',
      piece: 'Open strings (Sample)',
      meta: '0:58 · yesterday',
      place: 'Gachibowli',
    ),
    (
      who: 'Aditi S',
      piece: 'Janta Varisai 1 (Sample)',
      meta: '2:10 · yesterday',
      place: 'Kondapur',
    ),
    (
      who: 'Nithya R',
      piece: 'Sarali Varisai 5 (Sample)',
      meta: '1:20 · 2 days ago',
      place: 'Online',
    ),
  ];
  static const List<String> _places = <String>[
    'All',
    'Gachibowli',
    'Kondapur',
    'Online',
  ];
  static const List<String> _quick = <String>[
    'Good tone',
    'Watch the bow',
    'Keep tempo steady',
    'Ready for next',
  ];

  final Set<int> _sent = <int>{};
  final Set<String> _picked = <String>{};
  final TextEditingController _note = TextEditingController(
    text: 'Lovely evenness in the second line. Try again at 60 bpm.',
  );
  int _place = 0;
  int _speed = 1;
  int? _current = 0;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  List<int> get _waiting => <int>[
    for (int i = 0; i < _clips.length; i++)
      if (!_sent.contains(i) &&
          (_place == 0 || _clips[i].place == _places[_place]))
        i,
  ];

  void _finish(String toast) {
    SvHaptics.success();
    setState(() {
      _sent.add(_current!);
      _picked.clear();
      final List<int> left = _waiting;
      _current = left.isEmpty ? null : left.first;
    });
    showSvToast(context, toast);
  }

  @override
  Widget build(BuildContext context) {
    final List<int> waiting = _waiting;
    final int? cur = waiting.contains(_current)
        ? _current
        : waiting.firstOrNull;
    return BpPage(
      title: 'Practice Reviews',
      gap: 16,
      children: <Widget>[
        _eyebrow(context, '${_clips.length - _sent.length} waiting (Sample)'),
        BpChips(
          labels: _places,
          selected: _place,
          onSelected: (int i) => setState(() => _place = i),
        ),
        if (cur == null)
          BpCard(
            sand: true,
            child: _bold(context, 'All caught up. No practice clips waiting.'),
          )
        else ...<Widget>[
          for (final int i in waiting)
            SvNavRow(
              iconData: i == cur ? Icons.graphic_eq : Icons.play_circle_outline,
              title: '${_clips[i].who} · ${_clips[i].piece}',
              subtitle: i == cur
                  ? '${_clips[i].meta} · Reviewing'
                  : _clips[i].meta,
              onTap: () => setState(() => _current = i),
            ),
          BpCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _bold(context, '${_clips[cur].who} · ${_clips[cur].piece}'),
                _muted(
                  context,
                  'Clip playback opens once students upload practice. '
                  'Student note: "Second line felt hard"',
                ),
                const SizedBox(height: SvSpace.s8),
                SvSegmented(
                  options: const <String>['0.75×', '1×'],
                  selected: _speed,
                  onChanged: (int i) => setState(() => _speed = i),
                ),
                const SizedBox(height: SvSpace.s12),
                _bold(context, 'Quick feedback'),
                Wrap(
                  spacing: SvSpace.s8,
                  runSpacing: SvSpace.s4,
                  children: <Widget>[
                    for (final String q in _quick)
                      FilterChip(
                        label: Text(q),
                        selected: _picked.contains(q),
                        onSelected: (bool on) => setState(
                          () => on ? _picked.add(q) : _picked.remove(q),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: SvSpace.s12),
                SvField(label: 'Coaching note', controller: _note, maxLines: 3),
                const SizedBox(height: SvSpace.s12),
                SvPill(
                  label: 'Send Feedback',
                  onPressed: () {
                    _current = cur;
                    _finish('Preview only: feedback was not sent. Next clip.');
                  },
                ),
                SvTextAction(
                  label: 'Ask to re-record',
                  onPressed: () {
                    _current = cur;
                    _finish('Preview only: no re-record request was sent.');
                  },
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
