import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/design_system/design_system.dart';

import '../tools/screen_export_test.dart' show roleScreens;

/// Batch 6: every role tab root meets the tap-target, label and contrast
/// guidelines and lays out without overflow at text scale 1.0, 1.3 and 2.0.
void main() {
  for (final r in roleScreens()) {
    for (final double scale in <double>[1.0, 1.3, 2.0]) {
      testWidgets('${r.role} tabs at ${scale}x', (WidgetTester t) async {
        final SemanticsHandle semantics = t.ensureSemantics();
        t.view.physicalSize = const Size(402, 874);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        t.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(t.platformDispatcher.clearAllTestValues);
        for (final String tab in r.tabs) {
          await t.pumpWidget(
            MaterialApp(
              key: UniqueKey(),
              theme: r.theme ?? SvTheme.light(),
              builder: (BuildContext c, Widget? child) => MediaQuery(
                data: MediaQuery.of(c)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: child!,
              ),
              home: r.home(),
            ),
          );
          await t.pumpAndSettle();
          await t.tap(find.text(tab).last);
          await t.pumpAndSettle();
          final String where = '${r.role} › $tab at ${scale}x';
          expect(t.takeException(), isNull, reason: where);
          await expectLater(t, meetsGuideline(androidTapTargetGuideline));
          await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(t, meetsGuideline(textContrastGuideline));
        }
        semantics.dispose();
      });
    }
  }
}
