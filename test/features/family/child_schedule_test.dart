import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/features/family/child_schedule.dart';
import 'package:hemanthreddy/features/admin/data/academy_records.dart';
import 'package:hemanthreddy/features/family/family_repository.dart';
import 'package:hemanthreddy/features/guardian/presentation/guardian_home.dart';
import 'package:hemanthreddy/features/identity/domain/session.dart';
import 'package:hemanthreddy/features/student/presentation/student_home.dart';

import '../../helpers/test_app.dart';
import '../identity/identity_admin_test.dart' show FakeRepo, app;

class FakeFamily implements FamilyRepository {
  FakeFamily({
    this.classes = const <Enrolment>[],
    this.marks = const <AttendanceEntry>[],
    this.fail = false,
  });
  final List<Enrolment> classes;
  final List<AttendanceEntry> marks;
  final bool fail;
  final List<String> asked = <String>[];

  @override
  Stream<List<Enrolment>> enrolments(String id) {
    asked.add(id);
    return fail
        ? Stream<List<Enrolment>>.error(Exception('x'))
        : Stream<List<Enrolment>>.value(classes);
  }

  @override
  Stream<List<AttendanceEntry>> attendance(String id, {int limit = 60}) => fail
      ? Stream<List<AttendanceEntry>>.error(Exception('x'))
      : Stream<List<AttendanceEntry>>.value(marks);
}

const Enrolment violin = Enrolment(
  batchId: 'b1',
  name: 'Violin Beginners A',
  branchId: 'kondapur',
  courseId: 'violin',
  days: <String>['tue', 'thu'],
  startTime: '17:30',
  durationMin: 45,
);
const List<AttendanceEntry> marks = <AttendanceEntry>[
  AttendanceEntry(
    sessionId: 'a',
    name: 'Violin Beginners A',
    date: '2026-12-10',
    status: 'absent',
  ),
  AttendanceEntry(
    sessionId: 'b',
    name: 'Violin Beginners A',
    date: '2026-12-08',
    status: 'late',
  ),
  AttendanceEntry(
    sessionId: 'c',
    name: 'Violin Beginners A',
    date: '2026-12-03',
    status: 'present',
  ),
  AttendanceEntry(
    sessionId: 'd',
    name: 'Violin Beginners A',
    date: '2026-11-26',
    status: 'present',
  ),
];

Widget page(FamilyRepository r, {bool student = false}) => app(
  ChildSchedule(
    studentId: 'stu-veer',
    firstName: 'Veer',
    repository: r,
    forStudent: student,
    today: DateTime(2026, 12, 11),
  ),
);

