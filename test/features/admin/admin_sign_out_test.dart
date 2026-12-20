import 'package:flutter_test/flutter_test.dart';
import 'package:hemanthreddy/design_system/design_system.dart' show SvPill;
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/features/admin/presentation/admin_shell.dart';
import 'package:hemanthreddy/features/identity/domain/session.dart';

import '../../helpers/test_app.dart';
import '../identity/identity_admin_test.dart'
    show FakeIdentity, FakeRepo, admin, app;

void main() {
  testWidgets('admin sign-out asks for confirmation (D8)', (tester) async {
    setViewport(tester, logical: const Size(412, 1400));
    final FakeIdentity identity = FakeIdentity();
    await tester.pumpWidget(
      app(
        AdminShell(session: admin, repository: FakeRepo(), service: identity),
      ),
    );
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.widgetWithText(SvPill, 'Sign out'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(SvPill, 'Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Sign Out of SaMaVeDa?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(identity.calls, isNot(contains('signOut')));

    await tester.tap(find.widgetWithText(SvPill, 'Sign out'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
    await tester.pumpAndSettle();
    expect(identity.calls, contains('signOut'));
  });

  test('admin session fixture is an admin', () {
    expect(admin.role, AppRole.admin);
  });
}
