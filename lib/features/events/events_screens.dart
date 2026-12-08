import 'package:material_ui/material_ui.dart';

import '../admin/data/academy_repository.dart' show AcademyFailure;
import '../admin/presentation/admin_common.dart'
    show branchName, failureMessage;
import '../student/blueprint/bp_kit.dart';
import '../teacher/blueprint/tp_classes.dart' show dayKey, dayLabel, timeLabel;
import '../teacher/blueprint/tp_kit.dart';
import '../teacher/data/class_repository.dart';
import 'events_data.dart';

void _open(BuildContext context, Widget page) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

Widget _note(String text) => BpCard(
  sand: true,
  child: Text(text, style: Bp.sans(14, color: Bp.muted)),
);

const String _loadError =
    "This couldn't be loaded. Check your connection and try again.";

/// Runs [action]; shows [done] or the reason it failed.
Future<bool> _run(
  BuildContext context,
  Future<void> Function() action,
  String done, {
  Map<String, String> reasons = const <String, String>{},
}) async {
  final ScaffoldMessengerState m = ScaffoldMessenger.of(context);
  try {
    await action();
    m.showSnackBar(SnackBar(content: Text(done)));
    return true;
  } on AcademyFailure catch (f) {
    m.showSnackBar(
      SnackBar(content: Text(reasons[f.message] ?? failureMessage(f))),
    );
    return false;
  }
}

/// Stream list helper with loading, error and empty states.
Widget _streamList<T>(
  Stream<List<T>> stream,
  String empty,
  Widget Function(T) row,
) => StreamBuilder<List<T>>(
  stream: stream,
  builder: (BuildContext context, AsyncSnapshot<List<T>> s) {
    if (s.hasError) return _note(_loadError);
    if (!s.hasData) return const Center(child: CircularProgressIndicator());
    if (s.data!.isEmpty) return _note(empty);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (final T x in s.data!)
          Padding(padding: const EdgeInsets.only(bottom: 10), child: row(x)),
      ],
    );
  },
);

String _when(AcademyEvent e) =>
    '${dayLabel(e.date)} · ${timeLabel(e.time)}'
    '${e.venue == null ? ' · venue to confirm' : ' · ${e.venue}'}';

// ------------------------------------------------------------------ family

/// PX01: events the family is invited to; answer who is coming.
class FamilyEvents extends StatelessWidget {
  const FamilyEvents({
    super.key,
    required this.guardianId,
    required this.children,
    required this.repository,
  });

  final String guardianId;

  /// (studentId, first name).
  final List<(String, String)> children;
  final EventsRepository repository;

