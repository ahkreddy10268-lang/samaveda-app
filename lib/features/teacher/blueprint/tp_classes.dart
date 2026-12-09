import 'dart:async';

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';

import '../../../core/sound/sound_port.dart';
import '../../admin/data/academy_repository.dart' show AcademyFailure;
import '../../admin/presentation/admin_common.dart'
    show branchName, failureMessage;
import '../../family/child_growth.dart';
import '../../family/child_practice.dart';
import '../../family/family_repository.dart';
import '../../student/blueprint/bp_kit.dart';
import '../data/class_repository.dart';
import 'tp_kit.dart';
import 'tp_shell.dart';

// Real class records for teachers (D90 step 1): Calendar rows (TE02) and
// marking attendance (T04/TE04).

const List<String> _wd = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];
const List<String> _mo = <String>[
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

/// YYYY-MM-DD for [d].
String dayKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// "Thu 10 Dec".
String dayLabel(String key) {
  final DateTime d = DateTime.parse(key);
  return '${_wd[d.weekday - 1]} ${d.day} ${_mo[d.month - 1]}';
}

/// "5:30 pm" from "17:30".
String timeLabel(String hhmm) {
  final List<String> p = hhmm.split(':');
  if (p.length != 2) return hhmm;
  final int h = int.tryParse(p[0]) ?? 0;
  final String ap = h >= 12 ? 'pm' : 'am';
  return '${h % 12 == 0 ? 12 : h % 12}:${p[1]} $ap';
}

/// One session in the teacher's Calendar or Today list.
class ClassSessionRow extends StatelessWidget {
  const ClassSessionRow({super.key, required this.session, this.now});

  final ClassSession session;

  /// Overrides the clock (tests).
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final ClassSession s = session;
    final bool started = s.hasStarted(now ?? DateTime.now());
    final String status = s.done
        ? 'Marked'
        : (started ? 'To mark' : 'Upcoming');
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          width: 66,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                timeLabel(s.startTime),
                style: Bp.sans(13, weight: Bp.bold, color: Bp.maroon),
              ),
              Text('${s.durationMin} min', style: Bp.sans(11, color: Bp.muted)),
            ],
          ),
        ),
        Expanded(
          child: BpCard(
            sand: true,
            borderColor: started && !s.done ? Bp.gold : null,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 8,
                  runSpacing: 6,
                  children: <Widget>[
                    Text(s.name, style: Bp.serif(18)),
                    TpPill(
                      status,
                      color: s.done
                          ? Bp.success
                          : (started ? Bp.maroon : Bp.goldInk),
                      fill: s.done ? Bp.successFill : Bp.white,
                    ),
                  ],
                ),
                const SizedBox(height: SvSpace.s8),
                Text(
                  '${branchName(s.branchId)} Branch · ${s.studentIds.length} '
                  '${s.studentIds.length == 1 ? 'student' : 'students'}',
                  style: Bp.sans(13),
                ),
                for (final ClassNotice n in s.notices.values) ...<Widget>[
                  const SizedBox(height: 6),
                  Text(
                    '${n.name}: ${n.label}',
                    style: Bp.sans(
                      13,
                      weight: Bp.semi,
                      color: n.absent ? Bp.danger : Bp.goldInk,
                    ),
                  ),
                ],
                for (final String name in s.makeupNames.values) ...<Widget>[
                  const SizedBox(height: 6),
                  Text(
                    '$name: joining for a make-up',
                    style: Bp.sans(13, color: Bp.muted),
                  ),
                ],
                const SizedBox(height: SvSpace.s12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    if (started)
                      SizedBox(
                        width: 200,
                        child: BpButton(
                          s.done ? 'Change attendance' : 'Mark attendance',
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => MarkAttendance(session: s),
                            ),
                          ),
                        ),
                      ),
                    if (s.batchId.isNotEmpty && s.studentIds.isNotEmpty)
                      SizedBox(
                        width: 160,
                        child: BpButton(
                          'Set practice',
                          outlined: true,
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => SetPractice(session: s),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// T04/TE04 "Attendance": everyone starts present; one tap per change.
class MarkAttendance extends StatefulWidget {
  const MarkAttendance({super.key, required this.session});

  final ClassSession session;

  @override
  State<MarkAttendance> createState() => _MarkAttendanceState();
}

class _MarkAttendanceState extends State<MarkAttendance> {
  final Map<String, Mark> _marks = <String, Mark>{};
  bool _loading = true;
  bool _saving = false;
  String? _error;

  ClassRepository get _repo => TeacherScope.of(context).classes!;

  @override
  void initState() {
    super.initState();
    // Parents' notices set the starting mark; the teacher can still change it.
    for (final String id in widget.session.studentIds) {
      final ClassNotice? n = widget.session.notices[id];
      _marks[id] = n == null
          ? Mark.present
          : (n.absent ? Mark.absent : Mark.late);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    try {
      final Map<String, Mark> saved = await _repo.marks(widget.session);
      if (mounted) setState(() => _marks.addAll(saved));
    } catch (_) {
      // Unreadable earlier marks: start from present, as for a new class.
    }
    if (mounted) setState(() => _loading = false);
  }

  int _count(Mark m) => _marks.values.where((Mark v) => v == m).length;

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    final void Function(String) toast = svToaster(context);
    final NavigatorState nav = Navigator.of(context);
    try {
      await _repo.markAttendance(
        widget.session.id,
        Map<String, Mark>.of(_marks),
      );
      nav.pop();
      toast('Attendance saved.');
    } on AcademyFailure catch (f) {
      if (mounted) setState(() => _error = failureMessage(f));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ClassSession s = widget.session;
    final Map<String, RosterStudent> names =
        TeacherScope.of(context).roster ?? const <String, RosterStudent>{};
    final String summary =
        '${_count(Mark.present)} present, ${_count(Mark.late)} late, ${_count(Mark.absent)} absent';
    return TpPage(
      back: true,
      bottom: s.studentIds.isEmpty
          ? null
          : BpButton(
              _saving ? 'Saving…' : 'Save · $summary',
              onPressed: _saving || _loading ? null : _save,
            ),
      children: <Widget>[
        TpHeader(
          title: 'Attendance',
          subtitle: '${s.name} · ${dayLabel(s.date)}',
          size: 30,
        ),
        const SizedBox(height: SvSpace.s12),
        Text(
          s.notices.isEmpty ? 'Everyone starts as present. Tap to change.' : "Everyone starts as present, except parents' notices. Tap to change.",
          style: Bp.sans(14, color: Bp.muted),
        ),
        if (_error case final String e) ...<Widget>[
          const SizedBox(height: SvSpace.s12),
          Semantics(
            liveRegion: true,
            child: Text(
              e,
              style: Bp.sans(14, weight: Bp.semi, color: Bp.danger),
            ),
          ),
        ],
        const SizedBox(height: SvSpace.s16),
        if (s.studentIds.isEmpty)
          BpCard(
            sand: true,
            child: Text(
              'No students in this class yet.',
              style: Bp.sans(14, color: Bp.muted),
            ),
          ),
        for (final String id in s.studentIds) ...<Widget>[
          _MarkRow(
            name:
                names[id]?.name ??
                s.makeupNames[id] ??
                s.notices[id]?.name ??
                'Student',
            mark: _marks[id] ?? Mark.present,
            onChanged: _saving
                ? null
                : (Mark m) => setState(() => _marks[id] = m),
          ),
          const SizedBox(height: SvSpace.s12),
        ],
      ],
    );
  }
}

class _MarkRow extends StatelessWidget {
  const _MarkRow({
    required this.name,
    required this.mark,
    required this.onChanged,
  });

  final String name;
  final Mark mark;
  final ValueChanged<Mark>? onChanged;

  @override
  Widget build(BuildContext context) => BpCard(
    sand: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(name, style: Bp.sans(16, weight: Bp.semi)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final Mark m in Mark.values)
              ChoiceChip(
                label: Text(m.label),
                avatar: m == mark
                    ? const Icon(LucideIcons.check, size: 16)
                    : null,
                showCheckmark: false,
                selected: m == mark,
                onSelected: onChanged == null ? null : (_) => onChanged!(m),
                tooltip: '$name: ${m.label}',
              ),
          ],
        ),
      ],
    ),
  );
}

