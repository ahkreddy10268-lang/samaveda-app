import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';

import '../admin/data/academy_repository.dart' show AcademyFailure;
import '../admin/presentation/admin_common.dart' show failureMessage;
import '../student/blueprint/bp_kit.dart';
import '../teacher/blueprint/tp_classes.dart' show dayKey, dayLabel, timeLabel;
import '../teacher/blueprint/tp_kit.dart';
import 'family_repository.dart';

// D90 step 4: a parent tells the teacher about an absence (PE03, 10-second
// undo PE05) or running late (PE04), and asks for a make-up class (PE07/08).

const List<String> _weekdays = <String>[
  'mon',
  'tue',
  'wed',
  'thu',
  'fri',
  'sat',
  'sun',
];

/// One upcoming class meeting worked out from an enrolment.
typedef Upcoming = ({Enrolment enrolment, String date});

/// The next [max] class meetings within [days] days of [now], soonest first.
/// Session ids are `${batchId}_${date}` on the server too.
List<Upcoming> upcomingClasses(
  List<Enrolment> enrolments,
  DateTime now, {
  int days = 14,
  int max = 6,
}) {
  final List<Upcoming> out = <Upcoming>[];
  for (int i = 0; i < days; i++) {
    final DateTime d = DateTime(now.year, now.month, now.day + i);
    final String wd = _weekdays[d.weekday - 1];
    final List<Enrolment> on =
        enrolments.where((Enrolment e) => e.days.contains(wd)).toList()..sort(
          (Enrolment a, Enrolment b) => a.startTime.compareTo(b.startTime),
        );
    for (final Enrolment e in on) {
      out.add((enrolment: e, date: dayKey(d)));
    }
  }
  return out.take(max).toList();
}

String sessionIdOf(Upcoming u) => '${u.enrolment.batchId}_${u.date}';

/// PE03/PE04: the child's next classes, each with "Can't come" and, on the
/// day, "Running late".
class ComingUp extends StatelessWidget {
  const ComingUp({
    super.key,
    required this.studentId,
    required this.firstName,
    required this.enrolments,
    required this.repository,
    required this.now,
  });

  final String studentId;
  final String firstName;
  final List<Enrolment> enrolments;
  final FamilyRepository repository;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final List<Upcoming> next = upcomingClasses(enrolments, now);
    if (next.isEmpty) return const SizedBox.shrink();
    final String today = dayKey(now);
    return StreamBuilder<List<AbsenceNote>>(
      stream: repository.absences(studentId),
      builder: (BuildContext context, AsyncSnapshot<List<AbsenceNote>> s) {
        final Set<String> away = <String>{
          for (final AbsenceNote a in s.data ?? const <AbsenceNote>[])
            a.sessionId,
        };
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const TpSection('Coming up'),
            for (final Upcoming u in next) ...<Widget>[
              BpCard(
                sand: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 8,
                      runSpacing: 6,
                      children: <Widget>[
                        Text(
                          '${u.date == today ? 'Today' : dayLabel(u.date)} · '
                          '${timeLabel(u.enrolment.startTime)}',
                          style: Bp.sans(15, weight: Bp.semi),
                        ),
                        if (away.contains(sessionIdOf(u)))
                          const TpPill(
                            'Teacher told',
                            color: Bp.danger,
                            fill: Bp.dangerFill,
                          ),
                      ],
                    ),
                    Text(u.enrolment.name, style: Bp.sans(13, color: Bp.muted)),
                    if (!away.contains(sessionIdOf(u))) ...<Widget>[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: <Widget>[
                          SizedBox(
                            width: 150,
                            child: BpButton(
                              "Can't come",
                              outlined: true,
                              onPressed: () => _absent(context, u),
                            ),
                          ),
                          if (u.date == today)
                            SizedBox(
                              width: 150,
                              child: BpButton(
                                'Running late',
                                outlined: true,
                                onPressed: () => _late(context, u),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
          ],
        );
      },
    );
  }

  Future<void> _absent(BuildContext context, Upcoming u) async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final bool? sent = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _AbsenceSheet(
        studentId: studentId,
        firstName: firstName,
        upcoming: u,
        repository: repository,
      ),
    );
    if (sent != true) return;
    messenger.showSnackBar(
      SnackBar(
        content: const Text('Absence sent to the teacher.'),
        duration: const Duration(seconds: 10),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () async {
            try {
              await repository.undoAbsence(studentId, sessionIdOf(u));
              messenger.showSnackBar(
                const SnackBar(content: Text('Absence withdrawn.')),
              );
            } on AcademyFailure catch (f) {
              messenger.showSnackBar(
                SnackBar(
                  content: Text(
                    f.message == 'undo-expired'
                        ? 'Too late to undo. Call the branch to change it.'
                        : failureMessage(f),
                  ),
                ),
              );
            }
          },
        ),
      ),
    );
  }

  Future<void> _late(BuildContext context, Upcoming u) async {
    final void Function(String) toast = svToaster(context);
    final int? minutes = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (_) => _LateSheet(firstName: firstName),
    );
    if (minutes == null) return;
    try {
      await repository.reportLate(studentId, sessionIdOf(u), minutes);
      toast('The teacher knows $firstName is $minutes min late.');
    } on AcademyFailure catch (f) {
      toast(failureMessage(f));
    }
  }
}