  @override
  Widget build(BuildContext context) => TpPage(
    back: true,
    children: <Widget>[
      const TpHeader(title: 'Events', size: 30),
      const SizedBox(height: 16),
      _streamList<AcademyEvent>(
        repository.familyEvents(guardianId),
        'No events yet. Recitals and workshops appear here when the academy '
        'plans them.',
        (AcademyEvent e) => BpCard(
          sand: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(e.name, style: Bp.serif(20)),
              Text(
                '${eventTypes[e.type] ?? e.type} · ${_when(e)}',
                style: Bp.sans(13, color: Bp.muted),
              ),
              for (final (String id, String name) in children)
                if (e.childrenPerform && e.studentIds.contains(id))
                  StreamBuilder<Performer?>(
                    stream: repository.performer(e.id, id),
                    builder: (_, AsyncSnapshot<Performer?> p) =>
                        p.data?.confirmed == true
                        ? Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              '$name performs: ${p.data!.piece}',
                              style: Bp.sans(
                                14,
                                weight: Bp.semi,
                                color: Bp.goldInk,
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
              const SizedBox(height: 10),
              StreamBuilder<Rsvp?>(
                stream: repository.myRsvp(e.id, guardianId),
                builder: (BuildContext context, AsyncSnapshot<Rsvp?> r) {
                  final Rsvp? a = r.data;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      if (a != null)
                        Text(
                          a.studentIds.isEmpty
                              ? 'You said you can’t come.'
                              : 'You said you’re coming'
                                    '${a.guestCount > 0 ? ' with ${a.guestCount} '
                                              '${a.guestCount == 1 ? 'guest' : 'guests'}' : ''}.',
                          style: Bp.sans(14, weight: Bp.semi),
                        ),
                      const SizedBox(height: 6),
                      BpButton(
                        a == null ? 'Answer the invitation' : 'Change answer',
                        outlined: true,
                        onPressed: () => showModalBottomSheet<void>(
                          context: context,
                          isScrollControlled: true,
                          showDragHandle: true,
                          builder: (_) => _RsvpSheet(
                            event: e,
                            children: <(String, String)>[
                              for (final (String, String) c in children)
                                if (e.studentIds.contains(c.$1)) c,
                            ],
                            repository: repository,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 8),
      Text(
        'Photo permission for events is asked separately once the academy '
        'approves its consent form.',
        style: Bp.sans(12, color: Bp.muted),
      ),
    ],
  );
}

class _RsvpSheet extends StatefulWidget {
  const _RsvpSheet({
    required this.event,
    required this.children,
    required this.repository,
  });

  final AcademyEvent event;
  final List<(String, String)> children;
  final EventsRepository repository;

  @override
  State<_RsvpSheet> createState() => _RsvpSheetState();
}

class _RsvpSheetState extends State<_RsvpSheet> {
  late final Set<String> _coming = <String>{
    for (final (String id, _) in widget.children) id,
  };
  int _guests = 0;
  bool _busy = false;

  Future<void> _save() async {
    setState(() => _busy = true);
    final NavigatorState nav = Navigator.of(context);
    final bool ok = await _run(
      context,
      () => widget.repository.rsvp(widget.event.id, _coming.toList(), _guests),
      _coming.isEmpty ? 'Thanks for letting us know.' : 'See you there.',
    );
    if (ok) nav.pop();
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(widget.event.name, style: Bp.serif(22)),
        const SizedBox(height: 12),
        Text('Who is coming?', style: Bp.sans(14, weight: Bp.semi)),
        Wrap(
          spacing: 8,
          children: <Widget>[
            for (final (String id, String name) in widget.children)
              FilterChip(
                label: Text(name),
                selected: _coming.contains(id),
                onSelected: (bool on) =>
                    setState(() => on ? _coming.add(id) : _coming.remove(id)),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text('Family guests', style: Bp.sans(14, weight: Bp.semi)),
        Wrap(
          spacing: 8,
          children: <Widget>[
            for (int n = 0; n <= 4; n++)
              ChoiceChip(
                label: Text('$n'),
                selected: _guests == n,
                onSelected: (_) => setState(() => _guests = n),
              ),
          ],
        ),
        const SizedBox(height: 16),
        BpButton(
          _busy
              ? 'Saving…'
              : (_coming.isEmpty ? 'We can’t come' : 'We’re coming'),
          onPressed: _busy ? null : _save,
        ),
      ],
    ),
  );
}

/// PX02/PX03: the family's own waitlist places and any offer to answer.
class FamilyWaitlist extends StatefulWidget {
  const FamilyWaitlist({super.key, required this.repository, this.now});

  final EventsRepository repository;
  final DateTime? now;

  @override
  State<FamilyWaitlist> createState() => _FamilyWaitlistState();
}

class _FamilyWaitlistState extends State<FamilyWaitlist> {
  late Future<List<WaitlistEntry>> _entries = widget.repository.myWaitlist();

  void _reload() {
    if (!mounted) return;
    setState(() {
      _entries = widget.repository.myWaitlist();
    });
  }

  Future<void> _answer(WaitlistEntry e, bool accept) async {
    await _run(
      context,
      () => widget.repository.answerOffer(e.id, accept: accept),
      accept
          ? 'Place accepted. The branch will confirm the start date.'
          : 'Offer declined.',
      reasons: const <String, String>{
        'offer-expired':
            'This offer has expired. Call the branch to ask about places.',
      },
    );
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    final int now = (widget.now ?? DateTime.now()).millisecondsSinceEpoch;
    return TpPage(
      back: true,
      children: <Widget>[
        const TpHeader(title: 'Waiting list', size: 30),
        const SizedBox(height: 16),
        FutureBuilder<List<WaitlistEntry>>(
          future: _entries,
          builder: (BuildContext context, AsyncSnapshot<List<WaitlistEntry>> s) {
            if (s.hasError) return _note(_loadError);
            if (!s.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            if (s.data!.isEmpty) {
              return _note(
                'You’re not on a waiting list. If a class is full, the branch '
                'can add your child.',
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (final WaitlistEntry e in s.data!) ...<Widget>[
                  BpCard(
                    sand: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          '${e.childFirstName} · ${e.className}',
                          style: Bp.sans(15, weight: Bp.semi),
                        ),
                        Text(switch (e.status) {
                          'waiting' => 'Number ${e.position} in the queue',
                          'offered' when e.offerOpen(now) =>
                            'A place is offered from '
                                '${dayLabel(e.startDate ?? '')}. Answer by '
                                '${dayLabel(dayKey(DateTime.fromMillisecondsSinceEpoch(e.expiresAt!)))}.',
                          'offered' || 'expired' => 'The offer has expired.',
                          'accepted' => 'You accepted the place.',
                          'declined' => 'You declined the place.',
                          _ => e.status,
                        }, style: Bp.sans(14)),
                        if (e.offerOpen(now)) ...<Widget>[
                          const SizedBox(height: 10),
                          BpButton(
                            'Accept the place',
                            onPressed: () => _answer(e, true),
                          ),
                          const SizedBox(height: 8),
                          BpButton(
                            'Decline',
                            outlined: true,
                            onPressed: () => _answer(e, false),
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
        ),
      ],
    );
  }
}

// ----------------------------------------------------------------- student

/// SX01: events the student is invited to, and whether they perform.
class StudentEvents extends StatelessWidget {
  const StudentEvents({
    super.key,
    required this.studentId,
    required this.repository,
  });

  final String studentId;
  final EventsRepository repository;

  @override
  Widget build(BuildContext context) => TpPage(
    back: true,
    children: <Widget>[
      const TpHeader(title: 'Events', size: 30),
      const SizedBox(height: 16),
      _streamList<AcademyEvent>(
        repository.studentEvents(studentId),
        'No events yet.',
        (AcademyEvent e) => BpCard(
          sand: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(e.name, style: Bp.serif(20)),
              Text(_when(e), style: Bp.sans(13, color: Bp.muted)),
              if (e.childrenPerform)
                StreamBuilder<Performer?>(
                  stream: repository.performer(e.id, studentId),
                  builder: (_, AsyncSnapshot<Performer?> p) =>
                      p.data?.confirmed == true
                      ? Text(
                          'You perform: ${p.data!.piece} '
                          '(${p.data!.mode == 'solo' ? 'solo' : 'with your group'})',
                          style: Bp.sans(
                            14,
                            weight: Bp.semi,
                            color: Bp.goldInk,
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
            ],
          ),
        ),
      ),
    ],
  );
}

// ----------------------------------------------------------------- teacher

/// TX01/TX02: ask for leave on a day with classes; see what the desk decided.
class TeacherLeave extends StatefulWidget {
  const TeacherLeave({
    super.key,
    required this.uid,
    required this.classes,
    required this.repository,
    this.now,
  });

  final String uid;
  final ClassRepository classes;
  final EventsRepository repository;
  final DateTime? now;

  @override
  State<TeacherLeave> createState() => _TeacherLeaveState();
}

class _TeacherLeaveState extends State<TeacherLeave> {
  String? _date;
  String? _reason;
  final TextEditingController _notes = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_date == null || _reason == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choose a day and a reason.')),
      );
      return;
    }
    setState(() => _busy = true);
    final bool ok = await _run(
      context,
      () => widget.repository.requestLeave(
        _date!,
        _reason!,
        _notes.text.trim().isEmpty ? null : _notes.text.trim(),
      ),
      'Leave requested. The branch plans cover and tells the families.',
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (ok) {
        _date = null;
        _reason = null;
        _notes.clear();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final DateTime today = widget.now ?? DateTime.now();
    return TpPage(
      back: true,
      children: <Widget>[
        const TpHeader(title: 'Leave', size: 30),
        const TpSection('Ask for a day off'),
        StreamBuilder<List<ClassSession>>(
          stream: widget.classes.sessions(
            widget.uid,
            dayKey(today),
            dayKey(today.add(const Duration(days: 21))),
          ),
          builder: (BuildContext context, AsyncSnapshot<List<ClassSession>> s) {
            final List<String> days = <String>{
              for (final ClassSession c in s.data ?? const <ClassSession>[])
                c.date,
            }.toList()..sort();
            if (s.hasData && days.isEmpty) {
              return _note('You have no classes in the next three weeks.');
            }
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final String d in days)
                  ChoiceChip(
                    label: Text(dayLabel(d)),
                    selected: _date == d,
                    onSelected: (_) => setState(() => _date = d),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        Text(
          'Reason (only the admin sees it)',
          style: Bp.sans(14, weight: Bp.semi),
        ),
        Wrap(
          spacing: 8,
          children: <Widget>[
            for (final (String id, String label) in const <(String, String)>[
              ('unwell', 'Unwell'),
              ('appointment', 'Appointment'),
              ('other', 'Other'),
            ])
              ChoiceChip(
                label: Text(label),
                selected: _reason == id,
                onSelected: (_) => setState(() => _reason = id),
              ),
          ],
        ),
        TextField(
          controller: _notes,
          maxLength: 500,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Notes for the cover teacher (optional)',
          ),
        ),
        BpButton(
          _busy ? 'Sending…' : 'Ask for leave',
          onPressed: _busy ? null : _send,
        ),
        const TpSection('Your requests'),
        _streamList<LeaveRequest>(
          widget.repository.myLeave(widget.uid),
          'No leave requests.',
          (LeaveRequest l) => BpCard(
            sand: true,
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    '${dayLabel(l.date)} · ${l.classNames.length} '
                    '${l.classNames.length == 1 ? 'class' : 'classes'}',
                    style: Bp.sans(15, weight: Bp.semi),
                  ),
                ),
                TpPill(
                  switch (l.status) {
                    'covered' => 'Cover arranged',
                    'declined' => 'Declined',
                    _ => 'Waiting',
                  },
                  color: l.status == 'covered' ? Bp.success : Bp.goldInk,
                  fill: l.status == 'covered' ? Bp.successFill : Bp.white,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// TX04: propose students to perform. Only confirmed performers are told.
class TeacherPerformers extends StatelessWidget {
  const TeacherPerformers({
    super.key,
    required this.branches,
    required this.roster,
    required this.repository,
  });

  final List<String> branches;
  final Map<String, RosterStudent> roster;
  final EventsRepository repository;

  @override
  Widget build(BuildContext context) => TpPage(
    back: true,
    children: <Widget>[
      const TpHeader(title: 'Recital performers', size: 30),
      const SizedBox(height: 8),
      Text(
        'Propose your students. The branch confirms; students who aren’t '
        'chosen are never told.',
        style: Bp.sans(13, color: Bp.muted),
      ),
      const SizedBox(height: 16),
      _streamList<AcademyEvent>(
        repository
            .branchEvents(branches)
            .map(
              (List<AcademyEvent> l) =>
                  l.where((AcademyEvent e) => e.childrenPerform).toList(),
            ),
        'No recitals planned.',
        (AcademyEvent e) => BpCard(
          sand: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(e.name, style: Bp.serif(20)),
              Text(_when(e), style: Bp.sans(13, color: Bp.muted)),
              StreamBuilder<List<Performer>>(
                stream: repository.performers(e.id),
                builder: (_, AsyncSnapshot<List<Performer>> p) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    for (final Performer x in p.data ?? const <Performer>[])
                      Text(
                        '${x.studentName}: ${x.piece} · '
                        '${x.confirmed ? 'confirmed' : 'proposed'}',
                        style: Bp.sans(13),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              BpButton(
                'Propose a student',
                outlined: true,
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  showDragHandle: true,
                  builder: (_) => _ProposeSheet(
                    event: e,
                    students: <RosterStudent>[
                      for (final RosterStudent r in roster.values)
                        if (e.studentIds.contains(r.id)) r,
                    ],
                    repository: repository,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

class _ProposeSheet extends StatefulWidget {
  const _ProposeSheet({
    required this.event,
    required this.students,
    required this.repository,
  });

  final AcademyEvent event;
  final List<RosterStudent> students;
  final EventsRepository repository;

  @override
  State<_ProposeSheet> createState() => _ProposeSheetState();
}

class _ProposeSheetState extends State<_ProposeSheet> {
  String? _student;
  String _mode = 'group';
  final TextEditingController _piece = TextEditingController();

  @override
  void dispose() {
    _piece.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_student == null || _piece.text.trim().length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choose a student and write the piece.')),
      );
      return;
    }
    final NavigatorState nav = Navigator.of(context);
    final bool ok = await _run(
      context,
      () => widget.repository.proposePerformer(
        widget.event.id,
        _student!,
        _piece.text.trim(),
        _mode,
      ),
      'Proposed. The branch confirms performers.',
    );
    if (ok) nav.pop();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      20,
      0,
      20,
      20 + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text('Propose a performer', style: Bp.serif(22)),
        const SizedBox(height: 8),
        if (widget.students.isEmpty)
          _note('None of your students are invited to this event.'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final RosterStudent r in widget.students)
              ChoiceChip(
                label: Text(r.name),
                selected: _student == r.id,
                onSelected: (_) => setState(() => _student = r.id),
              ),
          ],
        ),
        TextField(
          controller: _piece,
          maxLength: 80,
          decoration: const InputDecoration(labelText: 'Piece'),
        ),
        Wrap(
          spacing: 8,
          children: <Widget>[
            for (final String m in <String>['group', 'solo'])
              ChoiceChip(
                label: Text(m == 'solo' ? 'Solo' : 'With the group'),
                selected: _mode == m,
                onSelected: (_) => setState(() => _mode = m),
              ),
          ],
        ),
        const SizedBox(height: 12),
        BpButton('Propose', onPressed: _send),
      ],
    ),
  );
}

// -------------------------------------------------------------------- desk

/// AX01–AX03: create events, see answers, confirm performers.
class DeskEvents extends StatelessWidget {
  const DeskEvents({
    super.key,
    required this.branches,
    required this.repository,
  });

  final List<String> branches;
  final EventsRepository repository;

  @override
  Widget build(BuildContext context) => TpPage(
    back: true,
    children: <Widget>[
      const TpHeader(title: 'Events', size: 30),
      const SizedBox(height: 12),
      BpButton(
        'New event',
        onPressed: () => _open(
          context,
          EventForm(branches: branches, repository: repository),
        ),
      ),
      const SizedBox(height: 16),
      _streamList<AcademyEvent>(
        repository.branchEvents(branches),
        'No events yet.',
        (AcademyEvent e) => BpCard(
          sand: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(e.name, style: Bp.serif(20)),
              Text(
                '${_when(e)} · ${e.branchIds.map(branchName).join(', ')}',
                style: Bp.sans(13, color: Bp.muted),
              ),
              StreamBuilder<List<Rsvp>>(
                stream: repository.rsvps(e.id),
                builder: (_, AsyncSnapshot<List<Rsvp>> r) {
                  final List<Rsvp> all = r.data ?? const <Rsvp>[];
                  final int kids = all.fold(
                    0,
                    (int n, Rsvp x) => n + x.studentIds.length,
                  );
                  final int guests = all.fold(
                    0,
                    (int n, Rsvp x) => n + x.guestCount,
                  );
                  return Text(
                    '${all.length} of ${e.families} families answered · '
                    '$kids children, $guests guests coming',
                    style: Bp.sans(13, weight: Bp.semi),
                  );
                },
              ),
              if (e.childrenPerform)
                StreamBuilder<List<Performer>>(
                  stream: repository.performers(e.id),
                  builder:
                      (
                        BuildContext context,
                        AsyncSnapshot<List<Performer>> p,
                      ) => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          for (final Performer x
                              in p.data ?? const <Performer>[])
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    '${x.studentName}: ${x.piece}',
                                    style: Bp.sans(13),
                                  ),
                                ),
                                if (x.confirmed)
                                  const TpPill(
                                    'Confirmed',
                                    color: Bp.success,
                                    fill: Bp.successFill,
                                  )
                                else
                                  TextButton(
                                    onPressed: () => _run(
                                      context,
                                      () => repository.confirmPerformer(
                                        e.id,
                                        x.studentId,
                                      ),
                                      '${x.studentName} confirmed.',
                                    ),
                                    child: const Text('Confirm'),
                                  ),
                              ],
                            ),
                        ],
                      ),
                ),
            ],
          ),
        ),
      ),
    ],
  );
}

class EventForm extends StatefulWidget {
  const EventForm({
    super.key,
    required this.branches,
    required this.repository,
    this.today,
  });

  final List<String> branches;
  final EventsRepository repository;
  final DateTime? today;

  @override
  State<EventForm> createState() => _EventFormState();
}

class _EventFormState extends State<EventForm> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _venue = TextEditingController();
  String _type = 'recital';
  late final Set<String> _branches = <String>{...widget.branches.take(1)};
  late DateTime _date = (widget.today ?? DateTime.now()).add(
    const Duration(days: 14),
  );
  TimeOfDay _time = const TimeOfDay(hour: 17, minute: 0);
  bool _perform = true;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _venue.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_name.text.trim().length < 3 || _branches.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Give the event a name and a branch.')),
      );
      return;
    }
    setState(() => _busy = true);
    final NavigatorState nav = Navigator.of(context);
    final ScaffoldMessengerState m = ScaffoldMessenger.of(context);
    try {
      final int n = await widget.repository.createEvent(
        name: _name.text.trim(),
        type: _type,
        date: dayKey(_date),
        time:
            '${_time.hour.toString().padLeft(2, '0')}:${_time.minute.toString().padLeft(2, '0')}',
        branchIds: _branches.toList(),
        childrenPerform: _perform,
        venue: _venue.text.trim().isEmpty ? null : _venue.text.trim(),
      );
      nav.pop();
      m.showSnackBar(
        SnackBar(
          content: Text(
            'Event created. $n ${n == 1 ? 'family' : 'families'} invited.',
          ),
        ),
      );
    } on AcademyFailure catch (f) {
      m.showSnackBar(SnackBar(content: Text(failureMessage(f))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => TpPage(
    back: true,
    bottom: BpButton(
      _busy ? 'Saving…' : 'Create and invite families',
      onPressed: _busy ? null : _save,
    ),
    children: <Widget>[
      const TpHeader(title: 'New event', size: 28),
      TextField(
        controller: _name,
        maxLength: 80,
        decoration: const InputDecoration(labelText: 'Name'),
      ),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: <Widget>[
          for (final MapEntry<String, String> t in eventTypes.entries)
            ChoiceChip(
              label: Text(t.value),
              selected: _type == t.key,
              onSelected: (_) => setState(() => _type = t.key),
            ),
        ],
      ),
      const SizedBox(height: 12),
      Wrap(
        spacing: 8,
        children: <Widget>[
          for (final String b in widget.branches)
            FilterChip(
              label: Text(branchName(b)),
              selected: _branches.contains(b),
              onSelected: (bool on) =>
                  setState(() => on ? _branches.add(b) : _branches.remove(b)),
            ),
        ],
      ),
      const SizedBox(height: 12),
      BpButton(
        'Date: ${dayLabel(dayKey(_date))}',
        outlined: true,
        onPressed: () async {
          final DateTime? d = await showDatePicker(
            context: context,
            initialDate: _date,
            firstDate: widget.today ?? DateTime.now(),
            lastDate: DateTime.now().add(const Duration(days: 365)),
          );
          if (d != null) setState(() => _date = d);
        },
      ),
      const SizedBox(height: 8),
      BpButton(
        'Time: ${_time.format(context)}',
        outlined: true,
        onPressed: () async {
          final TimeOfDay? t = await showTimePicker(
            context: context,
            initialTime: _time,
          );
          if (t != null) setState(() => _time = t);
        },
      ),
      TextField(
        controller: _venue,
        maxLength: 120,
        decoration: const InputDecoration(
          labelText: 'Venue (leave empty if not confirmed yet)',
        ),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        value: _perform,
        onChanged: (bool v) => setState(() => _perform = v),
        title: const Text('Students perform'),
        subtitle: const Text('Teachers can propose performers'),
      ),
    ],
  );
}

/// AX04/AX05: the branch waitlist; offer a place for [waitlistHoldHours].
class DeskWaitlist extends StatelessWidget {
  const DeskWaitlist({
    super.key,
    required this.branches,
    required this.isAdmin,
    required this.repository,
    this.now,
  });

  final List<String> branches;
  final bool isAdmin;
  final EventsRepository repository;
  final DateTime? now;

  Future<void> _add(BuildContext context) async {
    final List<BatchOption> classes = await repository
        .batches(isAdmin ? null : branches)
        .first;
    if (!context.mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _AddWaitSheet(classes: classes, repository: repository),
    );
  }

  @override
  Widget build(BuildContext context) {
    final DateTime today = now ?? DateTime.now();
    final int at = today.millisecondsSinceEpoch;
    return TpPage(
      back: true,
      children: <Widget>[
        const TpHeader(title: 'Waiting list', size: 30),
        const SizedBox(height: 8),
        Text(
          'First names only. An offer lasts $waitlistHoldHours hours; after that, offer the '
          'place to the next family.',
          style: Bp.sans(13, color: Bp.muted),
        ),
        const SizedBox(height: 12),
        BpButton('Add to the waiting list', onPressed: () => _add(context)),
        const SizedBox(height: 16),
        _streamList<WaitlistEntry>(
          repository.branchWaitlist(isAdmin ? null : branches),
          'Nobody is waiting.',
          (WaitlistEntry e) => BpCard(
            sand: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  '${e.childFirstName} · ${e.className}',
                  style: Bp.sans(15, weight: Bp.semi),
                ),
                Text(switch (e.status) {
                  'offered' when e.offerOpen(at) =>
                    'Offered, answer due ${dayLabel(dayKey(DateTime.fromMillisecondsSinceEpoch(e.expiresAt!)))}',
                  'offered' || 'expired' => 'Offer expired',
                  'accepted' => 'Accepted — enrol in the class',
                  'declined' => 'Declined',
                  _ => 'Waiting',
                }, style: Bp.sans(13, color: Bp.muted)),
                if (e.status == 'waiting' ||
                    e.status == 'declined' ||
                    e.status == 'expired' ||
                    (e.status == 'offered' && !e.offerOpen(at)))
                  TextButton(
                    onPressed: () => _run(
                      context,
                      () => repository.offerPlace(
                        e.id,
                        dayKey(today.add(const Duration(days: 7))),
                      ),
                      'Place offered to ${e.childFirstName}’s family for $waitlistHoldHours hours.',
                    ),
                    child: const Text('Offer a place'),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _AddWaitSheet extends StatefulWidget {
  const _AddWaitSheet({required this.classes, required this.repository});
  final List<BatchOption> classes;
  final EventsRepository repository;

  @override
  State<_AddWaitSheet> createState() => _AddWaitSheetState();
}

class _AddWaitSheetState extends State<_AddWaitSheet> {
  String? _batch;
  final TextEditingController _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      20,
      0,
      20,
      20 + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text('Add to the waiting list', style: Bp.serif(22)),
        if (widget.classes.isEmpty) _note('No classes at your branches yet.'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final BatchOption b in widget.classes)
              ChoiceChip(
                label: Text('${b.name} · ${branchName(b.branchId)}'),
                selected: _batch == b.id,
                onSelected: (_) => setState(() => _batch = b.id),
              ),
          ],
        ),
        TextField(
          controller: _name,
          maxLength: 40,
          decoration: const InputDecoration(labelText: 'Child’s first name'),
        ),
        BpButton(
          'Add',
          onPressed: () async {
            if (_batch == null || _name.text.trim().isEmpty) return;
            final NavigatorState nav = Navigator.of(context);
            final bool ok = await _run(
              context,
              () => widget.repository.addToWaitlist(_batch!, _name.text.trim()),
              'Added to the waiting list.',
            );
            if (ok) nav.pop();
          },
        ),
      ],
    ),
  );
}

/// AX06/AX07: leave requests; choose a cover teacher or decline.
class DeskLeave extends StatelessWidget {
  const DeskLeave({
    super.key,
    required this.branches,
    required this.isAdmin,
    required this.repository,
  });

  final List<String> branches;
  final bool isAdmin;
  final EventsRepository repository;

  Future<void> _cover(BuildContext context, LeaveRequest l) async {
    final List<(String, String)> teachers;
    try {
      teachers = await repository.branchTeachers(l.branchId);
    } on AcademyFailure catch (f) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(failureMessage(f))));
      }
      return;
    }
    if (!context.mounted) return;
    final String? uid = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext c) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        children: <Widget>[
          Text('Who covers ${dayLabel(l.date)}?', style: Bp.serif(22)),
          for (final (String id, String label) in teachers)
            ListTile(title: Text(label), onTap: () => Navigator.pop(c, id)),
        ],
      ),
    );
    if (uid == null || !context.mounted) return;
    await _run(
      context,
      () => repository.decideLeave(l.id, coverUid: uid),
      'Cover confirmed. The families are told.',
    );
  }

  @override
  Widget build(BuildContext context) => TpPage(
    back: true,
    children: <Widget>[
      const TpHeader(title: 'Leave and cover', size: 30),
      const SizedBox(height: 8),
      Text(
        'Families hear about a change only when you confirm the cover.',
        style: Bp.sans(13, color: Bp.muted),
      ),
      const SizedBox(height: 16),
      _streamList<LeaveRequest>(
        repository.branchLeave(isAdmin ? null : branches),
        'No leave requests.',
        (LeaveRequest l) => BpCard(
          sand: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                '${dayLabel(l.date)} · ${branchName(l.branchId)}',
                style: Bp.sans(15, weight: Bp.semi),
              ),
              for (final String c in l.classNames)
                Text(c, style: Bp.sans(13, color: Bp.muted)),
              if (l.notesForCover case final String n)
                Text('Notes for cover: $n', style: Bp.sans(13)),
              const SizedBox(height: 8),
              if (l.status == 'requested') ...<Widget>[
                BpButton('Choose cover', onPressed: () => _cover(context, l)),
                const SizedBox(height: 8),
                BpButton(
                  'Decline',
                  outlined: true,
                  onPressed: () => _run(
                    context,
                    () => repository.decideLeave(l.id),
                    'Leave declined.',
                  ),
                ),
              ] else
                Text(
                  l.status == 'covered' ? 'Cover arranged' : 'Declined',
                  style: Bp.sans(13, weight: Bp.semi),
                ),
            ],
          ),
        ),
      ),
    ],
  );
}