// ─────────────── Students, observations, practice (D90 step 3) ───────────────

/// Students tab with real records: the teacher's assigned students.
class TeacherStudentsReal extends StatefulWidget {
  const TeacherStudentsReal({super.key});

  @override
  State<TeacherStudentsReal> createState() => _TeacherStudentsRealState();
}

class _TeacherStudentsRealState extends State<TeacherStudentsReal> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final Map<String, RosterStudent>? roster = TeacherScope.of(context).roster;
    final List<RosterStudent> all = <RosterStudent>[...?roster?.values]
      ..sort((RosterStudent a, RosterStudent b) => a.name.compareTo(b.name));
    final List<RosterStudent> shown = <RosterStudent>[
      for (final RosterStudent r in all)
        if (r.name.toLowerCase().contains(_query.toLowerCase())) r,
    ];
    return TpPage(
      children: <Widget>[
        TpHeader(
          title: 'Students',
          // T05 (`12705:2699`).
          subtitle: roster == null
              ? 'Loading…'
              : all.isEmpty
              ? 'Students assigned to you'
              : '${all.length} ${all.length == 1 ? 'student' : 'students'} in your classes',
        ),
        const SizedBox(height: SvSpace.s16),
        // Hidden while there is nothing to search (the frame draws it).
        if (all.isNotEmpty) ...<Widget>[
          SvField(
            label: 'Search',
            hint: 'Search your students',
            onChanged: (String v) => setState(() => _query = v.trim()),
          ),
          const SizedBox(height: SvSpace.s16),
        ],
        if (roster != null && all.isEmpty)
          const TpEmpty(
            icon: LucideIcons.users,
            title: 'No students assigned yet',
            message:
                'Students appear here when the academy assigns them to your '
                'classes.',
          )
        else if (all.isNotEmpty && shown.isEmpty)
          Text(
            'No students match "$_query".',
            style: Bp.sans(14, color: Bp.muted),
          ),
        for (final RosterStudent r in shown) ...<Widget>[
          BpMenuItem(
            icon: LucideIcons.user,
            label: r.name,
            description: 'Growth, practice and observations',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => TeacherStudentPage(student: r),
              ),
            ),
          ),
          const SizedBox(height: SvSpace.s12),
        ],
      ],
    );
  }
}

