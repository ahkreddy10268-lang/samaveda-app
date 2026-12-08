import 'package:material_ui/material_ui.dart';

import '../admin/presentation/admin_common.dart' show branchName;
import '../student/blueprint/bp_kit.dart';
import '../teacher/blueprint/tp_classes.dart' show dayLabel, timeLabel;
import '../teacher/blueprint/tp_kit.dart';
import 'family_repository.dart';

const Map<String, String> _dayNames = <String, String>{
  'mon': 'Mon',
  'tue': 'Tue',
  'wed': 'Wed',
  'thu': 'Thu',
  'fri': 'Fri',
  'sat': 'Sat',
  'sun': 'Sun',
};

/// "Tue and Thu", "Mon, Wed and Fri", "Every day".
String daysLabel(List<String> days) {
  if (days.length == 7) return 'Every day';
  final List<String> n = <String>[
    for (final String d in days) _dayNames[d] ?? d,
  ];
  if (n.length < 2) return n.join();
  return '${n.sublist(0, n.length - 1).join(', ')} and ${n.last}';
}

/// PE06 / SE15 with real records (D90 step 2): the child's classes, this
/// month's attendance and recent classes. Used by parents (child profile)
/// and students (Home › This week).
class ChildSchedule extends StatelessWidget {
  const ChildSchedule({
    super.key,
    required this.studentId,
    required this.firstName,
    required this.repository,
    this.forStudent = false,
    this.today,
  });

  final String studentId;
  final String firstName;
  final FamilyRepository repository;

  /// Second person ("You") instead of the child's name.
  final bool forStudent;

  /// Overrides the clock (tests).
  final DateTime? today;

  static const String _loadError =
      "This couldn't be loaded. Check your connection and try again.";

  Widget _note(String text) => BpCard(
    sand: true,
    child: Text(text, style: Bp.sans(14, color: Bp.muted)),
  );

  @override
  Widget build(BuildContext context) {
    final DateTime now = today ?? DateTime.now();
    final String month = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    return TpPage(
      back: true,
      children: <Widget>[
        TpHeader(
          title: forStudent ? 'Your classes' : 'Schedule and attendance',
          subtitle: forStudent ? 'Class times and attendance' : firstName,
          size: 30,
        ),
        const TpSection('Classes'),
        StreamBuilder<List<Enrolment>>(
          stream: repository.enrolments(studentId),
          builder: (BuildContext context, AsyncSnapshot<List<Enrolment>> s) {
            if (s.hasError) return _note(_loadError);
            if (!s.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            if (s.data!.isEmpty) {
              return _note(
                forStudent
                    ? 'No classes yet. The academy adds you to a class after admission.'
                    : 'No classes yet. The academy adds $firstName to a class after admission.',
              );
            }
            return Column(
              children: <Widget>[
                for (final Enrolment e in s.data!) ...<Widget>[
                  BpCard(
                    sand: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(e.name, style: Bp.serif(18)),
                        const SizedBox(height: 6),
                        Text(
                          '${daysLabel(e.days)} · ${timeLabel(e.startTime)} · ${e.durationMin} min',
                          style: Bp.sans(14),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${branchName(e.branchId)} Branch',
                          style: Bp.sans(13, color: Bp.muted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            );
          },
        ),
        StreamBuilder<List<AttendanceEntry>>(
          stream: repository.attendance(studentId),
          builder:
              (BuildContext context, AsyncSnapshot<List<AttendanceEntry>> s) {
                if (s.hasError) {
                  return Column(
                    children: <Widget>[
                      const TpSection('Attendance'),
                      _note(_loadError),
                    ],
                  );
                }
                final List<AttendanceEntry> all =
                    s.data ?? const <AttendanceEntry>[];
                final List<AttendanceEntry> mine = <AttendanceEntry>[
                  for (final AttendanceEntry a in all)
                    if (a.date.startsWith(month)) a,
                ];
                int count(String st) =>
                    mine.where((AttendanceEntry a) => a.status == st).length;
                final int attended = count('present') + count('late');
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const TpSection('This month'),
                    if (!s.hasData)
                      const Center(child: CircularProgressIndicator())
                    else if (mine.isEmpty)
                      _note('No classes marked this month yet.')
                    else
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: <Widget>[
                          _Stat('$attended', 'Attended'),
                          _Stat('${count('late')}', 'Late'),
                          _Stat('${count('absent')}', 'Absent'),
                        ],
                      ),
                    if (all.isNotEmpty) ...<Widget>[
                      const TpSection('Recent classes'),
                      for (final AttendanceEntry a in all.take(10)) ...<Widget>[
                        _Recent(entry: a),
                        const SizedBox(height: 8),
                      ],
                    ],
                  ],
                );
              },
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.value, this.label);
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$value $label',
    excludeSemantics: true,
    child: Container(
      constraints: const BoxConstraints(minWidth: 96),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Bp.sand,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(value, style: Bp.serif(26)),
          Text(label, style: Bp.sans(13, color: Bp.muted)),
        ],
      ),
    ),
  );
}

class _Recent extends StatelessWidget {
  const _Recent({required this.entry});
  final AttendanceEntry entry;

  @override
  Widget build(BuildContext context) {
    final (String label, Color color, Color fill) = switch (entry.status) {
      'absent' => ('Absent', Bp.danger, Bp.dangerFill),
      'late' => ('Late', Bp.goldInk, Bp.white),
      _ => ('Present', Bp.success, Bp.successFill),
    };
    return BpCard(
      sand: true,
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(dayLabel(entry.date), style: Bp.sans(15, weight: Bp.semi)),
                Text(entry.name, style: Bp.sans(13, color: Bp.muted)),
              ],
            ),
          ),
          TpPill(label, color: color, fill: fill),
        ],
      ),
    );
  }
}
