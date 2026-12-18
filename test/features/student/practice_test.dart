import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/features/student/blueprint/bp_shell.dart';
import 'package:hemanthreddy/features/student/blueprint/bp_tabs.dart';
import 'package:hemanthreddy/features/student/blueprint/practice_store.dart';
import 'package:hemanthreddy/features/student/blueprint/student_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/test_app.dart';
import '../identity/identity_admin_test.dart' show app;

/// Practice timer (D87): phone-only, elapsed from the stored start time.
void main() {
  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  test('elapsed survives a restart: the start time is stored', () async {
    final DateTime t0 = DateTime(2026, 12, 8, 16);
    await PracticeStore('a').start(t0);
    // A fresh store, as after the app was killed.
    expect(await PracticeStore('a').runningSince(), t0);
    expect(
      await PracticeStore('b').runningSince(),
      isNull,
      reason: 'per account',
    );
    await PracticeStore('a').finish(t0, const Duration(minutes: 24));
    expect(await PracticeStore('a').runningSince(), isNull);
    final List<PracticeSession> s = await PracticeStore('a').sessions();
    expect(s.single.length, const Duration(minutes: 24));
    expect(await PracticeStore('b').sessions(), isEmpty);
  });

  test('today minutes and last-7-days count', () {
    final DateTime now = DateTime(2026, 12, 8, 20);
    final List<PracticeSession> all = <PracticeSession>[
      PracticeSession(DateTime(2026, 12, 8, 7), const Duration(minutes: 20)),
      PracticeSession(DateTime(2026, 12, 8, 18), const Duration(minutes: 5)),
      PracticeSession(DateTime(2026, 12, 2, 9), const Duration(minutes: 15)),
      PracticeSession(DateTime(2026, 12, 1, 9), const Duration(minutes: 15)),
    ];
    expect(PracticeStore.todayMinutes(all, now), 25);
    expect(PracticeStore.lastSevenDays(all, now), 3);
  });

  tearDown(() => PracticeTab.clock = DateTime.now);

  Future<void> pumpPractice(
    WidgetTester tester,
    DateTime Function() clock,
  ) async {
    PracticeTab.clock = clock;
    setViewport(tester, logical: const Size(402, 2000));
    await tester.pumpWidget(
      app(
        StudentScope(
          data: StudentData.forAccount('Student'),
          onSignOut: () {},
          selectTab: (_) {},
          accountId: 'a',
          child: const PracticeTab(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('start, background for 24 minutes, stop: 24 min saved', (
    tester,
  ) async {
    final SemanticsHandle sem = tester.ensureSemantics();
    DateTime now = DateTime(2026, 12, 8, 16);
    await pumpPractice(tester, () => now);
    expect(find.text('Today: 0 min'), findsOneWidget);
    expect(
      find.text(
        'No sessions yet. Start the timer when you sit down to practise.',
      ),
      findsOneWidget,
    );
    expect(
      find.text('Saved on this phone only. Your teacher doesn’t see it yet.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Start Practice'));
    await tester.pumpAndSettle();
    // No ticks while backgrounded: only the clock moves.
    now = now.add(const Duration(minutes: 24, seconds: 5));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('24:05'), findsOneWidget);
    expect(find.bySemanticsLabel('Practising, 24 minutes'), findsOneWidget);
    await tester.tap(find.text('Stop Practice'));
    await tester.pumpAndSettle();
    expect(find.text('Today: 24 min'), findsOneWidget);
    expect(find.text('Last 7 days: 1 sessions'), findsOneWidget);
    // This week's total and the recent session.
    expect(find.text('24 min'), findsNWidgets(2));
    sem.dispose();
  });

  Future<void> overThreeHours(WidgetTester tester) async {
    DateTime now = DateTime(2026, 12, 8, 8);
    await pumpPractice(tester, () => now);
    await tester.tap(find.text('Start Practice'));
    await tester.pumpAndSettle();
    now = now.add(const Duration(hours: 5, minutes: 10));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Stop Practice'));
    await tester.pumpAndSettle();
    expect(find.text('Long practice session'), findsOneWidget);
    await tester.tap(find.text('No'));
    await tester.pumpAndSettle();
    expect(find.text('How long did you practise?'), findsOneWidget);
  }

  testWidgets('over 3 hours, declined: the entered minutes are saved', (
    tester,
  ) async {
    await overThreeHours(tester);
    await tester.enterText(find.byType(TextField), '181');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(
      find.text('Enter a number of minutes from 1 to 180.'),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextField), '45');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Today: 45 min'), findsOneWidget);
    expect(find.text('Start Practice'), findsOneWidget);
    expect(await PracticeStore('a').runningSince(), isNull);
  });

  testWidgets('over 3 hours, declined: Discard session saves nothing', (
    tester,
  ) async {
    await overThreeHours(tester);
    await tester.tap(find.text('Discard session'));
    await tester.pumpAndSettle();
    expect(find.text('Today: 0 min'), findsOneWidget);
    expect(find.text('Start Practice'), findsOneWidget);
    expect(await PracticeStore('a').runningSince(), isNull);
    expect(await PracticeStore('a').sessions(), isEmpty);
  });
}