void main() {
  testWidgets("parent sees the child's class, this month and recent classes", (
    WidgetTester t,
  ) async {
    final SemanticsHandle h = t.ensureSemantics();
    final FakeFamily r = FakeFamily(classes: <Enrolment>[violin], marks: marks);
    await t.pumpWidget(page(r));
    await t.pumpAndSettle();
    expect(r.asked, <String>['stu-veer']);
    expect(find.text('Schedule and attendance'), findsOneWidget);
    expect(find.text('Veer'), findsOneWidget);
    expect(find.text('Tue and Thu · 5:30 pm · 45 min'), findsOneWidget);
    expect(find.text('Kondapur Branch'), findsOneWidget);
    await t.scrollUntilVisible(find.text('Attended'), 200);
    // December only: 2 attended (present + late), 1 late, 1 absent.
    Finder stat(String label) => find.descendant(
      of: find
          .ancestor(of: find.text(label), matching: find.byType(Column))
          .first,
      matching: find.byType(Text),
    );
    expect(t.widget<Text>(stat('Attended').first).data, '2');
    expect(t.widget<Text>(stat('Late').first).data, '1');
    expect(t.widget<Text>(stat('Absent').first).data, '1');
    await t.scrollUntilVisible(find.text('Thu 26 Nov'), 200);
    expect(find.text('Thu 10 Dec'), findsOneWidget);
    h.dispose();
  });

  testWidgets('no classes and no marks yet', (WidgetTester t) async {
    await t.pumpWidget(page(FakeFamily()));
    await t.pumpAndSettle();
    expect(
      find.text(
        'No classes yet. The academy adds Veer to a class after admission.',
      ),
      findsOneWidget,
    );
    expect(find.text('No classes marked this month yet.'), findsOneWidget);
    expect(find.text('Recent classes'), findsNothing);
  });

  testWidgets('student wording', (WidgetTester t) async {
    await t.pumpWidget(page(FakeFamily(), student: true));
    await t.pumpAndSettle();
    expect(find.text('Your classes'), findsOneWidget);
    expect(
      find.text(
        'No classes yet. The academy adds you to a class after admission.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('a load failure says so, without raw errors', (
    WidgetTester t,
  ) async {
    await t.pumpWidget(page(FakeFamily(fail: true)));
    await t.pumpAndSettle();
    expect(
      find.text(
        "This couldn't be loaded. Check your connection and try again.",
      ),
      findsNWidgets(2),
    );
    expect(find.textContaining('Exception'), findsNothing);
  });

  Future<void> tapText(WidgetTester t, String text) async {
    for (int i = 0; i < 40 && find.text(text).evaluate().isEmpty; i++) {
      await t.drag(find.byType(Scrollable).last, const Offset(0, -300));
      await t.pumpAndSettle();
    }
    await Scrollable.ensureVisible(
      t.element(find.text(text).first),
      alignment: 0.5,
    );
    await t.pumpAndSettle();
    await t.tap(find.text(text).first);
    await t.pumpAndSettle();
  }

  testWidgets(
    "a real parent's Schedule and attendance opens the child's records",
    (WidgetTester t) async {
      setViewport(t, logical: const Size(412, 915));
      final FakeFamily family = FakeFamily(classes: <Enrolment>[violin]);
      final FakeRepo repo = FakeRepo()
        ..studentList = <StudentRecord>[
          const StudentRecord(
            id: 's1',
            firstName: 'Asha',
            lastName: 'Testchild',
            branchId: 'gachibowli',
            courseIds: <String>['vocal'],
            guardianIds: <String>['g1'],
          ),
        ];
      await t.pumpWidget(
        app(
          FamilyHost(
            repository: family,
            child: GuardianHome(
              session: const ActiveSession(
                uid: 'p',
                role: AppRole.guardian,
                guardianId: 'g1',
              ),
              repository: repo,
              onSignOut: () {},
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      await tapText(t, 'Asha Testchild');
      await tapText(t, 'Schedule and attendance');
      expect(find.byType(ChildSchedule), findsOneWidget);
      expect(family.asked, <String>['s1']);
      expect(find.text('Violin Beginners A'), findsOneWidget);
    },
  );

  testWidgets("a real student's This week opens their own records", (
    WidgetTester t,
  ) async {
    setViewport(t, logical: const Size(412, 915));
    final FakeFamily family = FakeFamily();
    await t.pumpWidget(
      app(
        FamilyHost(
          repository: family,
          child: StudentHome(
            session: const ActiveSession(
              uid: 'u',
              role: AppRole.student,
              studentId: 'stu-asha',
              label: 'Asha',
            ),
            onSignOut: () {},
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    await tapText(t, 'This week');
    expect(find.byType(ChildSchedule), findsOneWidget);
    expect(family.asked, <String>['stu-asha']);
  });

  test('day lists read naturally', () {
    expect(daysLabel(<String>['tue', 'thu']), 'Tue and Thu');
    expect(daysLabel(<String>['mon', 'wed', 'fri']), 'Mon, Wed and Fri');
    expect(daysLabel(<String>['sat']), 'Sat');
    expect(
      daysLabel(<String>['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun']),
      'Every day',
    );
  });
}
