import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../core/theme/app_tokens.dart';
import '../features/guest/guest_shell.dart';
import '../features/booking/presentation/book_demo_screen.dart';
import '../features/guest_home/data/guest_home_content_source.dart';
import '../features/onboarding/data/onboarding_store.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/onboarding/presentation/splash_screen.dart';

/// First launch: Splash → Onboarding 1–3 → Guest Home.
/// Returning users: Splash → Guest Home.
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
    theme: AppTheme.light(),
    home: SplashScreen(
      brandName: GuestHomeContentSource.approved.brandName,
      minDuration: splashDuration,
      load: store.isCompleted,
      onReady: (BuildContext context, bool completed) =>
          Navigator.of(context).pushReplacement(
            fadeRoute(
              completed
                  ? const GuestTabs()
                  : OnboardingScreen(onFinished: _finishFirstRun),
            ),
          ),
    ),
  );

  Future<void> _finishFirstRun(
    BuildContext context,
    OnboardingExit exit,
  ) async {
    final NavigatorState nav = Navigator.of(context);
    await store.markCompleted();
    nav.pushReplacement(fadeRoute(const GuestTabs()));
    if (exit == OnboardingExit.bookDemo) openDemoBooking(nav);
  }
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

/// Opens Book Your Demo, pre-selecting a course or branch when known.
void openDemoBooking(
  NavigatorState nav, {
  String? courseId,
  String? branchId,
}) => nav.push(
  MaterialPageRoute<void>(
    builder: (_) => DemoRequestScreen(courseId: courseId, branchId: branchId),
  ),
);

/// Cross-fade between top-level stages; instant under reduced motion.
Route<void> fadeRoute(Widget page) => PageRouteBuilder<void>(
  transitionDuration: AppMotion.slow,
  pageBuilder: (BuildContext context, _, _) => page,
  transitionsBuilder:
      (BuildContext context, Animation<double> a, _, Widget child) =>
          MediaQuery.disableAnimationsOf(context)
          ? child
          : FadeTransition(
              opacity: CurvedAnimation(parent: a, curve: AppMotion.standard),
              child: child,
            ),
);
