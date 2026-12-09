import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hemanthreddy/features/family/child_growth.dart';
import 'package:hemanthreddy/features/family/child_practice.dart';
import 'package:hemanthreddy/features/family/family_repository.dart';
import 'package:hemanthreddy/features/identity/domain/session.dart';
import 'package:hemanthreddy/features/student/blueprint/practice_store.dart';
import 'package:hemanthreddy/features/student/presentation/student_home.dart';
import 'package:hemanthreddy/features/teacher/blueprint/tp_classes.dart';
import 'package:hemanthreddy/features/teacher/data/class_repository.dart';
import 'package:hemanthreddy/features/teacher/presentation/teacher_home.dart';

import '../../helpers/fake_family.dart';
import '../../helpers/test_app.dart';
import '../identity/identity_admin_test.dart' show app;
import '../teacher/teacher_classes_test.dart' show FakeClasses;

const Observation laya = Observation(
  area: GrowthArea.laya,
  text: 'Holds tempo at slow speed; rushes the top at medium.',
  date: '2026-12-08',
);
const PracticeTask sarali = PracticeTask(
  id: 'p1',
  title: 'Sarali 3–4, medium speed',
  instructions: 'Medium speed only once every note lands slowly.',
  steps: <String>['Sarali 3 and 4, slow', 'Record all four once'],
  className: 'Vocal Beginners B',
  due: '2026-12-15',
);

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

