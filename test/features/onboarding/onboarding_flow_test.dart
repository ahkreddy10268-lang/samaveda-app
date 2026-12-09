import 'package:flutter_test/flutter_test.dart';
import 'package:hemanthreddy/design_system/design_system.dart' show SvPill;
import 'package:hemanthreddy/features/guest/screens/my_journey_screen.dart';
import 'package:hemanthreddy/features/identity/presentation/sign_in_screens.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/app/samaveda_app.dart';
import 'package:hemanthreddy/core/content/media_ref.dart';
import 'package:hemanthreddy/core/theme/app_theme.dart';
import 'package:hemanthreddy/features/guest/guest_shell.dart';
import 'package:hemanthreddy/features/booking/presentation/book_demo_screen.dart';
import 'package:hemanthreddy/features/onboarding/data/onboarding_content.dart';
import 'package:hemanthreddy/features/onboarding/presentation/onboarding_screen.dart';
import 'package:hemanthreddy/features/onboarding/presentation/splash_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/first_run.dart';
import '../../helpers/test_app.dart';

const List<OnboardingPage> pages = OnboardingContent.pages;

Finder get skip => find.bySemanticsLabel('Skip introduction');

Future<void> tapNext(WidgetTester tester) async {
  await tester.tap(find.text('Next'));
  await tester.pumpAndSettle();
}

