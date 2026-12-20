import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/features/admin/data/preview_academy_repository.dart';
import 'package:hemanthreddy/features/booking/presentation/book_demo_screen.dart';
import 'package:hemanthreddy/features/branches/presentation/branches_screen.dart';
import 'package:hemanthreddy/features/entry/app_auth_port.dart';
import 'package:hemanthreddy/features/entry/entry.dart';
import 'package:hemanthreddy/features/guardian/presentation/guardian_home.dart';
import 'package:hemanthreddy/features/identity/data/preview_identity_service.dart';
import 'package:hemanthreddy/features/identity/domain/session.dart';
import 'package:hemanthreddy/features/identity/presentation/entry_navigator.dart';
import 'package:hemanthreddy/features/identity/presentation/session_gate.dart';
import 'package:hemanthreddy/features/onboarding/presentation/onboarding_screen.dart';
import 'package:hemanthreddy/features/teacher/presentation/teacher_home.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/test_app.dart';
import 'identity_admin_test.dart' show app;

/// The real gate and adapter over the preview backend: the role always
/// comes from the backend session.
Future<PreviewIdentityService> open(WidgetTester t, AppRole backendRole) async {
  setViewport(t, logical: const Size(412, 915));
  final PreviewIdentityService backend = PreviewIdentityService(
    initialRole: backendRole,
  );
  final SharedSessionService shared = SharedSessionService(backend);
  await t.pumpWidget(
    app(
      SessionGate(
        service: shared,
        repository: const PreviewAcademyRepository(),
        guest: const Text('GUEST APP'),
        welcome: (VoidCallback onGuest) =>
            EntryNavigator(service: shared, onGuest: onGuest),
      ),
    ),
  );
  await t.pumpAndSettle();
  return backend;
}

Future<void> tapText(WidgetTester t, String text) async {
  await t.ensureVisible(find.text(text).last);
  await t.pumpAndSettle();
  await t.tap(find.text(text).last);
  await t.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  testWidgets('Stitch flow: signed-out open shows Onboarding, then Welcome', (
    t,
  ) async {
    setViewport(t, logical: const Size(412, 915));
    final SharedSessionService shared = SharedSessionService(
      PreviewIdentityService(),
    );
    await t.pumpWidget(
      app(
        SessionGate(
          service: shared,
          repository: const PreviewAcademyRepository(),
          guest: const Text('GUEST APP'),
          welcome: (VoidCallback onGuest) => EntryNavigator(
            service: shared,
            onGuest: onGuest,
            onboarding: true,
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.byType(WelcomeScreen), findsNothing);
    await tapText(t, 'Skip');
    expect(find.byType(OnboardingScreen), findsNothing);
    expect(find.byType(WelcomeScreen), findsOneWidget);
  });

  testWidgets('D99: a signed-in account still lands on Login when the app '
      'opens', (t) async {
    setViewport(t, logical: const Size(412, 915));
    final PreviewIdentityService backend = PreviewIdentityService(
      initialRole: AppRole.teacher,
      startSignedIn: true,
    );
    final SharedSessionService shared = SharedSessionService(backend);
    await t.pumpWidget(
      app(
        SessionGate(
          service: shared,
          repository: const PreviewAcademyRepository(),
          guest: const Text('GUEST APP'),
          signOutOnOpen: true,
          welcome: (VoidCallback onGuest) =>
              EntryNavigator(service: shared, onGuest: onGuest),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(find.byType(TeacherHome), findsNothing);
  });

  testWidgets('phone sign-in reaches the backend role home', (t) async {
    await open(t, AppRole.guardian);
    expect(find.byType(WelcomeScreen), findsOneWidget);
    await tapText(t, "I'm Already a Member");
    await tapText(t, 'Parent / Guardian');
    await t.enterText(find.byType(TextField), '9800000101');
    await tapText(t, 'Continue');
    await t.enterText(find.byType(TextField), '123456');
    await tapText(t, 'Verify & Continue');
    expect(find.byType(GuardianHome), findsOneWidget);
    expect(find.byType(EntryNavigator), findsNothing);
  });

  testWidgets('tapped row does not decide the role', (t) async {
    await open(t, AppRole.teacher);
    await tapText(t, "I'm Already a Member");
    await tapText(t, 'Academy Admin');
    await t.enterText(find.byType(TextField).at(0), 'name@academy.example');
    await t.enterText(find.byType(TextField).at(1), 'secret');
    await tapText(t, 'Sign In');
    expect(find.byType(TeacherHome), findsOneWidget);
  });

  testWidgets('explore as a guest opens Guest Home', (t) async {
    await open(t, AppRole.guardian);
    await tapText(t, 'Explore as Guest');
    expect(find.text('GUEST APP'), findsOneWidget);
  });

  testWidgets('system back walks the entry stack', (t) async {
    await open(t, AppRole.guardian);
    await tapText(t, "I'm Already a Member");
    expect(find.byType(WelcomeScreen), findsNothing);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.byType(WelcomeScreen), findsOneWidget);
  });

  testWidgets('sign-out after a session lands on Guest Home', (t) async {
    final PreviewIdentityService backend = await open(t, AppRole.guardian);
    backend.signInAs('Preview');
    await t.pumpAndSettle();
    await backend.signOut();
    await t.pumpAndSettle();
    expect(find.text('GUEST APP'), findsOneWidget);
  });

  testWidgets('Book a Free Demo Class opens booking over Guest Home', (
    t,
  ) async {
    await open(t, AppRole.guardian);
    await tapText(t, 'Book a Free Demo');
    expect(find.byType(DemoRequestScreen), findsOneWidget);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.text('GUEST APP'), findsOneWidget);
  });

  testWidgets('student access → ask at your branch opens the branch list', (
    t,
  ) async {
    await open(t, AppRole.guardian);
    await tapText(t, "I'm Already a Member");
    await tapText(t, 'Student');
    await tapText(t, 'Ask at your branch');
    expect(find.byType(BranchesScreen), findsOneWidget);
  });

  testWidgets('expired session: Sign in again returns to Welcome', (t) async {
    setViewport(t, logical: const Size(412, 915));
    final SharedSessionService shared = SharedSessionService(_Expiring());
    await t.pumpWidget(
      app(
        SessionGate(
          service: shared,
          repository: const PreviewAcademyRepository(),
          guest: const Text('GUEST APP'),
          welcome: (VoidCallback onGuest) =>
              EntryNavigator(service: shared, onGuest: onGuest),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('Please Sign In Again'), findsOneWidget);
    await tapText(t, 'Sign In Again');
    expect(find.byType(WelcomeScreen), findsOneWidget);
  });
}

/// Starts with an expired session.
class _Expiring extends PreviewIdentityService {
  @override
  Stream<Session> sessions() async* {
    yield const ExpiredSession();
    yield* super.sessions().skip(1);
  }
}
