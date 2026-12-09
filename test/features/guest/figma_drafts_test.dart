import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/core/content/media_ref.dart';
import 'package:hemanthreddy/core/theme/app_theme.dart';
import 'package:hemanthreddy/core/widgets/draft_content.dart';
import 'package:hemanthreddy/features/courses/presentation/courses_screen.dart';
import 'package:hemanthreddy/features/faculty/presentation/faculty_screen.dart';
import 'package:hemanthreddy/features/guest/data/figma_drafts.dart';
import 'package:hemanthreddy/features/guest/screens/figma_draft_views.dart';
import 'package:hemanthreddy/features/guest/screens/guest_info_screens.dart';

import '../../helpers/test_app.dart';

/// Owner decision 2026-11-28: Figma sample content appears only in
/// content-review builds, framed as Draft; client and store builds never
/// show it.
Widget app(Widget home, ContentPolicy policy) => ContentPolicyScope(
  policy: policy,
  child: MaterialApp(
    theme: AppTheme.guest(),
    home: Scaffold(body: home),
  ),
);

void main() {
  void none() {}
  final Map<String, (Widget, String)> screens = <String, (Widget, String)>{
    'Faculty': (
      FacultyScreen(onBack: none, onBookDemo: none, onExploreCourses: none),
      'Vocal teacher 2 (VT-02)',
    ),
    'Testimonials': (const TestimonialsScreen(), 'Testchild Nineteen'),
    'Contact': (
      ContactAcademyScreen(onBranchSelected: (_) {}),
      FigmaDrafts.officeHours.$1,
    ),
    'Privacy': (const LegalInformationScreen(), 'Information We Collect'),
  };

  for (final MapEntry<String, (Widget, String)> e in screens.entries) {
    testWidgets('${e.key}: Figma content only in review, framed as Draft', (
      tester,
    ) async {
      setViewport(tester, logical: const Size(402, 2400));
      await tester.pumpWidget(app(e.value.$1, ContentPolicy.review));
      await tester.pumpAndSettle();
      expect(find.textContaining(e.value.$2, findRichText: true), findsWidgets);
      expect(find.byType(DraftContent), findsWidgets);

      for (final ContentPolicy p in <ContentPolicy>[
        ContentPolicy.presentation,
        ContentPolicy.release,
      ]) {
        await tester.pumpWidget(app(e.value.$1, p));
        await tester.pumpAndSettle();
        expect(
          find.textContaining(e.value.$2, findRichText: true),
          findsNothing,
        );
        expect(find.byType(DraftAvatar), findsNothing);
      }
    });
  }

  testWidgets('a guru row opens the Figma profile', (tester) async {
    setViewport(tester, logical: const Size(402, 2400));
    await tester.pumpWidget(
      app(
        FacultyScreen(onBack: none, onBookDemo: none, onExploreCourses: none),
        ContentPolicy.review,
      ),
    );
    await tester.tap(find.text('Vocal teacher 2 (VT-02)'));
    await tester.pumpAndSettle();
    expect(find.byType(FacultyProfileScreen), findsOneWidget);
    expect(find.text('Specializations'), findsOneWidget);
  });

  testWidgets('no-results search suggests only the three approved courses', (
    tester,
  ) async {
    setViewport(tester, logical: const Size(402, 1400));
    await tester.pumpWidget(
      app(CoursesScreen(onCourseSelected: (_) {}), ContentPolicy.release),
    );
    await tester.enterText(find.byType(TextField).first, 'zzzz');
    await tester.pumpAndSettle();
    expect(find.text('POPULAR SEARCHES'), findsOneWidget);
    expect(find.textContaining('Veena'), findsNothing);
    await tester.tap(find.widgetWithText(TextButton, 'Violin'));
    await tester.pumpAndSettle();
    expect(find.text('POPULAR SEARCHES'), findsNothing);
  });
}
