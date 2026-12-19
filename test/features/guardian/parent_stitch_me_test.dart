import 'package:flutter_test/flutter_test.dart';
import 'package:hemanthreddy/design_system/design_system.dart' show SvPill;
import 'package:hemanthreddy/features/guardian/blueprint/parent_data.dart';
import 'package:hemanthreddy/features/guardian/blueprint/parent_stitch_child.dart';
import 'package:hemanthreddy/features/guardian/blueprint/parent_stitch_me.dart';
import 'package:hemanthreddy/features/guardian/blueprint/pp_shell.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';
import '../identity/identity_admin_test.dart' show app;

void main() {
  Future<void> host(
    WidgetTester tester,
    Widget page, {
    ParentData data = ParentData.preview,
    Size size = const Size(412, 3000),
    double text = 1,
  }) async {
    final bool fragment = page is ParentMeOnFamily;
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
        child: app(
          fragment
              ? Material(child: SingleChildScrollView(child: scope))
              : scope,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  tearDown(() => ParentScope.active = null);

  testWidgets('real accounts never show Me', (tester) async {
    final ParentData real = ParentData.forAccount(
      guardianId: 'g1',
      students: const <Never>[],
      links: const <Never>[],
    );
    expect(real.me, isNull);
    await host(tester, const ParentMeOnFamily(), data: real);
    expect(find.textContaining('Me —'), findsNothing);
  });

  testWidgets('a parent the admin ticked sees an honest My Learning', (
    tester,
  ) async {
    final ParentData real = ParentData.forAccount(
      guardianId: 'g1',
      students: const <Never>[],
      links: const <Never>[],
      learner: true,
    );
    expect(real.me, isNull);
    await host(tester, const ParentMeOnFamily(), data: real);
    expect(find.text('Me · My Learning'), findsOneWidget);
    expect(find.textContaining('once you are enrolled'), findsOneWidget);
    expect(find.textContaining('Next class'), findsNothing);
  });

  testWidgets('family shows Me, my next class with Join closed', (
    tester,
  ) async {
    await host(tester, const ParentMeOnFamily());
    expect(find.text('Me — Testparent'), findsOneWidget);
    expect(find.textContaining('Next class: Sun, 20 Dec'), findsOneWidget);
    final Finder join = find.ancestor(
      of: find.text('Join'),
      matching: find.byType(SvPill),
    );
    expect(tester.widget<SvPill>(join).onPressed, isNull);
    expect(find.text('3 items · 1 due for Me'), findsOneWidget);
  });

  testWidgets('my practice switches to schedule; family fees filter Me', (
    tester,
  ) async {
    await host(tester, const ParentMyPractice());
    expect(find.text('This week · 70 min'), findsOneWidget);
    await tester.tap(find.text('Schedule'));
    await tester.pumpAndSettle();
    expect(find.text('Upcoming Online Classes'), findsOneWidget);
    await host(tester, const ParentFamilyFees());
    expect(find.text('Pay Now'), findsOneWidget);
    await tester.ensureVisible(find.text('Testchild Five').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Testchild Five').first);
    await tester.pumpAndSettle();
    expect(find.text('Pay Now'), findsNothing);
    await tester.ensureVisible(find.text('Me').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Me').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pay Now'));
    await tester.pumpAndSettle();
    expect(find.text('Placeholder Only — Not Operational'), findsOneWidget);
  });

  testWidgets('online class details: no address, join closed', (tester) async {
    await host(tester, const ParentClassDetails(online: true));
    expect(find.text('Online · Video call'), findsOneWidget);
    expect(find.textContaining('Lumbini'), findsNothing);
    final Finder join = find.ancestor(
      of: find.text('Join Class'),
      matching: find.byType(SvPill),
    );
    expect(tester.widget<SvPill>(join).onPressed, isNull);
  });

  testWidgets('Me screens fit 2x text at 360dp', (tester) async {
    for (final Widget w in <Widget>[
      const ParentMeOnFamily(),
      const ParentMyLearning(),
      const ParentMyPractice(),
      const ParentMyPractice(tab: 1),
      const ParentFamilyFees(),
      const ParentClassDetails(online: true),
    ]) {
      await host(tester, w, size: const Size(360, 6000), text: 2);
      expect(tester.takeException(), isNull, reason: '$w');
    }
  });
}
