import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../admin/data/academy_repository.dart' show AcademyFailure;
import '../../admin/presentation/admin_common.dart'
    show branchName, failureMessage;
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
                const SizedBox(height: 8),
                Text(
                  '${branchName(s.branchId)} Branch · ${s.studentIds.length} '
                  '${s.studentIds.length == 1 ? 'student' : 'students'}',
                  style: Bp.sans(13),
                ),
                if (started) ...<Widget>[
                  const SizedBox(height: 12),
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
                ],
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
    for (final String id in widget.session.studentIds) {
      _marks[id] = Mark.present;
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
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final NavigatorState nav = Navigator.of(context);
    try {
      await _repo.markAttendance(
        widget.session.id,
        Map<String, Mark>.of(_marks),
      );
      nav.pop();
      messenger.showSnackBar(
        const SnackBar(content: Text('Attendance saved.')),
      );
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
        const SizedBox(height: 12),
        Text(
          'Everyone starts as present. Tap to change.',
          style: Bp.sans(14, color: Bp.muted),
        ),
        if (_error case final String e) ...<Widget>[
          const SizedBox(height: 12),
          Semantics(
            liveRegion: true,
            child: Text(
              e,
              style: Bp.sans(14, weight: Bp.semi, color: Bp.danger),
            ),
          ),
        ],
        const SizedBox(height: 16),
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
            name: names[id]?.name ?? 'Student',
            mark: _marks[id] ?? Mark.present,
            onChanged: _saving
                ? null
                : (Mark m) => setState(() => _marks[id] = m),
          ),
          const SizedBox(height: 12),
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
