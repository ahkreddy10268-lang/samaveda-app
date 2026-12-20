import 'package:material_ui/material_ui.dart';

import '../core/theme/guest_theme.dart';
import '../features/events/events_data.dart';
import '../features/guest/screens/guest_info_screens.dart';

import '../core/preview/preview_mode.dart';
import '../design_system/design_system.dart';
import '../core/backend/backend.dart';
import '../features/booking/presentation/open_demo_booking.dart';
import '../features/admin/data/preview_academy_repository.dart';
import '../features/identity/data/identity_service.dart';
import '../features/identity/data/preview_identity_service.dart';
import '../features/identity/domain/session.dart';
import '../features/identity/presentation/session_gate.dart';
import '../features/entry/app_auth_port.dart';
import '../features/identity/presentation/entry_flow.dart';
import '../features/identity/presentation/entry_navigator.dart';
import '../features/admin/data/academy_repository.dart';
import '../features/guest/guest_shell.dart';
import '../features/guest_home/data/guest_home_content_source.dart';
import '../features/onboarding/data/onboarding_store.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/onboarding/presentation/splash_screen.dart';

/// Every app open (D99, replaces D77): Splash → Onboarding 1–3 → Login (role
/// chooser with Guest) → the role's Home, even if signed in last time.
class SaMaVeDaApp extends StatelessWidget {
  const SaMaVeDaApp({
    super.key,
    this.store = const OnboardingStore(),
    this.splashDuration = SplashScreen.defaultDuration,
  });

  final OnboardingStore store;
  final Duration splashDuration;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'SaMaVeDa Music Academy',
    debugShowCheckedModeBanner: false,
    // Light only (owner decision 2026-12-07): role screens are not dark-ready.
    theme: SvTheme.light(),
    builder: PreviewMode.enabled
        ? (BuildContext context, Widget? child) =>
              PreviewFrame(child: child ?? const SizedBox.shrink())
        : null,
    // Figma `screen-404`: any unknown route; Go to Home closes it.
    onUnknownRoute: (_) => guestRoute<void>(
      builder: (BuildContext context) =>
          NotFoundScreen(onHome: () => Navigator.of(context).maybePop()),
    ),
    home: SplashScreen(
      brandName: GuestHomeContentSource.approved.brandName,
      logo: GuestHomeContentSource.approved.logo,
      minDuration: splashDuration,
      // Stitch user flow: Splash → Onboarding → Welcome on every
      // signed-out open; only "Returning Visitor" skips onboarding. The
      // stored first-run flag is recorded, never used to skip it.
      load: () async {
        await store.markCompleted();
        return false;
      },
      onReady: (BuildContext context, bool returning) => Navigator.of(context)
          .pushReplacement(
            fadeRoute(appRoot(entry: true, onboarding: !returning)),
          ),
    ),
  );
}

/// After Splash/onboarding: the Guest app, or — when a backend is
/// configured — the session gate (Guest when signed out, role home when
/// signed in).
///
/// Local preview mode (debug builds with PREVIEW_AUTH=true only) uses the
/// preview identity and read-only synthetic records instead, with no
/// Firebase calls; real authentication is untouched.
///
/// [entry]: signed-out people go through Onboarding and Login first.
Widget appRoot({bool entry = false, bool onboarding = false}) {
  Widget gate(IdentityService service, {AcademyRepository? repository}) {
    // One session subscription for the gate and the sign-in adapter.
    final SharedSessionService shared = SharedSessionService(service);
    return SessionGate(
      service: shared,
      repository: repository,
      guest: const GuestTabs(),
      // D99: Login on every open. PREVIEW_ROLE (debug preview only) keeps
      // its signed-in start as a developer shortcut.
      signOutOnOpen:
          entry && const String.fromEnvironment('PREVIEW_ROLE').isEmpty,
      // Signed out: Figma section 01 Welcome (D83).
      welcome: entry
          ? (VoidCallback onGuest) => EntryNavigator(
              service: shared,
              onGuest: onGuest,
              onboarding: onboarding,
            )
          : null,
    );
  }

  if (PreviewMode.enabled) {
    // Open login keeps guest features on the backend (events here; booking
    // and request lookup pick it up themselves).
    if (PreviewMode.openLogin && Backend.enabled) {
      EventsScope.active ??= FirestoreEventsRepository();
    }
    return gate(
      _previewIdentity(),
      repository: const PreviewAcademyRepository(),
    );
  }
  if (Backend.enabled) return gate(FirebaseIdentityService());
  return entry ? const EntryGate() : const GuestTabs();
}

/// Preview identity; signed in as `PREVIEW_ROLE` when that is given.
PreviewIdentityService _previewIdentity() {
  final AppRole? start = PreviewIdentityService.startRole(
    const String.fromEnvironment('PREVIEW_ROLE'),
  );
  return start == null
      ? PreviewIdentityService()
      : PreviewIdentityService(
          initialRole: start,
          startSignedIn: true,
          startStudentId: switch (const String.fromEnvironment(
            'PREVIEW_ROLE',
          )) {
            'student-fresh' => PreviewIdentityService.freshStudentId,
            _ => null,
          },
        );
}

/// Replays onboarding over Guest Home (My Journey › View introduction).
void replayOnboarding(BuildContext context) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => OnboardingScreen(
        onFinished: (BuildContext context, OnboardingExit exit) {
          final NavigatorState nav = Navigator.of(context)..pop();
          if (exit == OnboardingExit.bookDemo) openDemoBooking(nav);
        },
      ),
    ),
  );
}

/// Cross-fade between top-level stages; instant under reduced motion.
Route<void> fadeRoute(Widget page) => PageRouteBuilder<void>(
  transitionDuration: SvMotion.standard.slow,
  pageBuilder: (BuildContext context, _, _) => page,
  transitionsBuilder:
      (BuildContext context, Animation<double> a, _, Widget child) =>
          MediaQuery.disableAnimationsOf(context)
          ? child
          : FadeTransition(
              opacity: CurvedAnimation(parent: a, curve: SvMotion.emphasized),
              child: child,
            ),
);
