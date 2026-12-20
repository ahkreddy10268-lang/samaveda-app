import 'package:flutter_test/flutter_test.dart';
import 'package:hemanthreddy/design_system/design_system.dart' show SvPill;
import 'package:hemanthreddy/features/guardian/blueprint/parent_data.dart';
import 'package:hemanthreddy/features/guardian/blueprint/parent_stitch_fees.dart';
import 'package:hemanthreddy/features/guardian/blueprint/pp_shell.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';
import '../identity/identity_admin_test.dart' show app;

ParentFeeSample _fee(String status) =>
    ParentFeeSample.all.firstWhere((ParentFeeSample f) => f.status == status);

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
    Size size = const Size(412, 3000),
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

  test('rupees uses Indian grouping', () {
    expect(rupees(900), '₹900');
    expect(rupees(2400), '₹2,400');
    expect(rupees(12500), '₹12,500');
    expect(rupees(1250000), '₹12,50,000');
  });

  testWidgets('overview groups fees by status; child filter narrows them', (
    tester,
  ) async {
    await host(tester, const ParentFeesScreen());
    expect(
      find.text('ILLUSTRATIVE PREVIEW — NOT LIVE FINANCIAL DATA'),
      findsOneWidget,
    );
    expect(find.text('Overdue'), findsWidgets);
    expect(find.textContaining('Due date passed'), findsOneWidget);
    expect(find.text('Testchild Six'), findsWidgets);
    await tester.tap(find.text('Testchild Five').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('Due date passed'), findsNothing);
  });

  testWidgets('real accounts: honest fees-off states, no sample', (
    tester,
  ) async {
    await host(tester, const ParentFeesScreen(), data: _real);
    expect(
      find.text('Fee details are not available in the app yet.'),
      findsOneWidget,
    );
    expect(find.textContaining('(Sample)'), findsNothing);
    await host(tester, const ParentPaymentHistory(), data: _real);
    expect(
      find.text('Payment history is not available in the app yet.'),
      findsOneWidget,
    );
  });

  testWidgets('rejected fee explains why and offers resubmit; pay is never '
      'live', (tester) async {
    await host(tester, ParentFeeDetail(fee: _fee('Rejected')));
    expect(find.text("Why it wasn't accepted"), findsOneWidget);
    expect(find.textContaining('could not be matched'), findsOneWidget);
    await tester.tap(find.text('Resubmit Payment Details'));
    await tester.pumpAndSettle();
    expect(find.text('Placeholder Only — Not Operational'), findsOneWidget);
    await tester.tap(find.text('Bank Transfer'));
    await tester.pumpAndSettle();
    expect(find.text('[IFSC CODE — SUPPLIED BY ACADEMY]'), findsOneWidget);
    final Finder share = find.ancestor(
      of: find.text('Share Payment Details'),
      matching: find.byType(SvPill),
    );
    expect(tester.widget<SvPill>(share).onPressed, isNull);
    expect(
      tester
          .widgetList<TextField>(find.byType(TextField))
          .every((TextField f) => f.enabled == false),
      isTrue,
    );
  });

  testWidgets('confirmed fee has no Pay Now', (tester) async {
    await host(tester, ParentFeeDetail(fee: _fee('Confirmed')));
    expect(find.text('Pay Now'), findsNothing);
    expect(find.text('₹0'), findsOneWidget); // remaining balance
  });

  testWidgets('history filters and opens a payment detail', (tester) async {
    await host(tester, const ParentPaymentHistory());
    expect(find.textContaining('UTR', findRichText: true), findsNothing);
    await tester.tap(find.text('Rejected').first);
    await tester.pumpAndSettle();
    expect(find.text('Practice Workshop Fee (Approved Category)'), findsOne);
    await tester.tap(find.text('Practice Workshop Fee (Approved Category)'));
    await tester.pumpAndSettle();
    expect(find.text('Payment Detail'), findsOneWidget);
    expect(find.text('UTR1122334455 (Sample)'), findsOneWidget);
    await tester.tap(find.text('Submitted').first);
    await tester.pumpAndSettle();
  });

  testWidgets('every fee screen fits 2x text at 360dp', (tester) async {
    for (final ParentData d in <ParentData>[ParentData.preview, _real]) {
      for (final Widget w in <Widget>[
        const ParentFeesScreen(),
        const ParentPaymentHistory(),
        for (final String s in ParentFeeSample.groups) ...<Widget>[
          ParentFeeDetail(fee: _fee(s)),
          ParentPaymentInstructions(fee: _fee(s)),
        ],
      ]) {
        await host(tester, w, data: d, size: const Size(360, 8000), text: 2);
        expect(tester.takeException(), isNull, reason: '$w');
      }
    }
  });
}
