import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';

import '../admin/presentation/admin_common.dart' show branchName;
import '../student/blueprint/bp_kit.dart';
import '../teacher/blueprint/tp_classes.dart' show dayLabel, timeLabel;
import '../teacher/blueprint/tp_kit.dart';
import 'child_absence.dart';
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
        _KeepAlive(
          child: StreamBuilder<List<Enrolment>>(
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
                    const SizedBox(height: SvSpace.s12),
                  ],
                  if (!forStudent)
                    ComingUp(
                      studentId: studentId,
                      firstName: firstName,
                      enrolments: s.data!,
                      repository: repository,
                      now: now,
                    ),
                ],
              );
            },
          ),
        ),
        _KeepAlive(
          child: StreamBuilder<List<Makeup>>(
            stream: repository.makeups(studentId),
            builder: (BuildContext context, AsyncSnapshot<List<Makeup>> m) =>
                _attendance(context, now, month, m.data ?? const <Makeup>[]),
          ),
        ),
      ],
    );
  }

  Widget _attendance(
    BuildContext context,
    DateTime now,
    String month,
    List<Makeup> makeups,
  ) {
    final Set<String> asked = <String>{
      for (final Makeup m in makeups)
        if (m.status != 'declined') m.missedSessionId,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        MakeupList(makeups: makeups),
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
                        _Recent(
                          entry: a,
                          onMakeup:
                              forStudent ||
                                  a.status != 'absent' ||
                                  asked.contains(a.sessionId)
                              ? null
                              : () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => MakeupPage(
                                      studentId: studentId,
                                      missed: a,
                                      repository: repository,
                                    ),
                                  ),
                                ),
                        ),
                        const SizedBox(height: SvSpace.s8),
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
  const _Recent({required this.entry, this.onMakeup});
  final AttendanceEntry entry;
  final VoidCallback? onMakeup;

  @override
  Widget build(BuildContext context) {
    final (String label, Color color, Color fill) = switch (entry.status) {
      'absent' => ('Absent', Bp.danger, Bp.dangerFill),
      'late' => ('Late', Bp.goldInk, Bp.white),
      _ => ('Present', Bp.success, Bp.successFill),
    };
    final VoidCallback? makeup = onMakeup;
    return BpCard(
      sand: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      dayLabel(entry.date),
                      style: Bp.sans(15, weight: Bp.semi),
                    ),
                    Text(entry.name, style: Bp.sans(13, color: Bp.muted)),
                  ],
                ),
              ),
              TpPill(label, color: color, fill: fill),
            ],
          ),
          if (makeup != null) ...<Widget>[
            const SizedBox(height: 10),
            BpButton('Ask for a make-up', outlined: true, onPressed: makeup),
          ],
        ],
      ),
    );
  }
}

/// Keeps a stream section alive when the page's lazy list scrolls it away,
/// so coming back doesn't listen to the same stream twice.
class _KeepAlive extends StatefulWidget {
  const _KeepAlive({required this.child});
  final Widget child;

  @override
  State<_KeepAlive> createState() => _KeepAliveState();
}

class _KeepAliveState extends State<_KeepAlive>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
