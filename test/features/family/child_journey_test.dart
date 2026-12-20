import 'package:flutter_test/flutter_test.dart';
import 'package:hemanthreddy/core/theme/app_theme.dart';
import 'package:hemanthreddy/features/family/child_journey.dart';
import 'package:hemanthreddy/features/family/family_repository.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_family.dart';

String day(int d) => '2026-12-${d.toString().padLeft(2, '0')}';

List<AttendanceEntry> classes(int n) => <AttendanceEntry>[
  for (int i = 1; i <= n; i++)
    AttendanceEntry(
      sessionId: 'c$i',
      name: 'Vocal Beginners',
      date:
          '2026-${(1 + i ~/ 28).toString().padLeft(2, '0')}-'
          '${(1 + i % 28).toString().padLeft(2, '0')}',
      status: i == 3 ? 'absent' : 'present',
    ),
];

List<PracticeLog> logs(List<int> days) => <PracticeLog>[
  for (final int d in days) PracticeLog(id: 'p$d', date: day(d), minutes: 20),
];

void main() {
  test('class counts skip absences and reach 10', () {
    final List<Milestone> m = journeyMilestones(
      attendance: classes(11),
      logs: const <PracticeLog>[],
      notes: const <Observation>[],
    );
    expect(m.map((Milestone x) => x.title), <String>[
      '10 classes attended',
      'First class attended',
    ]);
  });

  test('a full attendance list hides "first" milestones', () {
    final List<Milestone> m = journeyMilestones(
      attendance: classes(12),
      logs: const <PracticeLog>[],
      notes: const <Observation>[],
      attendanceLimit: 12,
    );
    expect(m, isEmpty);
  });

  test('first riyaz and the first 7-day run, newest first', () {
    final List<Milestone> m = journeyMilestones(
      attendance: const <AttendanceEntry>[],
      logs: logs(<int>[1, 3, 4, 5, 6, 7, 8, 9, 10]),
      notes: const <Observation>[
        Observation(
          area: GrowthArea.laya,
          text: 'Steady tala.',
          date: '2026-12-11',
        ),
      ],
    );
    expect(m.map((Milestone x) => (x.date, x.title)), <(String, String)>[
      ('2026-12-11', 'Teacher note · Laya'),
      ('2026-12-09', 'Seven days of riyaz in a row'),
      ('2026-12-01', 'First riyaz logged'),
    ]);
  });

  test('share link carries the milestone, with no fixed recipient', () {
    final Uri u = milestoneShare('Anika', (
      date: '2026-12-09',
      title: 'Seven days of riyaz in a row',
      detail: null,
      icon: Icons.star,
    ));
    expect(u.host, 'wa.me');
    expect(u.path, '/');
    expect(u.queryParameters['text'], contains('Anika’s music journey'));
    expect(u.queryParameters['text'], contains('Seven days of riyaz'));
  });

  for (final double scale in <double>[1, 2]) {
    testWidgets('live journey shows milestones at ${scale}x text', (t) async {
      t.view.physicalSize = const Size(412, 2400);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: ChildJourney(
              studentId: 's1',
              firstName: 'Anika',
              repository: FakeFamily(marks: classes(2)),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('Anika’s Musical Journey'), findsOneWidget);
      expect(find.text('First class attended'), findsOneWidget);
      expect(find.text('Share on WhatsApp'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('no records gives an honest empty state', (t) async {
    await t.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: ChildJourney(
          studentId: 's1',
          firstName: 'Anika',
          repository: FakeFamily(),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.textContaining('No milestones yet.'), findsOneWidget);
  });
}
