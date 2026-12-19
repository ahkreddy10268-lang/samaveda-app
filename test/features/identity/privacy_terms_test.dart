import 'package:flutter_test/flutter_test.dart';
import 'package:hemanthreddy/design_system/design_system.dart' show SvPill;
import 'package:hemanthreddy/features/identity/presentation/privacy_terms_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';
import 'identity_admin_test.dart' show app;

void main() {
  testWidgets('GU01: policy pending, boundaries listed, consent disabled', (
    tester,
  ) async {
    setViewport(tester, logical: const Size(412, 3000));
    await tester.pumpWidget(app(const PrivacyTermsScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Policy Notice'), findsOneWidget);
    expect(
      find.textContaining('only children linked to their authorised'),
      findsOneWidget,
    );
    final Finder consent = find.ancestor(
      of: find.text('Record Consent (Awaiting Policy Approval)'),
      matching: find.byType(SvPill),
    );
    expect(tester.widget<SvPill>(consent).onPressed, isNull);
  });

  testWidgets('GU01 fits 2x text at 320dp', (tester) async {
    setViewport(tester, logical: const Size(320, 5000));
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: app(const PrivacyTermsScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
