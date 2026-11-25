import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/features/booking/presentation/book_demo_screen.dart';

import 'helpers/first_run.dart';

void main() {
  testWidgets('Guest Home wires tabs and demo booking', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1206, 2622);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await launchApp(tester, returningUser: true);
    expect(find.text('SaMaVeDa Music Academy'), findsOneWidget);

    await tester.tap(find.text('VIEW ALL'));
    await tester.pumpAndSettle();
    expect(find.text('Course Directory'), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Book a Free Demo Class'));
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
    expect(tester.widget<IndexedStack>(find.byType(IndexedStack)).index, 0);
  });
}
