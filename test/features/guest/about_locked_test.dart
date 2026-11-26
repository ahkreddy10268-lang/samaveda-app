import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/core/content/media_ref.dart';
import 'package:hemanthreddy/core/theme/app_theme.dart';
import 'package:hemanthreddy/core/widgets/app_bottom_nav.dart';
import 'package:hemanthreddy/core/widgets/draft_content.dart';
import 'package:hemanthreddy/features/about/data/about_content.dart';
import 'package:hemanthreddy/features/about/presentation/about_screen.dart';
import 'package:hemanthreddy/features/branches/presentation/branch_detail_screen.dart';
import 'package:hemanthreddy/features/guest/screens/locked_feature_screen.dart';
import 'package:hemanthreddy/features/guest_home/presentation/widgets/course_card.dart';

import '../../helpers/first_run.dart';
import '../../helpers/test_app.dart';

Widget host(
  Widget child, {
  ContentPolicy policy = ContentPolicy.presentation,
  double scale = 1,
}) => ContentPolicyScope(
  policy: policy,
  child: MaterialApp(
    theme: AppTheme.light(),
    builder: (BuildContext context, Widget? c) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: c!,
    ),
    home: Scaffold(body: child),
  ),
);

Widget about() => AboutScreen(
  onBack: () {},
  onBookDemo: () {},
  onCourseSelected: (_) {},
  onBranchSelected: (_) {},
);

Finder get draftLabel => find.text(DraftContent.label.toUpperCase());

void main() {
  group('About SaMaVeDa', () {
    testWidgets('client build: confirmed facts only', (tester) async {
      setViewport(tester, logical: const Size(412, 2600));
      await tester.pumpWidget(host(about()));
      expect(find.text(AboutScreen.title), findsOneWidget);
      expect(
        find.text(
          'SaMaVeDa Music Academy teaches Vocal, Violin and Keyboard across '
          'five branches.',
        ),
        findsOneWidget,
      );
      expect(find.text('3'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
      expect(find.byType(CourseCard), findsNWidgets(3));
      expect(find.textContaining('Branch'), findsWidgets);
      for (final String s in <String>[
        '2011',
        '500+',
        'Awards',
        'Akademi',
        AboutContent.phone.value,
        AboutContent.email.value,
      ]) {
        expect(find.textContaining(s), findsNothing, reason: s);
      }
      expect(draftLabel, findsNothing);
    });

    testWidgets('review build: Figma story framed as Draft', (tester) async {
      setViewport(tester, logical: const Size(412, 3200));
      await tester.pumpWidget(host(about(), policy: ContentPolicy.review));
      expect(find.textContaining('Founded in 2011'), findsOneWidget);
      expect(find.text('500+'), findsOneWidget);
      expect(draftLabel, findsWidgets);
      expect(find.textContaining('Saamaveda'), findsNothing);
    });
  });

  group('Locked Learning and Schedule', () {
    for (final LockedFeature f in LockedFeature.values) {
      testWidgets('${f.name}: explains, offers demo and courses', (
        tester,
      ) async {
        setViewport(tester, logical: const Size(412, 915));
        int booked = 0;
        int explored = 0;
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light(),
            home: LockedFeatureScreen(
              feature: f,
              onBookDemo: () => booked++,
              onExploreCourses: () => explored++,
            ),
          ),
        );
        expect(find.text(f.title), findsOneWidget);
        expect(find.text(f.message), findsOneWidget);
        for (final (String t, _) in f.figmaFeatures.value) {
          expect(find.text(t), findsNothing, reason: 'unverified: $t');
        }
        await tester.tap(find.text('Book a Free Demo Class'));
        await tester.tap(find.text('Explore our courses'));
        expect((booked, explored), (1, 1));
      });
    }
  });

  group('My Journey navigation', () {
    testWidgets('About opens in the Journey tab; branch → Back → About → '
        'Back → Journey', (tester) async {
      setViewport(tester, logical: const Size(412, 2600));
      await launchApp(tester, returningUser: true);
      await tester.tap(find.text('Journey'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel(RegExp('^About SaMaVeDa')));
      await tester.pumpAndSettle();
      expect(find.byType(AboutScreen), findsOneWidget);
      expect(find.byType(AppBottomNav), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Miyapur Branch'));
      await tester.pumpAndSettle();
      expect(find.byType(BranchDetailScreen), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(AboutScreen), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(AboutScreen), findsNothing);
      expect(find.text('My Journey'), findsOneWidget);
    });

    testWidgets('Learning is locked for guests and routes to Courses', (
      tester,
    ) async {
      setViewport(tester, logical: const Size(412, 2600));
      await launchApp(tester, returningUser: true);
      await tester.tap(find.text('Journey'));
      await tester.pumpAndSettle();
      expect(
        find.bySemanticsLabel(RegExp('Learning.*members only')),
        findsOneWidget,
      );
      await tester.tap(find.bySemanticsLabel(RegExp('^Learning')));
      await tester.pumpAndSettle();
      expect(find.text(LockedFeature.learning.title), findsOneWidget);
      await tester.tap(find.text('Explore our courses'));
      await tester.pumpAndSettle();
      expect(find.byType(LockedFeatureScreen), findsNothing);
      expect(find.text('Course Directory'), findsOneWidget);
    });
  });

  group('Layout', () {
    for (final Size size in <Size>[
      const Size(360, 800),
      const Size(402, 874),
    ]) {
      for (final double scale in <double>[1, 2]) {
        testWidgets('${size.width.toInt()} dp at text ×$scale', (tester) async {
          setViewport(tester, logical: size);
          for (final ContentPolicy p in <ContentPolicy>[
            ContentPolicy.presentation,
            ContentPolicy.review,
          ]) {
            await tester.pumpWidget(host(about(), policy: p, scale: scale));
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull, reason: 'about $p');
            for (final LockedFeature f in LockedFeature.values) {
              await tester.pumpWidget(
                host(
                  LockedFeatureScreen(
                    feature: f,
                    onBookDemo: () {},
                    onExploreCourses: () {},
                  ),
                  policy: p,
                  scale: scale,
                ),
              );
              await tester.pumpAndSettle();
              expect(tester.takeException(), isNull, reason: '${f.name} $p');
            }
          }
        });
      }
    }
  });
}
