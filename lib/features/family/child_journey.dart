import 'package:material_ui/material_ui.dart';

import '../../core/platform/external_links.dart';
import '../../design_system/design_system.dart';
import '../engagement/riyaz_garden.dart' show riyazStreak;
import '../student/blueprint/bp_kit.dart';
import '../teacher/blueprint/tp_classes.dart' show dayLabel;
import '../teacher/blueprint/tp_kit.dart';
import 'family_repository.dart';

/// One moment on the family journey timeline. [date] is YYYY-MM-DD.
typedef Milestone = ({
  String date,
  String title,
  String? detail,
  IconData icon,
});

const List<int> _classMarks = <int>[1, 10, 25, 50, 100];

/// Milestones from the child's real records, newest first.
/// ponytail: built from the latest [attendanceLimit] marks and the latest
/// practice logs the repository returns; early "first" milestones are
/// skipped once a list is full, because the true first may be older.
List<Milestone> journeyMilestones({
  required List<AttendanceEntry> attendance,
  required List<PracticeLog> logs,
  required List<Observation> notes,
  int attendanceLimit = 200,
  int logLimit = 30,
}) {
  final List<Milestone> out = <Milestone>[];

  final List<AttendanceEntry> came =
      attendance.where((AttendanceEntry a) => a.status != 'absent').toList()
        ..sort(
          (AttendanceEntry a, AttendanceEntry b) => a.date.compareTo(b.date),
        );
  if (attendance.length < attendanceLimit) {
    for (final int n in _classMarks) {
      if (came.length < n) break;
      out.add((
        date: came[n - 1].date,
        title: n == 1 ? 'First class attended' : '$n classes attended',
        detail: came[n - 1].name,
        icon: Icons.event_available_outlined,
      ));
    }
  }

  final List<PracticeLog> sorted =
      logs.where((PracticeLog l) => l.minutes > 0).toList()
        ..sort((PracticeLog a, PracticeLog b) => a.date.compareTo(b.date));
  if (sorted.isNotEmpty && logs.length < logLimit) {
    out.add((
      date: sorted.first.date,
      title: 'First riyaz logged',
      detail: '${sorted.first.minutes} minutes of practice',
      icon: Icons.spa_outlined,
    ));
  }
  final Set<DateTime> days = <DateTime>{};
  for (final PracticeLog l in sorted) {
    final DateTime? d = DateTime.tryParse(l.date);
    if (d == null) continue;
    days.add(d);
    if (riyazStreak(days, d) == 7) {
      out.add((
        date: l.date,
        title: 'Seven days of riyaz in a row',
        detail: 'Practised every day for a week',
        icon: Icons.local_florist,
      ));
      break;
    }
  }

  for (final Observation o in notes) {
    if (o.text.trim().isEmpty) continue;
    out.add((
      date: o.date,
      title: 'Teacher note · ${o.area.label}',
      detail: o.text,
      icon: Icons.edit_note_outlined,
    ));
  }

  out.sort((Milestone a, Milestone b) => b.date.compareTo(a.date));
  return out;
}

/// WhatsApp message for sharing one milestone; the parent picks who gets it.
Uri milestoneShare(String firstName, Milestone m) =>
    Uri.https('wa.me', '/', <String, String>{
      'text':
          '🎵 $firstName’s music journey at SaMaVeDa Music Academy\n'
          '${m.title} · ${dayLabel(m.date)}'
          '${m.detail == null ? '' : '\n${m.detail}'}',
    });

/// Live journey for a real child: attendance, practice and teacher notes.
class ChildJourney extends StatelessWidget {
  const ChildJourney({
    super.key,
    required this.studentId,
    required this.firstName,
    required this.repository,
  });

  final String studentId;
  final String firstName;
  final FamilyRepository repository;

  @override
  Widget build(BuildContext context) {
    Widget load<T>(Stream<List<T>> s, Widget Function(List<T>) next) =>
        StreamBuilder<List<T>>(
          stream: s,
          builder: (BuildContext context, AsyncSnapshot<List<T>> x) {
            if (x.hasError) {
              return const _Note(
                "The journey couldn't be loaded. Check your connection and "
                'try again.',
              );
            }
            if (!x.hasData) return const SvSkeleton();
            return next(x.data!);
          },
        );
    return JourneyTimeline(
      firstName: firstName,
      body: load<AttendanceEntry>(
        repository.attendance(studentId, limit: 200),
        (List<AttendanceEntry> a) => load<PracticeLog>(
          repository.practiceLogs(studentId),
          (List<PracticeLog> l) => load<Observation>(
            repository.observations(studentId),
            (List<Observation> o) => JourneyList(
              firstName: firstName,
              milestones: journeyMilestones(attendance: a, logs: l, notes: o),
            ),
          ),
        ),
      ),
    );
  }
}

/// Page frame shared by the live and the preview journey.
class JourneyTimeline extends StatelessWidget {
  const JourneyTimeline({
    super.key,
    required this.firstName,
    required this.body,
  });

  final String firstName;
  final Widget body;

  @override
  Widget build(BuildContext context) => TpPage(
    back: true,
    children: <Widget>[
      TpHeader(
        title: '$firstName’s Musical Journey',
        subtitle: 'Milestones from classes, riyaz and teacher notes',
        size: 30,
      ),
      const SizedBox(height: SvSpace.s16),
      body,
    ],
  );
}

/// The milestones as a vertical timeline, each with a WhatsApp share.
/// [sample] marks preview content and turns sharing off.
class JourneyList extends StatelessWidget {
  const JourneyList({
    super.key,
    required this.firstName,
    required this.milestones,
    this.sample = false,
  });

  final String firstName;
  final List<Milestone> milestones;
  final bool sample;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    if (milestones.isEmpty) {
      return _Note(
        'No milestones yet. $firstName’s first class, first riyaz and '
        'teacher notes will appear here.',
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (int i = 0; i < milestones.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Column(
                  children: <Widget>[
                    Icon(
                      milestones[i].icon,
                      color: c.primary,
                      size: SvSpace.s24,
                    ),
                    if (i < milestones.length - 1)
                      Expanded(child: Container(width: 2, color: c.divider)),
                  ],
                ),
                const SizedBox(width: SvSpace.s12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: SvSpace.s20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          dayLabel(milestones[i].date),
                          style: SvType.caption.copyWith(
                            color: c.textSecondaryAa,
                          ),
                        ),
                        Text(
                          sample
                              ? '${milestones[i].title} (Sample)'
                              : milestones[i].title,
                          style: SvType.bodyBold.copyWith(color: c.textPrimary),
                        ),
                        if (milestones[i].detail != null)
                          Text(
                            milestones[i].detail!,
                            style: SvType.body.copyWith(
                              color: c.textSecondaryAa,
                            ),
                          ),
                        if (!sample)
                          SvTextAction(
                            label: 'Share on WhatsApp',
                            onPressed: () => ExternalLinks.open(
                              context,
                              milestoneShare(firstName, milestones[i]),
                              failure: 'WhatsApp could not be opened.',
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        if (sample)
          const _Note(
            'Sample milestones for this preview. Real milestones come from '
            'your child’s classes, riyaz and teacher notes.',
          ),
      ],
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => BpCard(
    sand: true,
    child: Text(text, style: Bp.sans(14, color: Bp.muted)),
  );
}
