@Tags(<String>['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/core/content/media_ref.dart';
import 'package:hemanthreddy/features/guest_home/data/guest_home_content_source.dart';

import '../../helpers/fixtures.dart';
import '../../helpers/test_app.dart';

/// Visual references for review against Figma node 12652:20730.
/// Goldens are rendered on Linux; regenerate per platform with
/// `flutter test --update-goldens --tags golden`.
void main() {
  setUpAll(loadAppFonts);

  testWidgets('approved content, Figma frame width (402 × 874)', (
    tester,
  ) async {
    setViewport(tester, logical: const Size(402, 874));
    await pumpAndDecode(
      tester,
      guestHomeApp(content: GuestHomeContentSource.approved),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/guest_home_approved_402.png'),
    );
  });

  testWidgets('approved content, small Android (360 × 800)', (tester) async {
    setViewport(tester, logical: const Size(360, 800), top: 24, bottom: 48);
    await pumpAndDecode(
      tester,
      guestHomeApp(content: GuestHomeContentSource.approved),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/guest_home_approved_360.png'),
    );
  });

  testWidgets('release build: image slots without approved assets', (
    tester,
  ) async {
    setViewport(tester, logical: const Size(402, 874));
    await pumpAndDecode(
      tester,
      guestHomeApp(
        content: GuestHomeContentSource.approved,
        policy: ContentPolicy.release,
      ),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/guest_home_release_402.png'),
    );
  });

  testWidgets('full layout fixture vs Figma frame (402 × 1359)', (
    tester,
  ) async {
    setViewport(tester, logical: const Size(402, 1359));
    await pumpAndDecode(tester, guestHomeApp(content: fullLayoutFixture));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/guest_home_full_layout_402.png'),
    );
  });
}
