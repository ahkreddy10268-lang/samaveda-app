import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/features/family/family_repository.dart';
import 'package:hemanthreddy/features/messages/messages.dart';
import 'package:hemanthreddy/features/messages/role_messages.dart';
import 'package:hemanthreddy/features/teacher/data/class_repository.dart';

import '../../helpers/fake_family.dart';
import '../../helpers/test_app.dart';
import '../identity/identity_admin_test.dart' show app;
import '../teacher/teacher_classes_test.dart' show FakeClasses;

/// In-memory messages for widget tests.
class FakeMessages implements MessagesRepository {
  List<Thread> threads = <Thread>[];
  Map<String, List<ThreadMessage>> byThread = <String, List<ThreadMessage>>{};
  List<Announcement> announcements = <Announcement>[];
  final List<String> calls = <String>[];

  @override
  Stream<List<Thread>> familyThreads(String g) => Stream.value(threads);
  @override
  Stream<List<Thread>> teacherThreads(String uid) => Stream.value(threads);
  @override
  Stream<List<Thread>> studentThreads(String id) => Stream.value(threads);
  @override
  Stream<List<Thread>> branchThreads(List<String>? b) => Stream.value(threads);
  @override
  Stream<List<ThreadMessage>> messages(String id) =>
      Stream.value(byThread[id] ?? const <ThreadMessage>[]);
  @override
  Stream<List<Announcement>> familyAnnouncements(String g) =>
      Stream.value(announcements);
  @override
  Stream<List<Announcement>> sentAnnouncements(String uid) =>
      Stream.value(announcements);
  @override
  Future<String> askQuestion(String teacherUid, String text) async {
    calls.add('ask $teacherUid $text');
    return 'q_new';
  }

  @override
  Future<String> sendMessage({
    String? threadId,
    String? to,
    String? studentId,
    required String text,
  }) async {
    calls.add('send ${threadId ?? '$to $studentId'} $text');
    return threadId ?? 'new';
  }

  @override
  Future<int> sendAnnouncement({
    String? batchId,
    String? branchId,
    required String title,
    required String body,
  }) async {
    calls.add('announce ${batchId ?? branchId} $title');
    return 3;
  }

  @override
  Future<void> markAnnouncementRead(String id) async => calls.add('read $id');
}

final int nowMs = DateTime.now().millisecondsSinceEpoch;
Thread thread(String id, String kind, {int? deliverAt, bool waiting = true}) =>
    Thread(
      id: id,
      kind: kind,
      studentName: 'Testchild Two',
      studentFirstName: 'Testchild Two',
      studentId: 'stu-testchild2',
      branchId: 'kondapur',
      lastAt: nowMs,
      lastFrom: 'guardian',
      deliverAt: deliverAt ?? nowMs,
      waiting: waiting,
    );