Widget student(FakeFamily f) => app(
  FamilyHost(
    repository: f,
    child: StudentHome(
      session: const ActiveSession(
        uid: 'u1',
        role: AppRole.student,
        studentId: 'stu-testchild1',
        label: 'Testchild One',
      ),
      onSignOut: () {},
    ),
  ),
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  testWidgets('growth shows the latest words per area and the history', (
    WidgetTester t,
  ) async {
    setViewport(t, logical: const Size(412, 915));
    await t.pumpWidget(
      app(
        ChildGrowth(
          studentId: 's1',
          firstName: 'Testchild One',
          repository: FakeFamily(notes: <Observation>[laya]),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(
      find.text(
        'Holds tempo at slow speed; rushes the top at medium. · Tue 8 Dec',
      ),
      findsOneWidget,
    );
    expect(find.text('No observations yet'), findsNWidgets(5));
    expect(
      find.textContaining('score', findRichText: true),
      findsOneWidget,
    ); // only the "no marks or scores" line
    await tapText(t, 'Laya');
    expect(find.text('TUE 8 DEC'), findsOneWidget);
  });

  testWidgets("parent practice: the week's minutes and what the teacher set", (
    WidgetTester t,
  ) async {
    setViewport(t, logical: const Size(412, 915));
    final FakeFamily f = FakeFamily(
      tasks: <PracticeTask>[sarali],
      logs: const <PracticeLog>[
        PracticeLog(id: 'a', date: '2026-12-10', minutes: 20),
        PracticeLog(id: 'b', date: '2026-12-10', minutes: 5),
        PracticeLog(id: 'c', date: '2026-12-07', minutes: 15),
        PracticeLog(id: 'd', date: '2026-11-20', minutes: 30),
      ],
    );
    await t.pumpWidget(
      app(
        ChildPractice(
          studentId: 's1',
          firstName: 'Testchild One',
          repository: f,
          today: DateTime(2026, 12, 11),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('40 min on 2 of the last 7 days'), findsOneWidget);
    await t.scrollUntilVisible(find.text('Sarali 3–4, medium speed'), 200);
    expect(find.text('Vocal Beginners B · due Tue 15 Dec'), findsOneWidget);
  });

  testWidgets("a real student's Growth tab shows the teacher's words", (
    WidgetTester t,
  ) async {
    setViewport(t, logical: const Size(412, 915));
    await t.pumpWidget(student(FakeFamily(notes: <Observation>[laya])));
    await t.pumpAndSettle();
    await t.tap(find.text('Growth').last);
    await t.pumpAndSettle();
    expect(find.textContaining('Holds tempo at slow speed'), findsOneWidget);
  });

  testWidgets(
    "a real student's Practice tab shows the task and sends sessions",
    (WidgetTester t) async {
      setViewport(t, logical: const Size(412, 915));
      final DateTime start = DateTime.now().subtract(const Duration(hours: 2));
      SharedPreferences.setMockInitialValues(<String, Object>{
        'student.practice.u1.sessions':
            '[[${start.millisecondsSinceEpoch},1500]]',
      });
      final FakeFamily f = FakeFamily(tasks: <PracticeTask>[sarali]);
      await t.pumpWidget(student(f));
      await t.pumpAndSettle();
      await t.tap(find.text('Practice').last);
      await t.pumpAndSettle();
      expect(
        f.sent.single.$1.millisecondsSinceEpoch,
        start.millisecondsSinceEpoch,
      );
      expect(f.sent.single.$2, 25);
      expect(
        find.text('Your teacher and parent see your practice minutes.'),
        findsOneWidget,
      );
      await t.scrollUntilVisible(find.text('Sarali 3–4, medium speed'), 200);
    },
  );

  testWidgets('offline sessions wait and say so', (WidgetTester t) async {
    setViewport(t, logical: const Size(412, 915));
    final DateTime start = DateTime.now().subtract(const Duration(hours: 2));
    SharedPreferences.setMockInitialValues(<String, Object>{
      'student.practice.u1.sessions': '[[${start.millisecondsSinceEpoch},600]]',
    });
    await t.pumpWidget(student(FakeFamily()..offline = true));
    await t.pumpAndSettle();
    await t.tap(find.text('Practice').last);
    await t.pumpAndSettle();
    expect(
      find.text('1 session is waiting to send. They send when you’re online.'),
      findsOneWidget,
    );
  });

  test('the practice store sends each session once', () async {
    final DateTime now = DateTime(2026, 12, 11, 18);
    SharedPreferences.setMockInitialValues(<String, Object>{
      'student.practice.x.sessions':
          '[[${now.subtract(const Duration(hours: 1)).millisecondsSinceEpoch},1500],'
          '[${now.subtract(const Duration(hours: 3)).millisecondsSinceEpoch},20],'
          '[${now.subtract(const Duration(days: 20)).millisecondsSinceEpoch},900]]',
    });
    final PracticeStore s = PracticeStore('x');
    final List<PracticeSession> todo = await s.unsynced(now);
    expect(
      todo.length,
      1,
      reason: 'too short and too old sessions are skipped',
    );
    await s.markSynced(todo.single.start);
    expect(await s.unsynced(now), isEmpty);
    expect(PracticeStore.minutesToSend(const Duration(seconds: 1500)), 25);
    expect(PracticeStore.minutesToSend(const Duration(seconds: 40)), 1);
    expect(PracticeStore.minutesToSend(const Duration(hours: 4)), 180);
  });

  group('teacher', () {
    final ClassSession cls = ClassSession(
      id: 'b1_${dayKey(DateTime.now())}',
      batchId: 'b1',
      name: 'Vocal Beginners B',
      date: dayKey(DateTime.now()),
      startTime: '00:00',
      durationMin: 45,
      branchId: 'gachibowli',
      studentIds: const <String>['s1', 's2'],
    );
    const ActiveSession teacher = ActiveSession(
      uid: 't1',
      role: AppRole.teacher,
      label: 'Test Teacher',
    );
    Widget home(FakeClasses c, FakeFamily f) => app(
      FamilyHost(
        repository: f,
        child: TeacherHome(session: teacher, onSignOut: () {}, classes: c),
      ),
    );

    testWidgets('Students lists the roster; an observation is saved in words', (
      WidgetTester t,
    ) async {
      setViewport(t, logical: const Size(412, 915));
      final FakeClasses c = FakeClasses(<ClassSession>[cls]);
      await t.pumpWidget(home(c, FakeFamily()));
      await t.pumpAndSettle();
      await t.tap(find.text('Students').last);
      await t.pumpAndSettle();
      expect(find.text('2 students in your classes'), findsOneWidget);
      await tapText(t, 'Testchild One');
      await t.tap(find.text('ADD OBSERVATION'));
      await t.pumpAndSettle();
      await t.tap(find.text('Save observation'));
      await t.pumpAndSettle();
      expect(find.text('Choose an area.'), findsOneWidget);
      await t.tap(find.text('Laya').last);
      await t.enterText(find.byType(TextField), 'Rushes the top at medium.');
      await t.tap(find.text('Save observation'));
      await t.pumpAndSettle();
      expect(c.observed.single, ('s1', 'laya', 'Rushes the top at medium.'));
      expect(find.text('Observation saved.'), findsOneWidget);
    });

    testWidgets('Set practice validates, then sends to the chosen students', (
      WidgetTester t,
    ) async {
      setViewport(t, logical: const Size(412, 915));
      final FakeClasses c = FakeClasses(<ClassSession>[cls]);
      await t.pumpWidget(home(c, FakeFamily()));
      await t.pumpAndSettle();
      await tapText(t, 'Set practice');
      await t.tap(find.text('Send to 2 students'));
      await t.pumpAndSettle();
      expect(find.text('Give the practice a short title.'), findsOneWidget);
      await t.enterText(find.widgetWithText(TextField, 'Title'), 'Sarali 3–4');
      await t.enterText(
        find.widgetWithText(TextField, 'Steps (optional, one per line)'),
        'Slow\n\nMedium',
      );
      await tapText(t, 'Choose students');
      await tapText(t, 'Testparent Two Testchild');
      await t.tap(find.text('Send to 1 student'));
      await t.pumpAndSettle();
      final Map<String, Object?> sent = c.practiceSent.single;
      expect(sent['batchId'], 'b1');
      expect(sent['steps'], <String>['Slow', 'Medium']);
      expect(sent['studentIds'], <String>['s2']);
      expect(find.text('Practice sent to 1 student.'), findsOneWidget);
    });
  });
}
