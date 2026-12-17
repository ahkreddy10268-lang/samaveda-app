import 'package:flutter_test/flutter_test.dart';
import 'package:hemanthreddy/core/sound/sound_port.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/features/identity/domain/session.dart';
import 'package:hemanthreddy/features/student/blueprint/bp_fees.dart';
import 'package:hemanthreddy/features/student/blueprint/bp_kit.dart';
import 'package:hemanthreddy/features/student/blueprint/bp_membership.dart';
import 'package:hemanthreddy/features/student/blueprint/bp_modules.dart';
import 'package:hemanthreddy/features/student/blueprint/bp_payment.dart';
import 'package:hemanthreddy/features/student/blueprint/student_data.dart';
import 'package:hemanthreddy/features/student/presentation/student_home.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/test_app.dart';
import '../identity/identity_admin_test.dart' show app;

/// Clickable audit (docs/qa/student-functionality-audit.md): on every tab
/// root and every module root, tap each enabled control once, from a fresh
/// page, and require no exception. Run for the Fresh, Established and real
/// Student experiences.

const ActiveSession student = ActiveSession(uid: 's', role: AppRole.student);

/// Every enabled tappable control currently on screen.
final Finder tappables = find.byWidgetPredicate(
  (Widget w) =>
      (w is InkWell && w.onTap != null) ||
      (w is ButtonStyleButton && w.onPressed != null) ||
      (w is IconButton && w.onPressed != null) ||
      (w is Switch && w.onChanged != null) ||
      w is PopupMenuButton,
);

/// Archived fee, membership and payment screens no student route may reach.
final Finder paymentScreens = find.byWidgetPredicate(
  (Widget w) =>
      w is FeeStatus ||
      w is PaymentHistory ||
      w is PaymentDetail ||
      w is PaymentReview ||
      w is FeePaymentResult ||
      w is PaymentProcessing ||
      w is MembershipOverview ||
      w is MembershipRenewal ||
      w is MembershipPayment ||
      w is MembershipPaymentResult,
);

Future<void> pumpShell(WidgetTester tester, StudentData data) async {
  // Very tall so every list child is built and tappable.
  setViewport(tester, logical: const Size(412, 4000));
  await tester.pumpWidget(
    app(StudentHome(session: student, data: data, onSignOut: () {})),
  );
  await tester.pumpAndSettle();
}

Future<int> auditPage(
  WidgetTester tester,
  String name,
  Future<void> Function() open,
) async {
  await open();
  await tester.pumpAndSettle();
  final int count = tappables.evaluate().length;
  for (int i = 0; i < count; i++) {
    await open();
    await tester.pumpAndSettle();
    final Finder f = tappables;
    if (i >= f.evaluate().length) break;
    final String label = find
        .descendant(of: f.at(i), matching: find.byType(Text))
        .evaluate()
        .map((Element e) => (e.widget as Text).data)
        .whereType<String>()
        .join(' / ');
    String where = '';
    final void Function(FlutterErrorDetails)? old = FlutterError.onError;
    FlutterError.onError = (FlutterErrorDetails d) {
      where =
          d.informationCollector
              ?.call()
              .map((Object x) => '$x')
              .firstWhere((String s) => s.contains('←'), orElse: () => '') ??
          '';
      old?.call(d);
    };
    await tester.tap(f.at(i), warnIfMissed: false);
    // A playing drone animates its bars until stopped; stop it so the page
    // can settle (the tap itself is what the audit checks).
    await tester.pump();
    await Sound.stopDrone();
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    FlutterError.onError = old;
    final Object? e = tester.takeException();
    expect(e, isNull, reason: '$name: control #$i "$label" threw $e at $where');
    expect(
      paymentScreens,
      findsNothing,
      reason: '$name: control #$i "$label" reached a payment screen (D87)',
    );
  }
  return count;
}

