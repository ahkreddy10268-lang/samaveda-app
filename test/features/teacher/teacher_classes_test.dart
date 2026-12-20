import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/features/admin/data/academy_repository.dart';
import 'package:hemanthreddy/features/identity/domain/session.dart';
import 'package:hemanthreddy/features/teacher/blueprint/tp_classes.dart';
import 'package:hemanthreddy/design_system/design_system.dart';
import 'package:hemanthreddy/features/teacher/data/class_repository.dart';
import 'package:hemanthreddy/features/teacher/presentation/teacher_home.dart';

import '../identity/identity_admin_test.dart' show app;

class FakeClasses implements ClassRepository {
  FakeClasses(this.list);
  final List<ClassSession> list;
  final List<(String, Map<String, Mark>)> saved =
      <(String, Map<String, Mark>)>[];
  Map<String, Mark> earlier = <String, Mark>{};
  AcademyFailure? failure;
  final List<(String, String)> queried = <(String, String)>[];

  @override
  Stream<List<ClassSession>> sessions(String uid, String from, String to) {
    queried.add((from, to));
    return Stream<List<ClassSession>>.value(<ClassSession>[
      for (final ClassSession s in list)
        if (s.date.compareTo(from) >= 0 && s.date.compareTo(to) <= 0) s,
    ]);
  }

  @override
  Stream<Map<String, RosterStudent>> roster(String uid) =>
      Stream<Map<String, RosterStudent>>.value(<String, RosterStudent>{
        's1': const RosterStudent('s1', 'Testchild One'),
        's2': const RosterStudent('s2', 'Testparent Two Testchild'),
      });

  @override
  Future<Map<String, Mark>> marks(ClassSession session) async => earlier;

  @override
  Future<void> markAttendance(String id, Map<String, Mark> marks) async {
    if (failure case final AcademyFailure f) throw f;
    saved.add((id, marks));
  }

  final List<Map<String, Object?>> practiceSent = <Map<String, Object?>>[];
  final List<(String, String, String)> observed = <(String, String, String)>[];

  @override
  Future<void> setPractice({
    required String batchId,
    required String title,
    required String instructions,
    required List<String> steps,
    String? due,
    List<String> studentIds = const <String>[],
    bool askRecording = false,
  }) async {
    if (failure case final AcademyFailure f) throw f;
    practiceSent.add(<String, Object?>{
      'batchId': batchId,
      'title': title,
      'instructions': instructions,
      'steps': steps,
      'due': due,
      'studentIds': studentIds,
      'askRecording': askRecording,
    });
  }

  @override
  Future<void> addObservation(
    String studentId,
    String area,
    String text,
  ) async {
    if (failure case final AcademyFailure f) throw f;
    observed.add((studentId, area, text));
  }
}

final String today = dayKey(DateTime.now());
ClassSession session({
  String date = '',
  String time = '00:00',
  bool done = false,
}) => ClassSession(
  id: 'b1_${date.isEmpty ? today : date}',
  name: 'Violin Beginners A',
  date: date.isEmpty ? today : date,
  startTime: time,
  durationMin: 45,
  branchId: 'kondapur',
  studentIds: const <String>['s1', 's2'],
  done: done,
);
const ActiveSession teacher = ActiveSession(
  uid: 't1',
  role: AppRole.teacher,
  label: 'Test Teacher',
);

Future<void> openCalendar(WidgetTester t, FakeClasses repo) async {
  await t.pumpWidget(
    app(TeacherHome(session: teacher, onSignOut: () {}, classes: repo)),
  );
  await t.pumpAndSettle();
  await t.tap(find.text('Calendar').last);
  await t.pumpAndSettle();
}

