import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/features/identity/domain/session.dart';
import 'package:hemanthreddy/features/student/blueprint/bp_modules.dart';
import 'package:hemanthreddy/features/student/blueprint/bp_notifications.dart';
import 'package:hemanthreddy/features/student/blueprint/bp_shell.dart';
import 'package:hemanthreddy/features/student/blueprint/student_data.dart';
import 'package:hemanthreddy/features/student/presentation/student_home.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/test_app.dart';
import '../identity/identity_admin_test.dart' show app;

const ActiveSession student = ActiveSession(uid: 's', role: AppRole.student);

/// Blueprint sample values that must never reach a real account.
const List<String> samples = <String>[
  '₹',
  'Testchild Five',
  'Your Vocal teacher',
  'Your Vocal teacher',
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
    final BuildContext ctx = tester.element(find.text('Quick Actions'));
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
  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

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
    final BuildContext ctx = tester.element(find.text('Quick Actions'));
    // Not awaited: the dialog stays open while we inspect it.
    unawaited(
      bpAct(ctx, action: 'Paying fees', simulate: () => fail('simulated')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Not available yet'), findsOneWidget);
  });

  test('no student route reaches a payment screen (static)', () {
    // The archived fee, membership and payment screens stay in the repo but
    // nothing outside their own files may build them or import their files.
    const Set<String> archived = <String>{
      'lib/features/student/blueprint/bp_fees.dart',
      'lib/features/student/blueprint/bp_membership.dart',
      'lib/features/student/blueprint/bp_payment.dart',
    };
    final RegExp screens = RegExp(
      r'\b(FeeStatus|PaymentHistory|PaymentDetail|InstallmentSchedule|'
      r'PaymentReview|FeePaymentResult|PaymentProcessing|MembershipOverview|'
      r'BenefitsDetail|ComparePlans|UpgradePlan|MembershipRenewal|'
      r'MembershipPayment|MembershipPaymentResult|InvoiceDetail|'
      r'ReceiptViewer|MembershipHistory)\b',
    );
    final RegExp imports = RegExp(
      r"import '[^']*(bp_fees|bp_membership)\.dart'",
    );
    final List<String> hits = <String>[
      for (final FileSystemEntity f in Directory(
        'lib',
      ).listSync(recursive: true))
        if (f is File && f.path.endsWith('.dart') && !archived.contains(f.path))
          for (final String line in f.readAsLinesSync())
            if (screens.hasMatch(line) || imports.hasMatch(line))
              '${f.path}: ${line.trim()}',
    ];
    expect(hits, isEmpty);
  });

  testWidgets('fee notification detail has no payment buttons', (tester) async {
    setViewport(tester, logical: const Size(412, 915));
    final StudentNotification fee = StudentData.preview.notifications
        .firstWhere((StudentNotification n) => n.category == 'Fee Status');
    await tester.pumpWidget(
      app(
        StudentScope(
          data: StudentData.preview,
          onSignOut: () {},
          selectTab: (_) {},
          child: NotificationDetail(n: fee),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(fee.title), findsOneWidget);
    expect(find.text('Pay Now'), findsNothing);
    expect(find.text('View Fee Details'), findsNothing);
  });

  testWidgets('D97: Fees, Membership, Downloads, Certificates and Support '
      'have no menu entry on Home or Me', (tester) async {
    setViewport(tester, logical: const Size(412, 2400));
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
    const List<String> hidden = <String>[
      'Fee Status',
      'Membership',
      'Membership and fees',
      'Downloads',
      // Bare 'Certificates' stays: the Home stats count is not a link.
      'Certificates and achievements',
      // Bare 'Support' stays: the Stitch Quick Action opens Help & Feedback.
      'Support Center',
    ];
    for (final String t in hidden) {
      expect(find.text(t), findsNothing, reason: 'Home: $t');
    }
    expect(find.text('Attendance'), findsWidgets);
    await tester.tap(find.text('Me').last);
    await tester.pumpAndSettle();
    for (final String t in hidden) {
      expect(find.text(t), findsNothing, reason: 'Me: $t');
    }
  });
}