/// TE07 with real records: growth areas, practice this week, Add observation.
class TeacherStudentPage extends StatelessWidget {
  const TeacherStudentPage({super.key, required this.student});

  final RosterStudent student;

  @override
  Widget build(BuildContext context) {
    final FamilyRepository? family = FamilyScope.of(context);
    return TpPage(
      back: true,
      children: <Widget>[
        TpHeader(title: student.name, subtitle: 'Student', size: 30),
        TpSection(
          'Musical Growth',
          action: 'ADD OBSERVATION',
          onAction: () => showAddObservation(context, student),
        ),
        if (family == null)
          Text(
            'Growth records are not available.',
            style: Bp.sans(14, color: Bp.muted),
          )
        else ...<Widget>[
          ObservationsOf(
            repository: family,
            studentId: student.id,
            builder: (List<Observation> o) => GrowthAreas(observations: o),
          ),
          const TpSection('Practice'),
          StreamBuilder<List<PracticeLog>>(
            stream: family.practiceLogs(student.id),
            builder:
                (BuildContext context, AsyncSnapshot<List<PracticeLog>> s) {
                  if (!s.hasData) {
                    return Text(
                      s.hasError ? "Practice couldn't be loaded." : 'Loading…',
                      style: Bp.sans(14, color: Bp.muted),
                    );
                  }
                  final ({int minutes, int days}) w = lastWeek(
                    s.data!,
                    DateTime.now(),
                  );
                  return Text(
                    '${w.minutes} min on ${w.days} of the last 7 days',
                    style: Bp.sans(15, weight: Bp.semi),
                  );
                },
          ),
        ],
      ],
    );
  }
}

/// TE12 "Add an observation" sheet. Returns true when saved.
Future<bool> showAddObservation(
  BuildContext context,
  RosterStudent student,
) async {
  final ClassRepository repo = TeacherScope.of(context).classes!;
  final bool? saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _ObservationSheet(student: student, repo: repo),
  );
  if (saved == true && context.mounted) {
    showSvToast(context, 'Observation saved.');
  }
  return saved == true;
}

