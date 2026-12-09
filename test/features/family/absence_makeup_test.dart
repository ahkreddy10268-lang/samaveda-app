import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/features/admin/data/academy_records.dart';
import 'package:hemanthreddy/features/admin/presentation/admin_makeups.dart';
import 'package:hemanthreddy/features/admin/presentation/admin_shell.dart';
import 'package:hemanthreddy/features/family/child_absence.dart';
import 'package:hemanthreddy/features/family/child_schedule.dart';
import 'package:hemanthreddy/features/family/family_repository.dart';
import 'package:hemanthreddy/features/teacher/data/class_repository.dart';
import 'package:hemanthreddy/features/teacher/presentation/teacher_home.dart';

import '../../helpers/fake_family.dart';
import '../../helpers/test_app.dart';
import '../identity/identity_admin_test.dart'
    show FakeIdentity, FakeRepo, app, staff;
import '../teacher/teacher_classes_test.dart' show FakeClasses, teacher;
import 'child_schedule_test.dart' show violin;

const AttendanceEntry missed = AttendanceEntry(
  sessionId: 'b1_2026-12-08',
  name: 'Violin Beginners A',
  date: '2026-12-08',
  status: 'absent',
);

Widget page(FakeFamily r, DateTime today, {bool student = false}) => app(
  ChildSchedule(
    studentId: 'stu-testchild2',
    firstName: 'Testchild Two',
    repository: r,
    forStudent: student,
    today: today,
  ),
);

Future<void> tapText(WidgetTester t, String text) async {
  await t.ensureVisible(find.text(text).first);
  await t.pumpAndSettle();
  await t.tap(find.text(text).first);
  await t.pumpAndSettle();
}

