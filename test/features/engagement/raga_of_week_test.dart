import 'package:flutter_test/flutter_test.dart';
import 'package:hemanthreddy/core/theme/app_theme.dart';
import 'package:hemanthreddy/features/engagement/raga_of_week.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('every raga gets three fair questions', () {
    for (final Raga r in RagaOfWeek.rotation) {
      final List<(String, List<String>)> q = RagaOfWeek.quiz(r);
      expect(q, hasLength(3), reason: r.name);
      for (final (String text, List<String> options) in q) {
        expect(options.toSet(), hasLength(3), reason: '${r.name}: $text');
      }
      expect(q[0].$2.first, r.arohanam[1]);
      expect(q[1].$2.first, '${r.arohanam.length - 1}');
      if (r.swaras.length < 7) {
        expect(r.swaras.contains(q[2].$2.first), isFalse, reason: r.name);
      }
    }
  });

  test('the raga changes on Mondays only', () {
    final Raga mon = RagaOfWeek.of(DateTime(2026, 12, 14));
    expect(RagaOfWeek.of(DateTime(2026, 12, 20)).name, mon.name);
    expect(RagaOfWeek.of(DateTime(2026, 12, 21)).name, isNot(mon.name));
  });

  testWidgets('all three right earns the badge', (t) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    t.view.physicalSize = const Size(412, 2000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final DateTime day = DateTime(2026, 12, 19);
    await t.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(body: RagaOfWeekCard(today: day)),
      ),
    );
    final Raga r = RagaOfWeek.of(day);
    expect(find.text(r.name), findsOneWidget);
    await t.tap(find.text('Take the 3-Question Quiz'));
    await t.pumpAndSettle();
    final List<(String, List<String>)> q = RagaOfWeek.quiz(r);
    for (int i = 0; i < q.length; i++) {
      final Finder heading = find.text('${i + 1}. ${q[i].$1}');
      await t.ensureVisible(heading);
      // The right answer's card directly under this question.
      final Finder answer = find.text(q[i].$2.first);
      final double below = t.getTopLeft(heading).dy;
      final Element hit = answer.evaluate().firstWhere(
        (Element e) =>
            t.getTopLeft(find.byElementPredicate((x) => x == e)).dy > below,
      );
      await t.tap(find.byElementPredicate((x) => x == hit));
      await t.pumpAndSettle();
    }
    await t.tap(find.text('Check Answers'));
    await t.pumpAndSettle();
    expect(find.text('Swara Explorer badge earned!'), findsOneWidget);
    expect(await RagaOfWeek.hasBadge(day), isTrue);
  });
}
