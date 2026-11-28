import 'package:material_ui/material_ui.dart';

import '../../booking/presentation/open_demo_booking.dart';
import '../../guest/guest_shell.dart';
import '../../onboarding/presentation/onboarding_screen.dart';
import '../data/identity_service.dart';
import 'sign_in_screens.dart';

/// Signed-out entry on every app open (owner decision 2026-11-28, D77):
/// Onboarding → Login (role chooser with Guest) → the chosen home.
///
/// Signed-in people never see this: the session gate opens their role home
/// straight from Splash. "Book a Free Demo Class" on the last onboarding
/// page opens booking over Guest Home. Back on Login returns to onboarding.
class EntryFlow extends StatefulWidget {
  const EntryFlow({super.key, required this.service, required this.onGuest});

  /// Null in builds without sign-in; the Login roles then explain how
  /// accounts are set up.
  final IdentityService? service;

  /// Leaves the entry flow for Guest Home.
  final VoidCallback onGuest;

  @override
  State<EntryFlow> createState() => _EntryFlowState();
}

class _EntryFlowState extends State<EntryFlow> {
  bool _login = false;

  void _finished(BuildContext context, OnboardingExit exit) {
    if (exit == OnboardingExit.bookDemo) {
      final NavigatorState nav = Navigator.of(context);
      widget.onGuest();
      openDemoBooking(nav);
      return;
    }
    setState(() => _login = true);
  }

  void _guest() {
    // Close any role page opened from Login (e.g. Student access).
    Navigator.of(context).popUntil((Route<dynamic> r) => r.isFirst);
    widget.onGuest();
  }

  @override
  Widget build(BuildContext context) {
    if (!_login) return OnboardingScreen(onFinished: _finished);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, _) {
        if (!didPop) setState(() => _login = false);
      },
      child: SignInScreen(service: widget.service, onGuest: _guest),
    );
  }
}

/// Builds without sign-in: the entry flow, then the Guest app.
class EntryGate extends StatefulWidget {
  const EntryGate({super.key});

  @override
  State<EntryGate> createState() => _EntryGateState();
}

class _EntryGateState extends State<EntryGate> {
  bool _entry = true;

  @override
  Widget build(BuildContext context) => _entry
      ? EntryFlow(service: null, onGuest: () => setState(() => _entry = false))
      : const GuestTabs();
}