class _AbsenceSheet extends StatefulWidget {
  const _AbsenceSheet({
    required this.studentId,
    required this.firstName,
    required this.upcoming,
    required this.repository,
  });

  final String studentId;
  final String firstName;
  final Upcoming upcoming;
  final FamilyRepository repository;

  @override
  State<_AbsenceSheet> createState() => _AbsenceSheetState();
}

class _AbsenceSheetState extends State<_AbsenceSheet> {
  AbsenceReason? _reason;
  bool _makeup = false;
  bool _sending = false;
  String? _error;

  Future<void> _send() async {
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await widget.repository.reportAbsence(
        studentId: widget.studentId,
        sessionId: sessionIdOf(widget.upcoming),
        reason: _reason,
        wantsMakeup: _makeup,
      );
      if (mounted) Navigator.of(context).pop(true);
    } on AcademyFailure catch (f) {
      if (mounted) setState(() => _error = failureMessage(f));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      SvSpace.s20,
      SvSpace.s0,
      SvSpace.s20,
      SvSpace.s20,
    ),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text('${widget.firstName} can’t come', style: Bp.serif(24)),
          ),
          Text(
            '${widget.upcoming.enrolment.name} · ${dayLabel(widget.upcoming.date)}',
            style: Bp.sans(14, color: Bp.muted),
          ),
          const SizedBox(height: SvSpace.s16),
          Text('Reason (optional)', style: Bp.sans(14, weight: Bp.semi)),
          const SizedBox(height: SvSpace.s8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final AbsenceReason r in AbsenceReason.values)
                ChoiceChip(
                  label: Text(r.label),
                  selected: _reason == r,
                  onSelected: _sending
                      ? null
                      : (bool on) => setState(() => _reason = on ? r : null),
                ),
            ],
          ),
          const SizedBox(height: SvSpace.s8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _makeup,
            onChanged: _sending
                ? null
                : (bool v) => setState(() => _makeup = v),
            title: Text(
              'Ask for a make-up class',
              style: Bp.sans(15, weight: Bp.semi),
            ),
            subtitle: Text(
              'You can choose a time after the class.',
              style: Bp.sans(13, color: Bp.muted),
            ),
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
            _sending ? 'Sending…' : 'Tell the teacher',
            onPressed: _sending ? null : _send,
          ),
        ],
      ),
    ),
  );
}

class _LateSheet extends StatelessWidget {
  const _LateSheet({required this.firstName});
  final String firstName;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      SvSpace.s20,
      SvSpace.s0,
      SvSpace.s20,
      SvSpace.s20,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text('How late will $firstName be?', style: Bp.serif(24)),
        ),
        const SizedBox(height: SvSpace.s16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final int m in <int>[5, 10, 15, 20])
              ActionChip(
                label: Text('$m min'),
                onPressed: () => Navigator.of(context).pop(m),
              ),
          ],
        ),
      ],
    ),
  );
}

/// PE07: open places in other classes of the same course at the branch.
class MakeupPage extends StatefulWidget {
  const MakeupPage({
    super.key,
    required this.studentId,
    required this.missed,
    required this.repository,
  });

  final String studentId;
  final AttendanceEntry missed;
  final FamilyRepository repository;

  @override
  State<MakeupPage> createState() => _MakeupPageState();
}

