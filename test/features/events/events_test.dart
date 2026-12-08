import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/features/admin/data/academy_repository.dart';
import 'package:hemanthreddy/features/events/events_data.dart';
import 'package:hemanthreddy/features/events/events_screens.dart';
import 'package:hemanthreddy/features/teacher/blueprint/tp_classes.dart'
    show dayKey;
import 'package:hemanthreddy/features/teacher/data/class_repository.dart';

import '../../helpers/test_app.dart';
import '../identity/identity_admin_test.dart' show app;
import '../teacher/teacher_classes_test.dart' show FakeClasses;

/// In-memory events, waitlist and leave for widget tests.
class FakeEvents implements EventsRepository {
  List<AcademyEvent> events = <AcademyEvent>[];
  Map<String, List<Performer>> performerList = <String, List<Performer>>{};
  Map<String, List<Rsvp>> rsvpList = <String, List<Rsvp>>{};
  List<WaitlistEntry> waitlist = <WaitlistEntry>[];
  List<LeaveRequest> leave = <LeaveRequest>[];
  AcademyFailure? failure;
  final List<String> calls = <String>[];

  Future<void> _call(String c) async {
    calls.add(c);
    if (failure case final AcademyFailure f) throw f;
  }

  @override
  Stream<List<AcademyEvent>> familyEvents(String g) => Stream.value(events);
  @override
  Stream<List<AcademyEvent>> studentEvents(String s) => Stream.value(events);
  @override
  Stream<List<AcademyEvent>> branchEvents(List<String> b) =>
      Stream.value(events);
  @override
  Stream<List<Performer>> performers(String e) =>
      Stream.value(performerList[e] ?? const <Performer>[]);
  @override
  Stream<Performer?> performer(String e, String s) => Stream.value(
    (performerList[e] ?? const <Performer>[])
        .where((Performer p) => p.studentId == s)
        .firstOrNull,
  );
  @override
  Stream<Rsvp?> myRsvp(String e, String g) =>
      Stream.value((rsvpList[e] ?? const <Rsvp>[]).firstOrNull);
  @override
  Stream<List<Rsvp>> rsvps(String e) =>
      Stream.value(rsvpList[e] ?? const <Rsvp>[]);
  @override
  Future<int> createEvent({
    required String name,
    required String type,
    required String date,
    required String time,
    required List<String> branchIds,
    required bool childrenPerform,
    String? venue,
  }) async {
    await _call('create $name $type $time ${branchIds.join(',')}');
    return 3;
  }

  @override
  Future<void> rsvp(String e, List<String> s, int g) =>
      _call('rsvp $e ${s.join(',')} $g');
  @override
  Future<void> proposePerformer(String e, String s, String p, String m) =>
      _call('propose $e $s $p $m');
  @override
  Future<void> confirmPerformer(String e, String s) => _call('confirm $e $s');
  @override
  Stream<List<WaitlistEntry>> branchWaitlist(List<String>? b) =>
      Stream.value(waitlist);
  @override
  Stream<List<BatchOption>> batches(List<String>? b) => Stream.value(
    const <BatchOption>[BatchOption('b1', 'Violin Beginners A', 'kondapur')],
  );
  @override
  Future<List<WaitlistEntry>> myWaitlist() async => waitlist;
  @override
  Future<void> addToWaitlist(String b, String n) => _call('wait $b $n');
  @override
  Future<void> offerPlace(String w, String d) => _call('offer $w');
  @override
  Future<void> answerOffer(String w, {required bool accept}) =>
      _call('answer $w $accept');
  @override
  Stream<List<LeaveRequest>> myLeave(String uid) => Stream.value(leave);
  @override
  Stream<List<LeaveRequest>> branchLeave(List<String>? b) =>
      Stream.value(leave);
  @override
  Future<int> requestLeave(String d, String r, String? n) async {
    await _call('leave $d $r ${n ?? '-'}');
    return 1;
  }

  @override
  Future<List<(String, String)>> branchTeachers(String b) async =>
      const <(String, String)>[('t2', 'Second teacher')];
  @override
  Future<void> decideLeave(String id, {String? coverUid}) =>
      _call('decide $id ${coverUid ?? 'decline'}');
}

AcademyEvent recital({
  List<String> students = const <String>['stu-testchild2'],
}) => AcademyEvent(
  id: 'e1',
  name: 'December Recital',
  type: 'recital',
  date: '2026-12-20',
  time: '17:00',
  branchIds: const <String>['kondapur'],
  childrenPerform: true,
  studentIds: students,
  families: 4,
);

