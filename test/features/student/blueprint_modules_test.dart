import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/features/identity/domain/session.dart';
import 'package:hemanthreddy/features/student/blueprint/bp_modules.dart';
import 'package:hemanthreddy/features/student/blueprint/bp_shell.dart';
import 'package:hemanthreddy/features/student/blueprint/student_data.dart';
import 'package:hemanthreddy/features/student/presentation/student_home.dart';

import '../../helpers/test_app.dart';
import '../identity/identity_admin_test.dart' show app;

const ActiveSession student = ActiveSession(uid: 's', role: AppRole.student);

/// Blueprint sample values that must never reach a real account.
const List<String> samples = <String>[
  '₹',
  'Ananya',
  'Guru Lakshmi',
  'Lakshmi Gurukkal',
  'Kochi',
  '+91 40 1234 5678',
  'support@saamaveda.academy',
  'TKT-',
  'iPhone 15',
  '75%',
];

Future<void> openEach(WidgetTester tester, StudentData data) async {
  setViewport(tester, logical: const Size(412, 915));
  await tester.pumpWidget(
    app(StudentHome(session: student, data: data, onSignOut: () {})),
  );
  await tester.pumpAndSettle();
  for (final BpModule m in BpModule.values) {
    final BuildContext ctx = tester.element(find.text('Quick Services'));
    openModule(ctx, m);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: m.name);
    expect(find.text('Being implemented'), findsNothing, reason: m.name);
    if (!data.synthetic) {
      for (final String s in samples) {
        expect(
          find.byWidgetPredicate(
            (Widget w) => w is Text && (w.data ?? '').contains(s),
          ),
          findsNothing,
          reason: '${m.name} shows sample "$s" to a real account',
        );
      }
    }
    Navigator.of(ctx).popUntil((Route<dynamic> r) => r.isFirst);
    await tester.pumpAndSettle();
  }
}

void main() {
  testWidgets('every module opens in preview', (tester) async {
    await openEach(tester, StudentData.preview);
  });

  testWidgets('real account: every module opens with no sample data', (
    tester,
  ) async {
    await openEach(tester, StudentData.forAccount('Student'));
  });

  testWidgets('real account: payment actions never fake success', (
    tester,
  ) async {
    setViewport(tester, logical: const Size(412, 915));
    await tester.pumpWidget(
      app(
        StudentHome(
          session: student,
          data: StudentData.forAccount('Student'),
          onSignOut: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    final BuildContext ctx = tester.element(find.text('Quick Services'));
    // Not awaited: the dialog stays open while we inspect it.
    unawaited(
      bpAct(ctx, action: 'Paying fees', simulate: () => fail('simulated')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Not available yet'), findsOneWidget);
  });

  testWidgets(
    'preview: fee payment walks review, confirm, processing, result',
    (tester) async {
      setViewport(tester, logical: const Size(412, 915));
      await tester.pumpWidget(
        app(
          StudentHome(
            session: student,
            data: StudentData.preview,
            onSignOut: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      openModule(tester.element(find.text('Quick Services')), BpModule.fees);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Pay Now'));
      await tester.tap(find.text('Pay Now'));
      await tester.pumpAndSettle();
      expect(find.text('Review Payment'), findsOneWidget);
      await tester.ensureVisible(find.text('Pay ₹5,900'));
      await tester.tap(find.text('Pay ₹5,900'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Processing Payment...'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.text('Payment Successful!'), findsOneWidget);
    },
  );
}