void main() {
  test('upcoming classes come from the enrolment days', () {
    final List<Upcoming> next = upcomingClasses(
      const <Enrolment>[violin],
      DateTime(2026, 12, 11), // Friday
      max: 3,
    );
    expect(
      <String>[for (final Upcoming u in next) sessionIdOf(u)],
      <String>['b1_2026-12-15', 'b1_2026-12-17', 'b1_2026-12-22'],
    );
  });

  testWidgets("parent reports an absence, then undoes it", (t) async {
    setViewport(t, logical: const Size(412, 1600));
    final FakeFamily r = FakeFamily(classes: const <Enrolment>[violin]);
    await t.pumpWidget(page(r, DateTime(2026, 12, 11)));
    await t.pumpAndSettle();
    expect(find.text('Coming up'), findsOneWidget);
    expect(find.text('Running late'), findsNothing, reason: 'not today');
    await tapText(t, "Can't come");
    await tapText(t, 'Unwell');
    await tapText(t, 'Ask for a make-up class');
    await tapText(t, 'Tell the teacher');
    expect(r.calls, <String>['reportAbsence b1_2026-12-15 unwell true']);
    expect(find.text('Absence sent to the teacher.'), findsOneWidget);
    await t.tap(find.text('Undo'));
    await t.pumpAndSettle();
    expect(r.calls.last, 'undoAbsence b1_2026-12-15');
  });

  testWidgets("today's class can send running late", (t) async {
    setViewport(t, logical: const Size(412, 1600));
    final FakeFamily r = FakeFamily(classes: const <Enrolment>[violin]);
    await t.pumpWidget(page(r, DateTime(2026, 12, 10))); // Thursday
    await t.pumpAndSettle();
    expect(find.text('Today · 5:30 PM'), findsOneWidget);
    await tapText(t, 'Running late');
    await tapText(t, '10 min');
    expect(r.calls, <String>['reportLate b1_2026-12-10 10']);
    expect(
      find.text('The teacher knows Testchild Two is 10 min late.'),
      findsOneWidget,
    );
  });

  testWidgets('a reported class shows Teacher told', (t) async {
    setViewport(t, logical: const Size(412, 1600));
    final FakeFamily r = FakeFamily(
      classes: const <Enrolment>[violin],
      absent: <AbsenceNote>[
        const AbsenceNote(sessionId: 'b1_2026-12-15', wantsMakeup: false),
      ],
    );
    await t.pumpWidget(page(r, DateTime(2026, 12, 11)));
    await t.pumpAndSettle();
    expect(find.text('Teacher told'), findsOneWidget);
  });

  testWidgets('students see no absence or make-up actions', (t) async {
    setViewport(t, logical: const Size(412, 1600));
    final FakeFamily r = FakeFamily(
      classes: const <Enrolment>[violin],
      marks: const <AttendanceEntry>[missed],
    );
    await t.pumpWidget(page(r, DateTime(2026, 12, 11), student: true));
    await t.pumpAndSettle();
    expect(find.text('Coming up'), findsNothing);
    expect(find.text('Ask for a make-up'), findsNothing);
  });

  testWidgets('parent asks for a make-up from a missed class', (t) async {
    setViewport(t, logical: const Size(412, 1600));
    final FakeFamily r = FakeFamily(
      marks: const <AttendanceEntry>[missed],
      slots: const <MakeupSlot>[
        MakeupSlot(
          sessionId: 'b2_2026-12-12',
          date: '2026-12-12',
          startTime: '10:00',
          name: 'Violin Beginners B',
          placesLeft: 1,
        ),
      ],
    );
    await t.pumpWidget(page(r, DateTime(2026, 12, 11)));
    await t.pumpAndSettle();
    await tapText(t, 'Ask for a make-up');
    expect(find.text('Sat 12 Dec · 10:00 AM'), findsOneWidget);
    expect(find.text('Violin Beginners B · 1 place left'), findsOneWidget);
    await tapText(t, 'Ask for this class');
    expect(r.calls, <String>['requestMakeup b1_2026-12-08 b2_2026-12-12']);
    expect(
      find.text('Make-up requested. The branch will confirm it.'),
      findsOneWidget,
    );
  });

  testWidgets('a decided make-up shows its status and note', (t) async {
    setViewport(t, logical: const Size(412, 1600));
    final FakeFamily r = FakeFamily(
      marks: const <AttendanceEntry>[missed],
      makeupList: <Makeup>[
        const Makeup(
          missedSessionId: 'b1_2026-12-08',
          missedDate: '2026-12-08',
          date: '2026-12-12',
          startTime: '10:00',
          className: 'Violin Beginners B',
          status: 'confirmed',
          note: 'See you Saturday.',
        ),
      ],
    );
    await t.pumpWidget(page(r, DateTime(2026, 12, 11)));
    await t.pumpAndSettle();
    expect(find.text('Confirmed'), findsOneWidget);
    expect(find.text('Branch: See you Saturday.'), findsOneWidget);
    expect(find.text('Ask for a make-up'), findsNothing);
  });

  testWidgets("teacher sees parents' notices and they set the marks", (
    t,
  ) async {
    final String today = DateTime.now().toIso8601String().substring(0, 10);
    final FakeClasses repo = FakeClasses(<ClassSession>[
      ClassSession(
        id: 'b1_$today',
        batchId: 'b1',
        name: 'Violin Beginners A',
        date: today,
        startTime: '00:00',
        durationMin: 45,
        branchId: 'kondapur',
        studentIds: const <String>['s1', 's2', 's9'],
        notices: const <String, ClassNotice>{
          's1': ClassNotice(
            absent: true,
            name: 'Testchild One',
            reason: 'unwell',
          ),
          's2': ClassNotice(
            absent: false,
            name: 'Testparent Two Testchild',
            minutes: 10,
          ),
        },
        makeupNames: const <String, String>{'s9': 'Testchild Visitor'},
      ),
    ]);
    await t.pumpWidget(
      app(TeacherHome(session: teacher, onSignOut: () {}, classes: repo)),
    );
    await t.pumpAndSettle();
    expect(find.text('Testchild One: Not coming · unwell'), findsOneWidget);
    expect(find.text('Testparent Two Testchild: 10 min late'), findsOneWidget);
    expect(
      find.text('Testchild Visitor: joining for a make-up'),
      findsOneWidget,
    );
    await tapText(t, 'Mark attendance');
    expect(find.text('Save · 1 present, 1 late, 1 absent'), findsOneWidget);
    expect(find.text('Testchild Visitor'), findsOneWidget);
  });

  testWidgets('branch staff confirm a make-up', (t) async {
    final FakeRepo repo = FakeRepo()
      ..makeupList = <MakeupRequest>[
        const MakeupRequest(
          id: 'r1',
          studentName: 'Testchild Two',
          branchId: 'kondapur',
          className: 'Violin Beginners B',
          date: '2026-12-12',
          startTime: '10:00',
          missedDate: '2026-12-08',
        ),
      ];
    await t.pumpWidget(
      app(
        MakeupRequestsScreen(
          ctx: AdminContext(
            session: staff,
            repository: repo,
            identity: FakeIdentity(),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('Testchild Two'), findsOneWidget);
    expect(find.text('Missed Tue 8 Dec · Kondapur'), findsOneWidget);
    await t.tap(find.text('Confirm'));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(FilledButton, 'Confirm').last);
    await t.pumpAndSettle();
    expect(repo.calls, <String>['makeup r1 confirm null']);
    expect(
      find.text('Make-up confirmed. Testchild Two is added to the class.'),
      findsOneWidget,
    );
  });
}