class _MakeupPageState extends State<MakeupPage> {
  late Future<List<MakeupSlot>> _slots = _load();
  String? _sending;
  String? _error;

  Future<List<MakeupSlot>> _load() =>
      widget.repository.makeupSlots(widget.studentId, widget.missed.sessionId);

  Future<void> _ask(MakeupSlot slot) async {
    setState(() {
      _sending = slot.sessionId;
      _error = null;
    });
    final void Function(String) toast = svToaster(context);
    final NavigatorState nav = Navigator.of(context);
    try {
      await widget.repository.requestMakeup(
        widget.studentId,
        widget.missed.sessionId,
        slot.sessionId,
      );
      nav.pop();
      toast('Make-up requested. The branch will confirm it.');
    } on AcademyFailure catch (f) {
      if (mounted) setState(() => _error = failureMessage(f));
    } finally {
      if (mounted) setState(() => _sending = null);
    }
  }

  Widget _note(String text) => BpCard(
    sand: true,
    child: Text(text, style: Bp.sans(14, color: Bp.muted)),
  );

  @override
  Widget build(BuildContext context) => TpPage(
    back: true,
    children: <Widget>[
      TpHeader(
        title: 'Make-up class',
        subtitle:
            'For ${widget.missed.name} on ${dayLabel(widget.missed.date)}',
        size: 30,
      ),
      const SizedBox(height: SvSpace.s12),
      Text(
        'Classes of the same course at your branch with a free place, '
        'in the next three weeks.',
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
      FutureBuilder<List<MakeupSlot>>(
        future: _slots,
        builder: (BuildContext context, AsyncSnapshot<List<MakeupSlot>> s) {
          if (s.hasError) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _note("Times couldn't be loaded. Check your connection."),
                const SizedBox(height: SvSpace.s12),
                BpButton(
                  'Try again',
                  outlined: true,
                  onPressed: () => setState(() => _slots = _load()),
                ),
              ],
            );
          }
          if (!s.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (s.data!.isEmpty) {
            return _note(
              'No free places in the next three weeks. Call the branch and '
              'they’ll find a time with you.',
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (final MakeupSlot slot in s.data!) ...<Widget>[
                BpCard(
                  sand: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        '${dayLabel(slot.date)} · ${timeLabel(slot.startTime)}',
                        style: Bp.sans(15, weight: Bp.semi),
                      ),
                      Text(
                        '${slot.name} · ${slot.placesLeft} '
                        '${slot.placesLeft == 1 ? 'place' : 'places'} left',
                        style: Bp.sans(13, color: Bp.muted),
                      ),
                      const SizedBox(height: 10),
                      BpButton(
                        _sending == slot.sessionId
                            ? 'Asking…'
                            : 'Ask for this class',
                        outlined: true,
                        onPressed: _sending == null ? () => _ask(slot) : null,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ],
          );
        },
      ),
    ],
  );
}

/// The child's make-up requests and what the branch decided.
class MakeupList extends StatelessWidget {
  const MakeupList({super.key, required this.makeups});
  final List<Makeup> makeups;

  @override
  Widget build(BuildContext context) {
    if (makeups.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const TpSection('Make-up classes'),
        for (final Makeup m in makeups) ...<Widget>[
          BpCard(
            sand: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 8,
                  runSpacing: 6,
                  children: <Widget>[
                    Text(
                      '${dayLabel(m.date)} · ${timeLabel(m.startTime)}',
                      style: Bp.sans(15, weight: Bp.semi),
                    ),
                    switch (m.status) {
                      'confirmed' => const TpPill(
                        'Confirmed',
                        color: Bp.success,
                        fill: Bp.successFill,
                      ),
                      'declined' => const TpPill(
                        'Not possible',
                        color: Bp.danger,
                        fill: Bp.dangerFill,
                      ),
                      _ => const TpPill(
                        'Waiting for the branch',
                        color: Bp.goldInk,
                        fill: Bp.white,
                      ),
                    },
                  ],
                ),
                Text(
                  '${m.className} · for ${dayLabel(m.missedDate)}',
                  style: Bp.sans(13, color: Bp.muted),
                ),
                if (m.note case final String note) ...<Widget>[
                  const SizedBox(height: 6),
                  Text('Branch: $note', style: Bp.sans(13)),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}
