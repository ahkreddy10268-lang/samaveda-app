import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/features/admin/data/preview_academy_repository.dart';
import 'package:hemanthreddy/features/admin/presentation/admin_shell.dart';
import 'package:hemanthreddy/features/guardian/presentation/guardian_home.dart';
import 'package:hemanthreddy/features/identity/data/identity_service.dart';
import 'package:hemanthreddy/features/identity/data/preview_identity_service.dart';
import 'package:hemanthreddy/features/identity/domain/session.dart';
import 'package:hemanthreddy/features/identity/presentation/session_gate.dart';
import 'package:hemanthreddy/features/identity/presentation/sign_in_screens.dart';
import 'package:hemanthreddy/features/identity/presentation/entry_flow.dart';
import 'package:hemanthreddy/features/booking/presentation/book_demo_screen.dart';
import 'package:hemanthreddy/features/onboarding/presentation/onboarding_screen.dart';
import 'package:hemanthreddy/features/student/presentation/student_home.dart';
import 'package:hemanthreddy/features/teacher/presentation/teacher_home.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/test_app.dart';
import 'identity_admin_test.dart' show FakeIdentity, app;

Widget gate(IdentityService service) => SessionGate(
  service: service,
  repository: const PreviewAcademyRepository(),
  guest: const Text('GUEST APP'),
  welcome: (VoidCallback onGuest) =>
      EntryFlow(service: service, onGuest: onGuest),
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  group('Entry: Onboarding → Login (D77)', () {
    Future<FakeIdentity> signedOut(WidgetTester tester) async {
      setViewport(tester, logical: const Size(412, 915));
      final FakeIdentity identity = FakeIdentity();
      await tester.pumpWidget(app(gate(identity)));
      identity.controller.add(const SignedOut());
      await tester.pumpAndSettle();
      return identity;
    }

    testWidgets('signed out: onboarding, Skip → Login lists every role, '
        'Guest opens the guest app', (tester) async {
      await signedOut(tester);
      expect(find.byType(OnboardingScreen), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Skip introduction'));
      await tester.pumpAndSettle();
      expect(find.text(SignInScreen.title), findsWidgets);
      for (final EntryRole r in EntryRole.values) {
        expect(find.text(r.title), findsOneWidget);
      }
      await tester.tap(find.text('Guest'));
      await tester.pumpAndSettle();
      expect(find.text('GUEST APP'), findsOneWidget);
    });

    testWidgets('Login → Activate your account → back; Guest still works '
        'from Activate', (tester) async {
      await signedOut(tester);
      await tester.tap(find.bySemanticsLabel('Skip introduction'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text(SignInScreen.activateTitle),
        200,
      );
      await tester.tap(find.text(SignInScreen.activateTitle));
      await tester.pumpAndSettle();
      expect(find.text('Accept your email invitation'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Guest'), 200);
      await tester.tap(find.text('Guest'));
      await tester.pumpAndSettle();
      expect(find.text('GUEST APP'), findsOneWidget);
    });

    testWidgets('Back on Login returns to onboarding', (tester) async {
      await signedOut(tester);
      await tester.tap(find.bySemanticsLabel('Skip introduction'));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(OnboardingScreen), findsOneWidget);
    });

    testWidgets('Book a Free Demo Class on the last page opens booking over '
        'the guest app', (tester) async {
      await signedOut(tester);
      for (int i = 0; i < 2; i++) {
        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('Book a Free Demo Class'));
      await tester.pumpAndSettle();
      expect(find.byType(DemoRequestScreen), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('GUEST APP'), findsOneWidget);
    });

    testWidgets('Activate explains each role; no public sign-up form', (
      tester,
    ) async {
      setViewport(tester, logical: const Size(412, 915));
      await tester.pumpWidget(
        app(SignInScreen(service: FakeIdentity(), mode: EntryMode.activate)),
      );
      for (final (String role, String title) in <(String, String)>[
        ('Parent or guardian', 'Activate a parent account'),
        ('Teacher or guru', 'Accept your invitation'),
        ('Admin or owner', 'Admin access'),
      ]) {
        await tester.tap(find.text(role));
        await tester.pumpAndSettle();
        expect(find.text(title), findsOneWidget);
        expect(find.byType(TextFormField), findsNothing);
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('Parent or guardian'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue with mobile number'));
      await tester.pumpAndSettle();
      expect(find.text('Parent sign-in'), findsOneWidget);
    });

    testWidgets('no backend: member roles explain sign-in is not open', (
      tester,
    ) async {
      setViewport(tester, logical: const Size(412, 915));
      await tester.pumpWidget(app(const SignInScreen(service: null)));
      await tester.tap(find.text('Teacher or guru'));
      await tester.pumpAndSettle();
      expect(find.text(ActivationGuideScreen.notOpen), findsOneWidget);
      expect(find.text('Go to teacher sign-in'), findsNothing);
    });
  });

  group('Role routing', () {
    for (final (AppRole role, Type home) in <(AppRole, Type)>[
      (AppRole.guardian, GuardianHome),
      (AppRole.student, StudentHome),
      (AppRole.teacher, TeacherHome),
      (AppRole.admin, AdminShell),
    ]) {
      testWidgets('${role.name} signs in from the entry flow and reaches '
          '$home', (tester) async {
        setViewport(tester, logical: const Size(412, 915));
        final PreviewIdentityService s = PreviewIdentityService(
          initialRole: role,
        );
        await tester.pumpWidget(app(gate(s)));
        await tester.pumpAndSettle();
        expect(find.byType(EntryFlow), findsOneWidget);
        s.signInAs('Preview');
        await tester.pumpAndSettle();
        expect(find.byType(home), findsOneWidget);
        expect(find.byType(EntryFlow), findsNothing);

        // Signing out after a session lands on Guest Home.
        await s.signOut();
        await tester.pumpAndSettle();
        expect(find.text('GUEST APP'), findsOneWidget);
      });
    }

    testWidgets('signed-in user skips onboarding and Login', (tester) async {
      setViewport(tester, logical: const Size(412, 915));
      final PreviewIdentityService s = PreviewIdentityService(
        initialRole: AppRole.student,
        startSignedIn: true,
      );
      await tester.pumpWidget(app(gate(s)));
      await tester.pumpAndSettle();
      expect(find.byType(StudentHome), findsOneWidget);
      expect(find.byType(EntryFlow), findsNothing);
    });
  });
}
