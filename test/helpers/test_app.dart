import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/app/guest_shell.dart';
import 'package:hemanthreddy/core/content/media_ref.dart';
import 'package:hemanthreddy/core/theme/app_theme.dart';
import 'package:hemanthreddy/features/guest_home/domain/guest_home_content.dart';
import 'package:hemanthreddy/features/guest_home/presentation/guest_home_screen.dart';

/// The official name as the logo's screen-reader label. The logo carries the
/// name, so no text is drawn (`find.text` finds nothing).
final Finder officialNameLabel = find.byWidgetPredicate(
  (Widget w) =>
      w is Semantics && w.properties.label == 'SaMaVeDa Music Academy',
  description: 'logo labelled SaMaVeDa Music Academy',
);

/// Loads the bundled fonts so goldens render real type, not the test font.
Future<void> loadAppFonts() async {
  Future<void> family(String name, List<String> files) async {
    final FontLoader loader = FontLoader(name);
    for (final String file in files) {
      loader.addFont(rootBundle.load('assets/fonts/$file'));
    }
    await loader.load();
  }

  await family('CormorantGaramond', <String>[
    'CormorantGaramond-SemiBold.ttf',
    'CormorantGaramond-Bold.ttf',
  ]);
  await family('Manrope', <String>[
    'Manrope-Regular.ttf',
    'Manrope-Medium.ttf',
    'Manrope-SemiBold.ttf',
    'Manrope-Bold.ttf',
  ]);
}

/// Records every callback the screen fires.
class Taps {
  int bookDemo = 0;
  int viewAll = 0;
  int? tab;
  final List<String> courses = <String>[];
}

/// Guest shell + Guest Home, as the app mounts them.
Widget guestHomeApp({
  required GuestHomeContent content,
  ContentPolicy policy = ContentPolicy.review,
  Taps? taps,
  TextScaler? textScaler,
}) {
  final Taps t = taps ?? Taps();
  return ContentPolicyScope(
    policy: policy,
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.guest(),
      builder: textScaler == null
          ? null
          : (BuildContext context, Widget? child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: textScaler),
              child: child!,
            ),
      home: GuestShell(
        selectedIndex: 0,
        onTabSelected: (int i) => t.tab = i,
        body: GuestHomeScreen(
          content: content,
          onBookDemo: () => t.bookDemo++,
          onViewAllCourses: () => t.viewAll++,
          onCourseSelected: (CourseSummary c) => t.courses.add(c.id),
        ),
      ),
    ),
  );
}

/// Sets a logical viewport with system-bar insets (status 44, home 34 by
/// default — the Figma frame's iPhone values).
void setViewport(
  WidgetTester tester, {
  required Size logical,
  double dpr = 2,
  double top = 44,
  double bottom = 34,
}) {
  tester.view.devicePixelRatio = dpr;
  tester.view.physicalSize = logical * dpr;
  final FakeViewPadding insets = FakeViewPadding(
    top: top * dpr,
    bottom: bottom * dpr,
  );
  tester.view.padding = insets;
  tester.view.viewPadding = insets;
  addTearDown(tester.view.reset);
}

/// Pumps until raster images and SVGs have decoded.
Future<void> pumpAndDecode(WidgetTester tester, Widget app) async {
  await tester.pumpWidget(app);
  await tester.runAsync(() async {
    for (final Element element in find.byType(Image).evaluate()) {
      final Image image = element.widget as Image;
      try {
        await precacheImage(image.image, element);
      } catch (_) {
        // Missing assets fall back to the placeholder; nothing to decode.
      }
    }
    await Future<void>.delayed(const Duration(milliseconds: 200));
  });
  await tester.pumpAndSettle();
}
