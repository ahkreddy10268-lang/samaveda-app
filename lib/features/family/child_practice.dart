import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';

import '../engagement/riyaz_garden.dart';
import '../student/blueprint/bp_kit.dart';
import '../teacher/blueprint/tp_classes.dart' show dayLabel;
import '../teacher/blueprint/tp_kit.dart';
import 'family_repository.dart';

/// One practice task as the teacher wrote it (SE05).
class PracticeTaskCard extends StatelessWidget {
  const PracticeTaskCard({super.key, required this.task});

  final PracticeTask task;

  @override
  Widget build(BuildContext context) {
    final String? due = task.due;
    return BpCard(
      sand: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(task.title, style: Bp.serif(19)),
          const SizedBox(height: SvSpace.s4),
          Text(
            <String>[
              if (task.className.isNotEmpty) task.className,
              if (due != null) 'due ${dayLabel(due)}',
            ].join(' · '),
            style: Bp.sans(13, color: Bp.muted),
          ),
          if (task.instructions.isNotEmpty) ...<Widget>[
            const SizedBox(height: 10),
            const TpEyebrow("TEACHER'S NOTE"),
            const SizedBox(height: SvSpace.s4),
            Text(task.instructions, style: Bp.sans(14)),
          ],
          if (task.steps.isNotEmpty) ...<Widget>[
            const SizedBox(height: 10),
            const TpEyebrow('STEPS'),
            const SizedBox(height: SvSpace.s4),
            for (int i = 0; i < task.steps.length; i++)
              Padding(
                padding: const EdgeInsets.only(top: SvSpace.s4),
                child: Text('${i + 1}. ${task.steps[i]}', style: Bp.sans(14)),
              ),
          ],
          if (task.askRecording) ...<Widget>[
            const SizedBox(height: 10),
            Text(
              'The teacher asked for a recording. Recordings open once the '
              'academy sets up file storage.',
              style: Bp.sans(12, color: Bp.muted),
            ),
          ],
        ],
      ),
    );
  }
}

/// Minutes practised on the 7 days ending [today] (YYYY-MM-DD keys).
({int minutes, int days}) lastWeek(List<PracticeLog> logs, DateTime today) {
  final DateTime t = DateTime(today.year, today.month, today.day);
  String key(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  final Set<String> week = <String>{
    for (int i = 0; i < 7; i++) key(t.subtract(Duration(days: i))),
  };
  int minutes = 0;
  final Set<String> days = <String>{};
  for (final PracticeLog l in logs) {
    if (!week.contains(l.date)) continue;
    minutes += l.minutes;
    days.add(l.date);
  }
  return (minutes: minutes, days: days.length);
}

/// Parent "Practice from the teacher" (PH03 with real records): what the
/// teacher set, and the minutes the child logged.
class ChildPractice extends StatelessWidget {
  const ChildPractice({
    super.key,
    required this.studentId,
    required this.firstName,
    required this.repository,
    this.today,
  });

  final String studentId;
  final String firstName;
  final FamilyRepository repository;
  final DateTime? today;

  Widget _note(String t) => BpCard(
    sand: true,
    child: Text(t, style: Bp.sans(14, color: Bp.muted)),
  );

  @override
  Widget build(BuildContext context) => TpPage(
    back: true,
    children: <Widget>[
      TpHeader(
        title: '$firstName’s practice',
        subtitle: 'Logged by $firstName in their app',
        size: 30,
      ),
      const TpSection('This week'),
      StreamBuilder<List<PracticeLog>>(
        stream: repository.practiceLogs(studentId),
        builder: (BuildContext context, AsyncSnapshot<List<PracticeLog>> s) {
          if (s.hasError) {
            return _note(
              "Practice couldn't be loaded. Check your connection and try again.",
            );
          }
          if (!s.hasData) {
            return const SvSkeleton();
          }
          final ({int minutes, int days}) w = lastWeek(
            s.data!,
            today ?? DateTime.now(),
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                '${w.minutes} min on ${w.days} of the last 7 days',
                style: Bp.serif(22),
              ),
              const SizedBox(height: SvSpace.s12),
              RiyazGarden(
                minutesByDay: _byDay(s.data!),
                now: today ?? DateTime.now(),
                who: firstName,
              ),
              const SizedBox(height: SvSpace.s12),
              if (s.data!.isEmpty)
                _note('No practice logged yet.')
              else
                for (final PracticeLog l in s.data!.take(7))
                  BpKeyValue(dayLabel(l.date), '${l.minutes} min'),
            ],
          );
        },
      ),
      const TpSection('Set by the teacher'),
      StreamBuilder<List<PracticeTask>>(
        stream: repository.practice(studentId),
        builder: (BuildContext context, AsyncSnapshot<List<PracticeTask>> s) {
          if (s.hasError) {
            return _note(
              "Practice couldn't be loaded. Check your connection and try again.",
            );
          }
          if (!s.hasData) {
            return const SvSkeleton();
          }
          if (s.data!.isEmpty) {
            return _note(
              'Nothing set yet. When the teacher sets practice, it appears here.',
            );
          }
          return Column(
            children: <Widget>[
              for (final PracticeTask t in s.data!) ...<Widget>[
                PracticeTaskCard(task: t),
                const SizedBox(height: SvSpace.s12),
              ],
            ],
          );
        },
      ),
    ],
  );
}

/// Logged minutes per day; dates are YYYY-MM-DD, bad ones are skipped.
Map<DateTime, int> _byDay(List<PracticeLog> logs) =>
    minutesPerDay(<(DateTime, int)>[
      for (final PracticeLog l in logs)
        if (DateTime.tryParse(l.date) case final DateTime d) (d, l.minutes),
    ]);