void main() {
  testWidgets('parent starts a message to the teacher', (t) async {
    setViewport(t, logical: const Size(412, 1400));
    final FakeMessages m = FakeMessages();
    await t.pumpWidget(
      app(
        FamilyMessages(
          guardianId: 'gd',
          studentId: 'stu-testchild2',
          firstName: 'Testchild Two',
          repository: m,
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('No messages yet.'), findsOneWidget);
    expect(find.text('No announcements yet.'), findsOneWidget);
    await t.tap(find.text('Message Testchild Two’s teacher'));
    await t.pumpAndSettle();
    await t.enterText(
      find.byType(TextField),
      'Testchild Two has exams next week.',
    );
    await t.tap(find.text('Send'));
    await t.pumpAndSettle();
    expect(m.calls, <String>[
      'send teacher stu-testchild2 Testchild Two has exams next week.',
    ]);
  });

  testWidgets("parent reads the child's questions but can't write", (t) async {
    setViewport(t, logical: const Size(412, 1400));
    final FakeMessages m = FakeMessages()
      ..threads = <Thread>[thread('q1', 'question')]
      ..byThread = <String, List<ThreadMessage>>{
        'q1': <ThreadMessage>[
          ThreadMessage(
            from: 'student',
            text: 'Is Sarali 4 slow?',
            sentAt: nowMs,
            deliverAt: nowMs,
          ),
        ],
      }
      ..announcements = <Announcement>[
        Announcement(
          id: 'a1',
          title: 'No class Friday',
          body: 'Holiday.',
          from: 'Your teacher · Violin Beginners A',
          sentAt: nowMs,
        ),
      ];
    await t.pumpWidget(
      app(
        FamilyMessages(
          guardianId: 'gd',
          studentId: 'stu-testchild2',
          firstName: 'Testchild Two',
          repository: m,
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('No class Friday'), findsOneWidget);
    expect(m.calls, contains('read a1'));
    await t.tap(find.text('Testchild Two’s questions'));
    await t.pumpAndSettle();
    expect(find.text('Is Sarali 4 slow?'), findsOneWidget);
    expect(find.text('Send'), findsNothing);
  });

  testWidgets('teacher does not see a question before 7:00 am', (t) async {
    setViewport(t, logical: const Size(412, 1400));
    final FakeMessages m = FakeMessages()
      ..threads = <Thread>[
        thread('q1', 'question', deliverAt: nowMs + 3600000),
        thread('t1', 'teacher'),
      ];
    await t.pumpWidget(
      app(
        TeacherInbox(
          uid: 'teacher',
          repository: m,
          classes: FakeClasses(const <ClassSession>[]),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('Testchild Two · question'), findsNothing);
    expect(find.text('Testchild Two’s family'), findsOneWidget);
    expect(find.text('Needs a reply'), findsOneWidget);
  });

  testWidgets('teacher announces to a class', (t) async {
    setViewport(t, logical: const Size(412, 1400));
    final FakeMessages m = FakeMessages();
    final String today = DateTime.now().toIso8601String().substring(0, 10);
    await t.pumpWidget(
      app(
        TeacherInbox(
          uid: 'teacher',
          repository: m,
          classes: FakeClasses(<ClassSession>[
            ClassSession(
              id: 'b1_$today',
              batchId: 'b1',
              name: 'Violin Beginners A',
              date: today,
              startTime: '17:30',
              durationMin: 45,
              branchId: 'kondapur',
              studentIds: const <String>['s1'],
            ),
          ]),
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.text('New announcement'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField).at(0), 'No class Friday');
    await t.enterText(find.byType(TextField).at(1), 'Diwali holiday.');
    await t.tap(find.text('Send announcement'));
    await t.pumpAndSettle();
    expect(m.calls, <String>['announce b1 No class Friday']);
    expect(find.text('Announcement sent to 3 families.'), findsOneWidget);
  });

  testWidgets('student asks the class teacher', (t) async {
    setViewport(t, logical: const Size(412, 1400));
    final FakeMessages m = FakeMessages();
    final FakeFamily f = FakeFamily(
      classes: const <Enrolment>[
        Enrolment(
          batchId: 'b1',
          name: 'Violin Beginners A',
          branchId: 'kondapur',
          courseId: 'violin',
          days: <String>['tue'],
          startTime: '17:30',
          durationMin: 45,
          teacherUid: 'teacher',
        ),
      ],
    );
    await t.pumpWidget(
      app(
        StudentQuestions(studentId: 'stu-testchild2', family: f, repository: m),
      ),
    );
    await t.pumpAndSettle();
    expect(
      find.textContaining('after 9 pm reach your teacher at 7:00 am'),
      findsOneWidget,
    );
    await t.enterText(find.byType(TextField), 'Is Sarali 4 slow?');
    await t.tap(find.text('Send'));
    await t.pumpAndSettle();
    expect(m.calls, <String>['ask teacher Is Sarali 4 slow?']);
  });

  testWidgets('a student with no teacher yet is told why', (t) async {
    await t.pumpWidget(
      app(
        StudentQuestions(
          studentId: 'stu-testchild2',
          family: FakeFamily(),
          repository: FakeMessages(),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(
      find.text('You can ask questions once you’re in a class with a teacher.'),
      findsOneWidget,
    );
  });

  test('when labels', () {
    final DateTime now = DateTime(2026, 12, 10, 18);
    expect(
      whenLabel(DateTime(2026, 12, 10, 17, 5).millisecondsSinceEpoch, now: now),
      '5:05 pm',
    );
    expect(
      whenLabel(DateTime(2026, 12, 8, 9, 0).millisecondsSinceEpoch, now: now),
      'Tue 8 Dec, 9:00 am',
    );
  });
}