Future<void> reset(WidgetTester tester) async {
  final NavigatorState nav = tester.state<NavigatorState>(
    find.byType(Navigator).first,
  );
  nav.popUntil((Route<dynamic> r) => r.isFirst);
  await tester.pumpAndSettle();
}

Future<void> runAudit(WidgetTester tester, StudentData data) async {
  await pumpShell(tester, data);
  int total = 0;
  for (int index = 0; index < BpNavBar.items.length; index++) {
    final String tab = BpNavBar.items[index].$2;
    total += await auditPage(tester, 'tab $tab', () async {
      await reset(tester);
      await tester.tap(find.text(tab).last);
    });
  }
  for (final BpModule m in BpModule.values) {
    total += await auditPage(tester, 'module ${m.name}', () async {
      await reset(tester);
      await tester.tap(find.text('Home').last);
      await tester.pumpAndSettle();
      openModule(tester.element(find.text('Quick Actions')), m);
    });
  }
  // ignore: avoid_print
  print('Clickable audit (${data.experience.name}): $total controls tapped');
  expect(total, greaterThan(100));
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  testWidgets('Fresh Student: every control on every root works', (
    tester,
  ) async {
    await runAudit(tester, StudentData.fresh);
  });

  testWidgets('Established Student: every control on every root works', (
    tester,
  ) async {
    await runAudit(tester, StudentData.established);
  });

  testWidgets('Real account: every control on every root works', (
    tester,
  ) async {
    await runAudit(tester, StudentData.forAccount('Student'));
  });

  testWidgets('Fresh Home: welcome, no history, same Figma structure', (
    tester,
  ) async {
    setViewport(tester, logical: const Size(412, 2400));
    await tester.pumpWidget(
      app(
        StudentHome(
          session: student,
          data: StudentData.fresh,
          onSignOut: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    // Stitch student-home structure.
    for (final String t in <String>[
      'Namaste, Fresh',
      "Today's Class",
      'Quick Actions',
      'My Learning',
      'Musical Growth',
    ]) {
      expect(find.text(t), findsOneWidget, reason: t);
    }
    expect(find.textContaining('Welcome to SaMaVeDa!'), findsOneWidget);
    expect(find.textContaining('Testchild Five'), findsNothing);
    expect(find.text('92%'), findsNothing);
    await tester.tap(find.text('Attendance'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Month'));
    await tester.pumpAndSettle();
    expect(find.text('No Attendance Records Yet'), findsOneWidget);
    await reset(tester);
    // The old Messages tab: read-only, under Me › Settings › Notifications.
    await tester.tap(find.text('Me').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Notifications'));
    await tester.pumpAndSettle();
    expect(find.text('No Notifications Yet'), findsOneWidget);
  });

  for (final StudentData data in <StudentData>[
    StudentData.fresh,
    StudentData.established,
  ]) {
    testWidgets('${data.experience.name}: every root fits at 2x text, 360 dp', (
      tester,
    ) async {
      setViewport(tester, logical: const Size(360, 4000));
      String where = '';
      final void Function(FlutterErrorDetails)? old = FlutterError.onError;
      FlutterError.onError = (FlutterErrorDetails d) {
        where =
            d.informationCollector
                ?.call()
                .map((Object x) => '$x')
                .firstWhere((String s) => s.contains('←'), orElse: () => '') ??
            '';
        old?.call(d);
      };
      addTearDown(() => FlutterError.onError = old);
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 4000),
            textScaler: TextScaler.linear(2),
          ),
          child: app(
            StudentHome(session: student, data: data, onSignOut: () {}),
          ),
        ),
      );
      await tester.pumpAndSettle();
      for (int t = 0; t < 5; t++) {
        await tester.tap(find.text(BpNavBar.items[t].$2).last);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'tab $t at $where');
      }
      await tester.tap(find.text('Home').last);
      await tester.pumpAndSettle();
      for (final BpModule m in BpModule.values) {
        openModule(tester.element(find.text('Quick Actions')), m);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '${m.name} at $where');
        await reset(tester);
      }
    });
  }
}