void main() {
  test('waitlist hold matches the backend constant', () {
    final RegExpMatch? m = RegExp(r'const WAITLIST_HOLD_HOURS = (\d+);')
        .firstMatch(File('functions/index.js').readAsStringSync());
    expect(int.parse(m!.group(1)!), waitlistHoldHours);
  });

  testWidgets('family answers an event invitation with guests', (t) async {
    setViewport(t, logical: const Size(412, 1400));
    final FakeEvents ev = FakeEvents()..events = <AcademyEvent>[recital()];
    await t.pumpWidget(
      app(
        FamilyEvents(
          guardianId: 'gd',
          children: const <(String, String)>[
            ('stu-testchild2', 'Testchild Two'),
          ],
          repository: ev,
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('December Recital'), findsOneWidget);
    await t.tap(find.text('Answer the invitation'));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(ChoiceChip, '2'));
    await t.pump();
    await t.tap(find.text('We’re coming'));
    await t.pumpAndSettle();
    expect(ev.calls, <String>['rsvp e1 stu-testchild2 2']);
    expect(find.text('See you there.'), findsOneWidget);
  });

  testWidgets('family sees a confirmed performer, not a proposed one', (
    t,
  ) async {
    setViewport(t, logical: const Size(412, 1400));
    final FakeEvents ev = FakeEvents()
      ..events = <AcademyEvent>[recital()]
      ..performerList = <String, List<Performer>>{
        'e1': const <Performer>[
          Performer(
            studentId: 'stu-testchild2',
            studentName: 'Testchild Two',
            piece: 'Sarali 4',
            mode: 'solo',
            confirmed: false,
          ),
        ],
      };
    await t.pumpWidget(
      app(
        FamilyEvents(
          guardianId: 'gd',
          children: const <(String, String)>[
            ('stu-testchild2', 'Testchild Two'),
          ],
          repository: ev,
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.textContaining('Sarali 4'), findsNothing);
  });

  testWidgets('family accepts an open waitlist offer', (t) async {
    setViewport(t, logical: const Size(412, 1400));
    final DateTime now = DateTime(2026, 12, 8, 10);
    final FakeEvents ev = FakeEvents()
      ..waitlist = <WaitlistEntry>[
        WaitlistEntry(
          id: 'w1',
          childFirstName: 'Testchild Two',
          className: 'Violin Beginners A',
          status: 'offered',
          startDate: '2026-12-15',
          expiresAt: now.add(const Duration(hours: 40)).millisecondsSinceEpoch,
        ),
      ];
    await t.pumpWidget(app(FamilyWaitlist(repository: ev, now: now)));
    await t.pumpAndSettle();
    expect(find.textContaining('A place is offered'), findsOneWidget);
    await t.tap(find.text('Accept the place'));
    await t.pumpAndSettle();
    expect(ev.calls, <String>['answer w1 true']);
  });

  testWidgets('expired waitlist offer has no buttons and explains', (t) async {
    setViewport(t, logical: const Size(412, 1400));
    final DateTime now = DateTime(2026, 12, 8, 10);
    final FakeEvents ev = FakeEvents()
      ..waitlist = <WaitlistEntry>[
        WaitlistEntry(
          id: 'w1',
          childFirstName: 'Testchild Two',
          className: 'Violin Beginners A',
          status: 'offered',
          startDate: '2026-12-15',
          expiresAt: now
              .subtract(const Duration(hours: 1))
              .millisecondsSinceEpoch,
        ),
      ];
    await t.pumpWidget(app(FamilyWaitlist(repository: ev, now: now)));
    await t.pumpAndSettle();
    expect(find.text('The offer has expired.'), findsOneWidget);
    expect(find.text('Accept the place'), findsNothing);
  });

  testWidgets('teacher asks for leave on a class day', (t) async {
    setViewport(t, logical: const Size(412, 1600));
    final DateTime now = DateTime(2026, 12, 8, 9);
    final String day = dayKey(now.add(const Duration(days: 2)));
    final FakeEvents ev = FakeEvents();
    await t.pumpWidget(
      app(
        TeacherLeave(
          uid: 't1',
          now: now,
          classes: FakeClasses(<ClassSession>[
            ClassSession(
              id: 'b1_$day',
              name: 'Violin Beginners A',
              date: day,
              startTime: '17:00',
              durationMin: 45,
              branchId: 'kondapur',
              studentIds: const <String>['s1'],
            ),
          ]),
          repository: ev,
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.text('Ask for leave'));
    await t.pump();
    expect(find.text('Choose a day and a reason.'), findsOneWidget);
    await t.tap(find.byType(ChoiceChip).first);
    await t.tap(find.widgetWithText(ChoiceChip, 'Unwell'));
    await t.pump();
    await t.tap(find.text('Ask for leave'));
    await t.pumpAndSettle();
    expect(ev.calls, <String>['leave $day unwell -']);
  });

  testWidgets('teacher proposes a roster student for a recital', (t) async {
    setViewport(t, logical: const Size(412, 1400));
    final FakeEvents ev = FakeEvents()..events = <AcademyEvent>[recital()];
    await t.pumpWidget(
      app(
        TeacherPerformers(
          branches: const <String>['kondapur'],
          roster: const <String, RosterStudent>{
            'stu-testchild2': RosterStudent('stu-testchild2', 'Testchild Two'),
            'stu-other': RosterStudent('stu-other', 'Not invited'),
          },
          repository: ev,
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.text('Propose a student'));
    await t.pumpAndSettle();
    expect(find.text('Not invited'), findsNothing);
    await t.tap(find.widgetWithText(ChoiceChip, 'Testchild Two'));
    await t.enterText(find.byType(TextField), 'Sarali 4');
    await t.tap(find.widgetWithText(ChoiceChip, 'Solo'));
    await t.tap(find.text('Propose'));
    await t.pumpAndSettle();
    expect(ev.calls, <String>['propose e1 stu-testchild2 Sarali 4 solo']);
  });

  testWidgets('desk confirms a performer and sees RSVP totals', (t) async {
    setViewport(t, logical: const Size(412, 1400));
    final FakeEvents ev = FakeEvents()
      ..events = <AcademyEvent>[recital()]
      ..rsvpList = <String, List<Rsvp>>{
        'e1': const <Rsvp>[
          Rsvp(studentIds: <String>['stu-testchild2'], guestCount: 2),
        ],
      }
      ..performerList = <String, List<Performer>>{
        'e1': const <Performer>[
          Performer(
            studentId: 'stu-testchild2',
            studentName: 'Testchild Two',
            piece: 'Sarali 4',
            mode: 'solo',
            confirmed: false,
          ),
        ],
      };
    await t.pumpWidget(
      app(DeskEvents(branches: const <String>['kondapur'], repository: ev)),
    );
    await t.pumpAndSettle();
    expect(
      find.text('1 of 4 families answered · 1 children, 2 guests coming'),
      findsOneWidget,
    );
    await t.tap(find.text('Confirm'));
    await t.pumpAndSettle();
    expect(ev.calls, <String>['confirm e1 stu-testchild2']);
  });

  testWidgets('desk chooses a cover teacher for leave', (t) async {
    setViewport(t, logical: const Size(412, 1400));
    final FakeEvents ev = FakeEvents()
      ..leave = const <LeaveRequest>[
        LeaveRequest(
          id: 'l1',
          date: '2026-12-10',
          branchId: 'kondapur',
          status: 'requested',
          classNames: <String>['Violin Beginners A'],
        ),
      ];
    await t.pumpWidget(
      app(
        DeskLeave(
          branches: const <String>['kondapur'],
          isAdmin: false,
          repository: ev,
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.text('Choose cover'));
    await t.pumpAndSettle();
    await t.tap(find.text('Second teacher'));
    await t.pumpAndSettle();
    expect(ev.calls, <String>['decide l1 t2']);
    expect(
      find.text('Cover confirmed. The families are told.'),
      findsOneWidget,
    );
  });

  testWidgets('expired offer shown to the desk can be offered again', (
    t,
  ) async {
    setViewport(t, logical: const Size(412, 1400));
    final DateTime now = DateTime(2026, 12, 8, 10);
    final FakeEvents ev = FakeEvents()
      ..waitlist = <WaitlistEntry>[
        WaitlistEntry(
          id: 'w1',
          childFirstName: 'Testchild Two',
          className: 'Violin Beginners A',
          status: 'offered',
          startDate: '2026-12-15',
          expiresAt: now
              .subtract(const Duration(hours: 1))
              .millisecondsSinceEpoch,
        ),
      ];
    await t.pumpWidget(
      app(
        DeskWaitlist(
          branches: const <String>['kondapur'],
          isAdmin: false,
          repository: ev,
          now: now,
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('Offer expired'), findsOneWidget);
    await t.tap(find.text('Offer a place'));
    await t.pumpAndSettle();
    expect(ev.calls, <String>['offer w1']);
  });
}
