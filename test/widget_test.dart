import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/features/booking/presentation/book_demo_screen.dart';
import 'package:hemanthreddy/features/guest_home/presentation/guest_home_screen.dart';

import 'helpers/first_run.dart';
import 'helpers/test_app.dart';

/// Guest Home's own vertical list (its sections build lazily).
Finder get homeScroll => find
    .descendant(
      of: find.byType(GuestHomeScreen),
      matching: find.byType(Scrollable),
    )
    .first;

void main() {
  testWidgets('Guest Home wires tabs and demo booking', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1206, 2622);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await launchApp(tester, returningUser: true);
    expect(officialNameLabel, findsOneWidget);
    expect(find.text('SaMaVeDa Music Academy'), findsNothing);

    // G14 "Explore All Courses" opens the Course Directory.
    await tester.scrollUntilVisible(
      find.text('Explore All Courses →'),
      300,
      scrollable: homeScroll,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Explore All Courses →'));
    await tester.pumpAndSettle();
    expect(find.text('Explore Our Courses'), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    // Home keeps its scroll position; bring the hero CTA back into view.
    await tester.scrollUntilVisible(
      find.text('Request a Free Demo →'),
      300,
      scrollable: homeScroll,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Request a Free Demo →'));
    await tester.pumpAndSettle();
    expect(find.byType(DemoRequestScreen), findsOneWidget);
  });

  testWidgets('Android Back on a non-Home tab returns to Home', (tester) async {
    tester.view.physicalSize = const Size(1206, 2622);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await launchApp(tester, returningUser: true);
    await tester.tap(find.text('Events'));
    await tester.pumpAndSettle();

    final popped = await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(popped, isTrue, reason: 'Back was handled, app did not exit');
    // The shell's tab stack (each tab also stacks its own pages).
    expect(
      tester.widget<IndexedStack>(find.byType(IndexedStack).first).index,
      0,
    );
  });
}
