import 'package:flutter_test/flutter_test.dart';
import 'package:hemanthreddy/design_system/design_system.dart' show SvPill;
import 'package:hemanthreddy/features/guardian/blueprint/parent_data.dart';
import 'package:hemanthreddy/features/guardian/blueprint/parent_stitch_linking.dart';
import 'package:hemanthreddy/features/guardian/blueprint/pp_shell.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';
import '../identity/identity_admin_test.dart' show app;

final ParentData _real = ParentData.forAccount(
  guardianId: 'g1',
  students: const <Never>[],
  links: const <Never>[],
);

void main() {
  Future<void> host(
    WidgetTester tester,
    Widget page, {
    ParentData data = ParentData.preview,
    Size size = const Size(412, 2400),
    double text = 1,
  }) async {
    setViewport(tester, logical: size);
    final ParentScope scope = ParentScope(
      data: data,
      childIndex: 0,
      onSignOut: () {},
      selectTab: (_) {},
      selectChild: (_) {},
      child: page,
    );
    ParentScope.active = scope;
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(text)),
        child: app(scope),
      ),
    );
    await tester.pumpAndSettle();
  }

  tearDown(() => ParentScope.active = null);

  testWidgets('guide: three steps; success preview only on sample data', (
    tester,
  ) async {
    await host(tester, const ParentLinkingGuide());
    expect(find.text('Verification'), findsOneWidget);
    await tester.tap(find.text('Preview: once your child is linked'));
    await tester.pumpAndSettle();
    expect(find.text('Your Family Is Connected!'), findsOneWidget);
    expect(find.text('Testchild Five'), findsOneWidget);
    await host(tester, const ParentLinkingGuide(), data: _real);
    expect(find.text('Preview: once your child is linked'), findsNothing);
  });

  testWidgets('enrol another: continue waits for a choice, then says '
      'admissions are not in the app yet', (tester) async {
    await host(tester, const ParentEnrolAnother());
    Finder pill() => find.ancestor(
      of: find.text('Continue to Admission'),
      matching: find.byType(SvPill),
    );
    expect(tester.widget<SvPill>(pill()).onPressed, isNull);
    await tester.tap(find.text('Myself'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue to Admission'));
    await tester.pumpAndSettle();
    expect(find.text('Admissions open in the app soon'), findsOneWidget);
    expect(find.textContaining('enrol you by phone'), findsOneWidget);
  });

  testWidgets('linking screens fit 2x text at 360dp', (tester) async {
    for (final Widget w in <Widget>[
      const ParentLinkingGuide(),
      const ParentChildLinked(),
      const ParentEnrolAnother(),
    ]) {
      await host(tester, w, size: const Size(360, 4000), text: 2);
      expect(tester.takeException(), isNull, reason: '$w');
    }
  });
}