class _ObservationSheet extends StatefulWidget {
  const _ObservationSheet({required this.student, required this.repo});

  final RosterStudent student;
  final ClassRepository repo;

  @override
  State<_ObservationSheet> createState() => _ObservationSheetState();
}

class _ObservationSheetState extends State<_ObservationSheet> {
  GrowthArea? _area;
  final TextEditingController _text = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final GrowthArea? area = _area;
    final String text = _text.text.trim();
    if (area == null || text.length < 3) {
      setState(
        () => _error = area == null
            ? 'Choose an area.'
            : 'Write what you noticed.',
      );
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.repo.addObservation(widget.student.id, area.name, text);
      unawaited(Sound.cue(SoundCue.celebrate));
      if (mounted) Navigator.of(context).pop(true);
    } on AcademyFailure catch (f) {
      if (mounted) setState(() => _error = failureMessage(f));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      20,
      0,
      20,
      20 + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text('Add an observation', style: Bp.serif(24)),
          ),
          Text(widget.student.name, style: Bp.sans(14, color: Bp.muted)),
          const SizedBox(height: SvSpace.s16),
          Text('Area', style: Bp.sans(14, weight: Bp.semi)),
          const SizedBox(height: SvSpace.s8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final GrowthArea a in GrowthArea.values)
                ChoiceChip(
                  label: Text(a.label),
                  selected: _area == a,
                  onSelected: _saving ? null : (_) => setState(() => _area = a),
                ),
            ],
          ),
          const SizedBox(height: SvSpace.s16),
          TextField(
            controller: _text,
            enabled: !_saving,
            minLines: 3,
            maxLines: 6,
            maxLength: 600,
            decoration: const InputDecoration(labelText: 'What you noticed'),
          ),
          Text(
            '${widget.student.name} and their parent will see '
            'this in their apps. Write it as you’d say it to them: no marks or '
            'scores.',
            style: Bp.sans(12, color: Bp.muted),
          ),
          if (_error case final String e) ...<Widget>[
            const SizedBox(height: SvSpace.s8),
            Semantics(
              liveRegion: true,
              child: Text(
                e,
                style: Bp.sans(14, weight: Bp.semi, color: Bp.danger),
              ),
            ),
          ],
          const SizedBox(height: SvSpace.s16),
          BpButton(
            _saving ? 'Saving…' : 'Save observation',
            onPressed: _saving ? null : _save,
          ),
          const SizedBox(height: SvSpace.s8),
          BpButton(
            'Cancel',
            outlined: true,
            onPressed: _saving ? null : () => Navigator.of(context).pop(false),
          ),
        ],
      ),
    ),
  );
}

/// TE11 "Set practice" for a class or some of its students.
class SetPractice extends StatefulWidget {
  const SetPractice({super.key, required this.session});

  final ClassSession session;

  @override
  State<SetPractice> createState() => _SetPracticeState();
}