void main() {
  loadingStates();
  testWidgets("Today lists today's real class with Mark attendance", (
    WidgetTester t,
  ) async {
    await t.pumpWidget(
      app(
        TeacherHome(
          session: teacher,
          onSignOut: () {},
          classes: FakeClasses(<ClassSession>[session()]),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('Violin Beginners A'), findsOneWidget);
    expect(find.text('Kondapur Branch · 2 students'), findsOneWidget);
    expect(find.text('Mark attendance'), findsOneWidget);
  });

  testWidgets('Calendar queries the whole week and marks attendance', (
    WidgetTester t,
  ) async {
    final FakeClasses repo = FakeClasses(<ClassSession>[session()]);
    await openCalendar(t, repo);
    final (String from, String to) = repo.queried.firstWhere(
      ((String, String) q) => q.$1 != q.$2,
    );
    expect(DateTime.parse(to).difference(DateTime.parse(from)).inDays, 6);
    expect(DateTime.parse(from).weekday, DateTime.monday);
    await t.tap(find.text('Mark attendance'));
    await t.pumpAndSettle();
    expect(
      find.text('Everyone starts as present. Tap to change.'),
      findsOneWidget,
    );
    expect(find.text('Testchild One'), findsOneWidget);
    expect(find.text('Save · 2 present, 0 late, 0 absent'), findsOneWidget);
    await t.tap(find.byTooltip('Testparent Two Testchild: Absent'));
    await t.pump();
    await t.tap(find.text('Save · 1 present, 0 late, 1 absent'));
    await t.pumpAndSettle();
    expect(repo.saved.single.$1, 'b1_$today');
    expect(repo.saved.single.$2, <String, Mark>{
      's1': Mark.present,
      's2': Mark.absent,
    });
    expect(find.text('Attendance saved.'), findsOneWidget);
    expect(
      find.text('Everyone starts as present. Tap to change.'),
      findsNothing,
    );
  });

  testWidgets('a marked class opens with its saved marks', (
    WidgetTester t,
  ) async {
    final FakeClasses repo = FakeClasses(<ClassSession>[session(done: true)])
      ..earlier = <String, Mark>{'s1': Mark.late};
    await openCalendar(t, repo);
    expect(find.text('Marked'), findsOneWidget);
    await t.tap(find.text('Change attendance'));
    await t.pumpAndSettle();
    expect(find.text('Save · 1 present, 1 late, 0 absent'), findsOneWidget);
  });

  testWidgets('a refused save shows why and stays open', (
    WidgetTester t,
  ) async {
    final FakeClasses repo = FakeClasses(<ClassSession>[session()])
      ..failure = const AcademyFailure(
        'Not your class.',
        code: 'permission-denied',
      );
    await openCalendar(t, repo);
    await t.tap(find.text('Mark attendance'));
    await t.pumpAndSettle();
    await t.tap(find.textContaining('Save ·'));
    await t.pumpAndSettle();
    expect(find.text("You don't have permission for this."), findsOneWidget);
    expect(
      find.text('Everyone starts as present. Tap to change.'),
      findsOneWidget,
    );
  });

  testWidgets('a week with no classes shows the T02 empty state', (
    WidgetTester t,
  ) async {
    await openCalendar(t, FakeClasses(<ClassSession>[]));
    expect(find.textContaining('No Classes Assigned'), findsOneWidget);
    expect(find.text('This week'), findsOneWidget);
  });

  testWidgets('a day with no classes says so', (WidgetTester t) async {
    final DateTime d = DateTime.parse(today);
    // A class on another day of this week keeps the week non-empty.
    final DateTime other = d.weekday == 1
        ? d.add(const Duration(days: 1))
        : d.subtract(const Duration(days: 1));
    await openCalendar(
      t,
      FakeClasses(<ClassSession>[session(date: dayKey(other))]),
    );
    expect(find.textContaining('No classes on '), findsOneWidget);
  });

  testWidgets('a class that has not started cannot be marked', (
    WidgetTester t,
  ) async {
    await t.pumpWidget(
      app(
        Scaffold(
          body: ClassSessionRow(
            session: session(time: '17:30'),
            now: DateTime.parse('${today}T09:00:00'),
          ),
        ),
      ),
    );
    expect(find.text('Upcoming'), findsOneWidget);
    expect(find.text('Mark attendance'), findsNothing);
  });

  test('time and day labels', () {
    expect(timeLabel('17:30'), '5:30 PM');
    expect(timeLabel('00:05'), '12:05 AM');
    expect(timeLabel('12:00'), '12:00 PM');
    expect(dayLabel('2026-12-10'), 'Thu 10 Dec');
  });
}

/// Never answers: the week stays loading.
class _Pending extends FakeClasses {
  _Pending() : super(<ClassSession>[]);
  @override
  Stream<List<ClassSession>> sessions(String uid, String from, String to) =>
      StreamController<List<ClassSession>>().stream;
}

void loadingStates() {
  testWidgets('a loading week shows the skeleton, not a spinner', (
    WidgetTester t,
  ) async {
    await t.pumpWidget(
      app(TeacherHome(session: teacher, onSignOut: () {}, classes: _Pending())),
    );
    await t.pump();
    await t.tap(find.text('Calendar').last);
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byType(SvSkeleton), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });
}
