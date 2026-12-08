import 'package:flutter_test/flutter_test.dart';
import 'package:hemanthreddy/features/guest/screens/guest_info_screens.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/core/platform/external_links.dart';
import 'package:hemanthreddy/features/branches/data/branch_catalog.dart';
import 'package:hemanthreddy/features/about/presentation/about_screen.dart';
import 'package:hemanthreddy/features/branches/presentation/branch_detail_screen.dart';
import 'package:hemanthreddy/features/branches/presentation/branches_screen.dart';
import 'package:hemanthreddy/features/guest/screens/my_journey_screen.dart';
import 'package:hemanthreddy/features/faculty/presentation/faculty_screen.dart';

import '../helpers/first_run.dart';
import '../helpers/test_app.dart';
import 'identity/identity_admin_test.dart' show app;

void main() {
  late List<Uri> opened;
  late bool openSucceeds;
  final Future<bool> Function(Uri) original = ExternalLinks.opener;

  setUp(() {
    opened = <Uri>[];
    openSucceeds = true;
    ExternalLinks.opener = (Uri u) async {
      opened.add(u);
      return openSucceeds;
    };
  });
  tearDown(() => ExternalLinks.opener = original);

  Future<void> showBranch(WidgetTester tester, String id) async {
    setViewport(tester, logical: const Size(412, 915));
    await tester.pumpWidget(
      // The guest shell supplies the Scaffold in the app.
      app(
        Scaffold(
          body: BranchDetailScreen(
            branch: BranchCatalog.byId(id)!,
            onBack: () {},
            onBookDemo: () {},
            onCourseSelected: (_) {},
            onBranchSelected: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('Branch location', () {
    for (final String id in <String>[
      'gachibowli',
      'kondapur',
      'nallagandla',
      'miyapur',
      'madinaguda',
    ]) {
      testWidgets('$id opens its confirmed locality in Maps', (tester) async {
        await showBranch(tester, id);
        final String name = BranchCatalog.byId(id)!.name;
        await tester.tap(find.text('Open in Google Maps'));
        await tester.pump();
        expect(opened.single.host, 'www.google.com');
        expect(opened.single.queryParameters['query'], '$name, Hyderabad');
        // No street address is verified, so there are no directions to it.
        expect(find.text('Get directions'), findsNothing);
      });
    }

    testWidgets('says so when no app can open Maps', (tester) async {
      openSucceeds = false;
      await showBranch(tester, 'miyapur');
      await tester.tap(find.text('Open in Google Maps'));
      await tester.pumpAndSettle();
      expect(find.text("Couldn't open Maps on this device."), findsOneWidget);
    });

    test('Maps links are well formed', () {
      expect(
        ExternalLinks.mapsDirections('A & B, Hyderabad').toString(),
        'https://www.google.com/maps/dir/?api=1&destination=A+%26+B%2C+Hyderabad',
      );
      expect(
        ExternalLinks.phone('+91 98480 22338').toString(),
        'tel:+919848022338',
      );
    });
  });

  group('Our gurus', () {
    testWidgets('an honest unavailable state, never sample teachers', (
      tester,
    ) async {
      int demos = 0;
      setViewport(tester, logical: const Size(412, 915));
      await tester.pumpWidget(
        app(
          Scaffold(
            body: FacultyScreen(
              onBack: () {},
              onBookDemo: () => demos++,
              onExploreCourses: () {},
            ),
          ),
        ),
      );
      expect(find.text('Faculty profiles are coming'), findsOneWidget);
      expect(find.textContaining('Guru '), findsNothing);
      await tester.tap(find.text('Book a Free Demo Class'));
      expect(demos, 1);
    });

    testWidgets('My Journey → Our Teachers → Back returns to My Journey', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1206, 2622);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await launchApp(tester, returningUser: true);
      await tester.tap(find.text('Journey'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Our Teachers'));
      await tester.pumpAndSettle();
      expect(find.byType(FacultyScreen), findsOneWidget);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.byType(FacultyScreen), findsNothing);
      expect(find.byType(MyJourneyScreen), findsOneWidget);
    });
  });

  group('Zero dead ends', () {
    Future<void> phone(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1206, 2622);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await launchApp(tester, returningUser: true);
    }

    testWidgets('My Journey → About SaMaVeDa → Back returns to My Journey', (
      tester,
    ) async {
      await phone(tester);
      await tester.tap(find.text('Journey'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('About SaMaVeDa'),
        400,
        scrollable: find
            .descendant(
              of: find.byType(MyJourneyScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('About SaMaVeDa'));
      await tester.pumpAndSettle();
      expect(find.byType(AboutScreen), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(AboutScreen), findsNothing);
      expect(find.byType(MyJourneyScreen), findsOneWidget);
    });

    testWidgets('My Journey → Find a branch → Back returns to My Journey', (
      tester,
    ) async {
      await phone(tester);
      await tester.tap(find.text('Journey'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Find a branch'),
        300,
        scrollable: find
            .descendant(
              of: find.byType(MyJourneyScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(find.text('Sent a demo request?'), findsOneWidget);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Find a branch'));
      await tester.pumpAndSettle();
      expect(find.byType(BranchesScreen), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(BranchesScreen), findsNothing);
      expect(find.byType(MyJourneyScreen), findsOneWidget);
    });

    testWidgets('Events (Community Hub) → Academy Moments → Back returns', (
      tester,
    ) async {
      await phone(tester);
      await tester.tap(find.text('Events'));
      await tester.pumpAndSettle();
      expect(find.text('Community Hub'), findsOneWidget);
      await tester.tap(find.text('Academy Moments'));
      await tester.pumpAndSettle();
      expect(find.byType(AcademyMomentsScreen), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(AcademyMomentsScreen), findsNothing);
      expect(find.text('Community Hub'), findsOneWidget);
    });
  });
}