class _SetPracticeState extends State<SetPractice> {
  final TextEditingController _title = TextEditingController();
  final TextEditingController _what = TextEditingController();
  final TextEditingController _steps = TextEditingController();
  DateTime? _due;
  bool _wholeClass = true;
  final Set<String> _chosen = <String>{};
  bool _recording = false;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _what.dispose();
    _steps.dispose();
    super.dispose();
  }

  int get _count =>
      _wholeClass ? widget.session.studentIds.length : _chosen.length;

  String get _who => '$_count ${_count == 1 ? 'student' : 'students'}';

  Future<void> _save() async {
    final String title = _title.text.trim();
    final List<String> steps = <String>[
      for (final String l in _steps.text.split('\n'))
        if (l.trim().isNotEmpty) l.trim(),
    ];
    final String? problem = title.length < 2
        ? 'Give the practice a short title.'
        : _count == 0
        ? 'Choose at least one student.'
        : steps.length > 10
        ? 'Use at most 10 steps.'
        : null;
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final NavigatorState nav = Navigator.of(context);
    final void Function(String) toast = svToaster(context);
    final ClassRepository repo = TeacherScope.of(context).classes!;
    final DateTime? due = _due;
    final String who = _who;
    try {
      await repo.setPractice(
        batchId: widget.session.batchId,
        title: title,
        instructions: _what.text.trim(),
        steps: steps,
        due: due == null ? null : dayKey(due),
        studentIds: _wholeClass ? const <String>[] : _chosen.toList(),
        askRecording: _recording,
      );
      nav.pop();
      toast('Practice sent to $who.');
    } on AcademyFailure catch (f) {
      if (mounted) setState(() => _error = failureMessage(f));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Map<String, RosterStudent> names =
        TeacherScope.of(context).roster ?? const <String, RosterStudent>{};
    final DateTime? due = _due;
    return TpPage(
      back: true,
      // The error sits by the button, where it's seen, not at the form's end.
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (_error case final String e) ...<Widget>[
            Semantics(
              liveRegion: true,
              child: Text(
                e,
                style: Bp.sans(14, weight: Bp.semi, color: Bp.danger),
              ),
            ),
            const SizedBox(height: SvSpace.s8),
          ],
          BpButton(
            _saving ? 'Sending…' : 'Send to $_who',
            onPressed: _saving ? null : _save,
          ),
        ],
      ),
      children: <Widget>[
        TpHeader(
          title: 'Set practice',
          subtitle: 'For ${widget.session.name}',
          size: 30,
        ),
        const SizedBox(height: SvSpace.s16),
        TextField(
          controller: _title,
          enabled: !_saving,
          maxLength: 80,
          decoration: const InputDecoration(labelText: 'Title'),
        ),
        TextField(
          controller: _what,
          enabled: !_saving,
          minLines: 2,
          maxLines: 5,
          maxLength: 600,
          decoration: const InputDecoration(labelText: 'What to practise'),
        ),
        Text(
          'Students and families see this exactly as written.',
          style: Bp.sans(12, color: Bp.muted),
        ),
        const SizedBox(height: SvSpace.s12),
        TextField(
          controller: _steps,
          enabled: !_saving,
          minLines: 2,
          maxLines: 8,
          decoration: const InputDecoration(
            labelText: 'Steps (optional, one per line)',
          ),
        ),
        const SizedBox(height: SvSpace.s12),
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                due == null ? 'No due date' : 'Due ${dayLabel(dayKey(due))}',
                style: Bp.sans(15, weight: Bp.semi),
              ),
            ),
            TextButton(
              onPressed: _saving
                  ? null
                  : () async {
                      final DateTime now = DateUtils.dateOnly(DateTime.now());
                      final DateTime? p = await showDatePicker(
                        context: context,
                        initialDate: due ?? now.add(const Duration(days: 7)),
                        firstDate: now,
                        lastDate: now.add(const Duration(days: 90)),
                      );
                      if (p != null) setState(() => _due = p);
                    },
              child: Text(due == null ? 'Choose a due date' : 'Change'),
            ),
          ],
        ),
        const SizedBox(height: SvSpace.s12),
        Text('For', style: Bp.sans(14, weight: Bp.semi)),
        const SizedBox(height: SvSpace.s8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            ChoiceChip(
              label: Text('Whole class · ${widget.session.studentIds.length}'),
              selected: _wholeClass,
              onSelected: _saving
                  ? null
                  : (_) => setState(() => _wholeClass = true),
            ),
            ChoiceChip(
              label: const Text('Choose students'),
              selected: !_wholeClass,
              onSelected: _saving
                  ? null
                  : (_) => setState(() => _wholeClass = false),
            ),
          ],
        ),
        if (!_wholeClass) ...<Widget>[
          const SizedBox(height: SvSpace.s8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final String id in widget.session.studentIds)
                FilterChip(
                  label: Text(names[id]?.name ?? 'Student'),
                  selected: _chosen.contains(id),
                  onSelected: _saving
                      ? null
                      : (bool on) => setState(
                          () => on ? _chosen.add(id) : _chosen.remove(id),
                        ),
                ),
            ],
          ),
        ],
        const SizedBox(height: SvSpace.s8),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: _recording,
          onChanged: _saving
              ? null
              : (bool v) => setState(() => _recording = v),
          title: const Text('Ask for a recording'),
          subtitle: const Text(
            'Recordings open once the academy sets up file storage.',
          ),
        ),
      ],
    );
  }
}