void main() {
  // Every test sets its own viewport; 412×915 is the Pixel 8 logical size.
  group('Splash', () {
    testWidgets('shows the approved name and logo slot, then onboarding', (
      tester,
    ) async {
      setViewport(tester, logical: const Size(412, 915));
      SharedPreferences.setMockInitialValues(<String, Object>{});
      await tester.pumpWidget(const SaMaVeDaApp(splashDuration: testSplash));

      expect(find.byType(SplashScreen), findsOneWidget);
      expect(officialNameLabel, findsOneWidget);
      expect(find.text('SaMaVeDa Music Academy'), findsNothing);
      expect(find.text('S'), findsNothing, reason: 'the real logo replaces it');
      expect(
        find.byWidgetPredicate(
          (Widget w) =>
              w is Image &&
              w.image is AssetImage &&
              (w.image as AssetImage).assetName ==
                  'assets/brand/saamaveda_logo.png',
        ),
        findsOneWidget,
      );
      // Figma's unapproved wording is not used.
      expect(find.textContaining('SAAMAVEDA'), findsNothing);
      expect(
        find.textContaining('Classical Music', findRichText: true),
        findsNothing,
      );

      await tester.pump(testSplash + const Duration(milliseconds: 50));
      await tester.pumpAndSettle();
      expect(find.byType(SplashScreen), findsNothing);
      expect(find.text(pages[0].title), findsOneWidget);
    });

    testWidgets('returning user goes straight to Guest Home', (tester) async {
      setViewport(tester, logical: const Size(412, 915));
      await launchApp(tester, returningUser: true);
      expect(find.byType(OnboardingScreen), findsNothing);
      expect(find.byType(GuestTabs), findsOneWidget);
    });
  });

  group('Onboarding pages', () {
    testWidgets('all three Figma pages, in order, with Next and dots', (
      tester,
    ) async {
      setViewport(tester, logical: const Size(412, 915));
      await launchApp(tester, returningUser: false);

      for (int i = 0; i < pages.length; i++) {
        expect(find.text(pages[i].eyebrow.toUpperCase()), findsOneWidget);
        expect(find.text(pages[i].title), findsOneWidget);
        expect(
          find.text(pages[i].body),
          findsNothing,
          reason: 'client builds hide unverified body copy',
        );
        expect(find.bySemanticsLabel('Page ${i + 1} of 3'), findsOneWidget);
        expect(skip, findsOneWidget);
        if (i < pages.length - 1) {
          expect(find.text(OnboardingContent.bookDemo), findsNothing);
          await tapNext(tester);
        }
      }
      expect(find.text('Next'), findsNothing);
      expect(find.text(OnboardingContent.bookDemo), findsOneWidget);
      expect(find.text(OnboardingContent.explore), findsOneWidget);
    });

    testWidgets('release builds hide the unverified body copy', (tester) async {
      setViewport(tester, logical: const Size(412, 915));
      await tester.pumpWidget(
        ContentPolicyScope(
          policy: ContentPolicy.release,
          child: MaterialApp(
            theme: AppTheme.light(),
            home: OnboardingScreen(onFinished: (_, _) {}),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(pages[0].title), findsOneWidget);
      expect(find.text(pages[0].body), findsNothing);
      expect(
        find.byKey(const ValueKey<String>('image-placeholder')),
        findsWidgets,
      );
    });

    testWidgets('content-review builds show the body copy', (tester) async {
      setViewport(tester, logical: const Size(412, 915));
      await tester.pumpWidget(
        ContentPolicyScope(
          policy: ContentPolicy.review,
          child: MaterialApp(
            theme: AppTheme.light(),
            home: OnboardingScreen(onFinished: (_, _) {}),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(pages[0].body), findsOneWidget);
    });

    testWidgets('swiping also changes page', (tester) async {
      setViewport(tester, logical: const Size(412, 915));
      await launchApp(tester, returningUser: false);
      await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
      await tester.pumpAndSettle();
      expect(find.text(pages[1].title), findsOneWidget);
    });

    testWidgets('Android Back goes to the previous page', (tester) async {
      setViewport(tester, logical: const Size(412, 915));
      await launchApp(tester, returningUser: false);
      await tapNext(tester);
      await tapNext(tester);

      expect(await tester.binding.handlePopRoute(), isTrue);
      await tester.pumpAndSettle();
      expect(find.text(pages[1].title), findsOneWidget);

      expect(await tester.binding.handlePopRoute(), isTrue);
      await tester.pumpAndSettle();
      expect(find.text(pages[0].title), findsOneWidget);
    });
  });

  group('Finishing onboarding', () {
    for (final int page in <int>[0, 2]) {
      testWidgets('Skip on page ${page + 1} opens Login', (tester) async {
        setViewport(tester, logical: const Size(412, 915));
        await launchApp(tester, returningUser: false);
        for (int i = 0; i < page; i++) {
          await tapNext(tester);
        }

        await tester.tap(skip);
        await tester.pumpAndSettle();

        expect(find.byType(OnboardingScreen), findsNothing);
        expect(find.byType(SignInScreen), findsOneWidget);

        await tester.tap(find.text('Guest'));
        await tester.pumpAndSettle();
        expect(find.byType(GuestTabs), findsOneWidget);
      });
    }

    testWidgets('Explore Academy opens Login, then Guest Home', (tester) async {
      setViewport(tester, logical: const Size(412, 915));
      await launchApp(tester, returningUser: false);
      await tapNext(tester);
      await tapNext(tester);

      await tester.tap(find.text(OnboardingContent.explore));
      await tester.pumpAndSettle();
      expect(find.byType(SignInScreen), findsOneWidget);
      await tester.tap(find.text('Guest'));
      await tester.pumpAndSettle();

      expect(find.byType(GuestTabs), findsOneWidget);
      // Back from Guest Home must not return to onboarding.
      expect(find.byType(OnboardingScreen), findsNothing);
    });

    testWidgets('Book a Free Demo Class opens booking over Guest Home', (
      tester,
    ) async {
      setViewport(tester, logical: const Size(412, 915));
      await launchApp(tester, returningUser: false);
      await tapNext(tester);
      await tapNext(tester);

      await tester.tap(find.text(OnboardingContent.bookDemo));
      await tester.pumpAndSettle();
      expect(find.byType(DemoRequestScreen), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(DemoRequestScreen), findsNothing);
      expect(find.byType(GuestTabs), findsOneWidget);
    });

    testWidgets('every signed-out launch shows onboarding again (D77)', (
      tester,
    ) async {
      setViewport(tester, logical: const Size(412, 915));
      await launchApp(tester, returningUser: false);
      await tester.tap(skip);
      await tester.pumpAndSettle();

      // Relaunch with the same stored preferences.
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(const SaMaVeDaApp(splashDuration: testSplash));
      await tester.pump(testSplash + const Duration(milliseconds: 50));
      await tester.pumpAndSettle();
      expect(find.byType(OnboardingScreen), findsOneWidget);
      expect(find.byType(GuestTabs), findsNothing);
    });

    testWidgets('My Journey › View introduction replays it, Skip returns', (
      tester,
    ) async {
      setViewport(tester, logical: const Size(412, 2000));
      await launchApp(tester, returningUser: true);
      await tester.tap(find.text('Journey'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('View introduction'),
        300,
        scrollable: find
            .descendant(
              of: find.byType(MyJourneyScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('View introduction'));
      await tester.pumpAndSettle();
      expect(find.text(pages[0].title), findsOneWidget);

      await tester.tap(skip);
      await tester.pumpAndSettle();
      expect(find.byType(OnboardingScreen), findsNothing);
      expect(find.byType(MyJourneyScreen), findsOneWidget);
    });
  });

  group('Layout', () {
    const Map<String, Size> sizes = <String, Size>{
      'small Android 360×640': Size(360, 640),
      'Figma 402×874': Size(402, 874),
      'Pixel 8 412×915': Size(412, 915),
      'tablet 800×1280': Size(800, 1280),
    };
    for (final MapEntry<String, Size> size in sizes.entries) {
      for (final double scale in <double>[1, 1.3, 2]) {
        testWidgets('${size.key} at text ×$scale: no overflow', (tester) async {
          setViewport(tester, logical: size.value, top: 24, bottom: 24);
          Widget scaled(Widget home) => MaterialApp(
            theme: AppTheme.light(),
            builder: (BuildContext context, Widget? child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
            home: home,
          );

          await tester.pumpWidget(
            scaled(
              SplashScreen(
                brandName: 'SaMaVeDa Music Academy',
                load: () async => true,
                onReady: (_, _) {},
                minDuration: testSplash,
              ),
            ),
          );
          await tester.pump(const Duration(milliseconds: 500));
          expect(tester.takeException(), isNull);

          await tester.pumpWidget(
            scaled(OnboardingScreen(onFinished: (_, _) {})),
          );
          await tester.pumpAndSettle();
          for (int i = 0; i < pages.length; i++) {
            expect(tester.takeException(), isNull, reason: 'page ${i + 1}');
            if (i < pages.length - 1) await tapNext(tester);
          }
          // Actions stay reachable and at least 48 dp tall.
          for (final String label in <String>[
            OnboardingContent.bookDemo,
            OnboardingContent.explore,
          ]) {
            final Finder button = find.ancestor(
              of: find.text(label),
              matching: find.byWidgetPredicate(
                (Widget w) => w is ButtonStyleButton || w is SvPill,
              ),
            );
            expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
          }
          expect(tester.getSize(skip).height, greaterThanOrEqualTo(48));
        });
      }
    }
  });
}
