import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/features/identity/domain/session.dart';
import 'package:hemanthreddy/features/student/blueprint/bp_kit.dart';
import 'package:hemanthreddy/features/student/blueprint/bp_modules.dart';
import 'package:hemanthreddy/features/student/blueprint/student_data.dart';
import 'package:hemanthreddy/features/student/presentation/student_home.dart';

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
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    FlutterError.onError = old;
    final Object? e = tester.takeException();
    expect(e, isNull, reason: '$name: control #$i "$label" threw $e at $where');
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
  for (final (String tab, int index) in const <(String, int)>[
    ('Home', 0),
    ('Progress', 1),
    ('Schedule', 2),
    ('Messages', 3),
    ('Profile', 4),
  ]) {
    total += await auditPage(tester, 'tab $tab', () async {
      await reset(tester);
      await tester.tap(find.text(BpNavBar.items[index].$2).last);
    });
  }
  for (final BpModule m in BpModule.values) {
    total += await auditPage(tester, 'module ${m.name}', () async {
      await reset(tester);
      await tester.tap(find.text('Home').last);
      await tester.pumpAndSettle();
      openModule(tester.element(find.text('Quick Services')), m);
    });
  }
  // ignore: avoid_print
  print('Clickable audit (${data.experience.name}): $total controls tapped');
  expect(total, greaterThan(100));
}

void main() {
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
    for (final String t in <String>[
      'Fresh Student',
      'NEW STUDENT',
      'Current Enrollment',
      'Quick Services',
      'Awaiting assignment',
    ]) {
      expect(find.text(t), findsOneWidget, reason: t);
    }
    expect(find.textContaining('Welcome to SaMaVeDa!'), findsOneWidget);
    expect(find.textContaining('Ananya'), findsNothing);
    expect(find.text('92%'), findsNothing);
    await tester.tap(find.text('Progress').last);
    await tester.pumpAndSettle();
    expect(find.text('No Attendance Records Yet'), findsOneWidget);
    await tester.tap(find.text('Messages').last);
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
        openModule(tester.element(find.text('Quick Services')), m);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '${m.name} at $where');
        await reset(tester);
      }
    });
  }
}
