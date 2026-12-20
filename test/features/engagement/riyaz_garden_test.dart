import 'package:flutter_test/flutter_test.dart';
import 'package:hemanthreddy/core/theme/app_theme.dart';
import 'package:hemanthreddy/features/engagement/riyaz_garden.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

final DateTime now = DateTime(2026, 12, 19, 18);

Map<DateTime, int> run(int days, {int skipToday = 0}) =>
    minutesPerDay(<(DateTime, int)>[
      for (int i = skipToday; i < days + skipToday; i++)
        (now.subtract(Duration(days: i)), 20),
    ]);

Future<void> pump(WidgetTester t, Widget w, {double scale = 1}) => t.pumpWidget(
  MaterialApp(
    theme: AppTheme.light(),
    home: MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(scale)),
      child: Scaffold(body: SingleChildScrollView(child: w)),
    ),
  ),
);

void main() {
  test('streak counts back from today, or from yesterday', () {
    expect(riyazStreak(run(3).keys.toSet(), now), 3);
    expect(riyazStreak(run(2, skipToday: 1).keys.toSet(), now), 2);
    expect(riyazStreak(run(2, skipToday: 2).keys.toSet(), now), 0);
    expect(riyazStreak(<DateTime>{}, now), 0);
  });

  test('minutes add up per day', () {
    final Map<DateTime, int> m = minutesPerDay(<(DateTime, int)>[
      (DateTime(2026, 12, 19, 7), 10),
      (DateTime(2026, 12, 19, 20), 25),
    ]);
    expect(m, <DateTime, int>{DateTime(2026, 12, 19): 35});
  });

  testWidgets('7-day streak celebrates once, then never again', (t) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final Widget g = RiyazGarden(
      minutesByDay: run(7),
      now: now,
      celebrateFor: 's1',
    );
    await pump(t, g);
    await t.pumpAndSettle();
    expect(find.text('Your streak: 7 days'), findsOneWidget);
    expect(find.text('Seven days of riyaz!'), findsOneWidget);

    await t.pumpWidget(const SizedBox());
    await pump(t, g);
    await t.pumpAndSettle();
    expect(find.text('Seven days of riyaz!'), findsNothing);
  });

  testWidgets('parents see the child streak with no celebration', (t) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await pump(
      t,
      RiyazGarden(minutesByDay: run(8), now: now, who: 'Anika'),
      scale: 2,
    );
    await t.pumpAndSettle();
    expect(find.text('Anika’s streak: 8 days'), findsOneWidget);
    expect(find.text('Seven days of riyaz!'), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('no practice shows an invitation', (t) async {
    await pump(t, RiyazGarden(minutesByDay: const <DateTime, int>{}, now: now));
    expect(
      find.text('Practise today to plant your first seed.'),
      findsOneWidget,
    );
  });
}
