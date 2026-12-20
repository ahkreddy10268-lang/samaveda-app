import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/preview/preview_mode.dart';
import '../../../core/widgets/brand_lockup.dart';
import '../../booking/presentation/open_demo_booking.dart';
import '../../discover/discover_routes.dart';
import '../../entry/app_auth_port.dart';
import '../../entry/entry.dart';
import '../../guest_home/data/guest_home_content_source.dart';
import '../../onboarding/presentation/onboarding_screen.dart';

/// Entry & sign-in (Figma section 01), shown by the session gate while
/// signed out. The screens run on their own navigator under [EntryScope],
/// so when the backend session becomes active (code entered, or Android
/// auto-verify) the gate replaces this whole stack with the role home.
class EntryNavigator extends StatefulWidget {
  const EntryNavigator({
    super.key,
    required this.service,
    required this.onGuest,
    this.onboarding = false,
  });

  /// Starts on Onboarding (Stitch G02–G04), which then opens Welcome.
  final bool onboarding;

  final SharedSessionService service;

  /// Leaves the entry flow for Guest Home.
  final VoidCallback onGuest;

  @override
  State<EntryNavigator> createState() => _EntryNavigatorState();
}

class _EntryNavigatorState extends State<EntryNavigator> {
  final GlobalKey<NavigatorState> _nav = GlobalKey<NavigatorState>();
  late final AppAuthPort _auth = AppAuthPort(widget.service);

  late final EntryActions _actions = EntryActions(
    // Nothing to do: the gate replaces this whole stack with the role home
    // as soon as the backend session is active (often before this runs).
    onSignedIn: (_, _) {},
    onExploreGuest: (_) => widget.onGuest(),
    onBookDemo: (_) {
      final NavigatorState root = Navigator.of(context);
      widget.onGuest();
      openDemoBooking(root);
    },
    onFindBranch: DiscoverRoutes.branches,
    // Debug preview builds only: the established preview student (D71).
    onStudentPreview: kDebugMode && PreviewMode.enabled
        ? (_) => widget.service.signInStaff(
            'existing.student@samaveda.test',
            'Existing@123',
          )
        : null,
  );

  @override
  Widget build(BuildContext context) => EntryScope(
    auth: _auth,
    actions: _actions,
    logo: BrandLockup(
      name: GuestHomeContentSource.approved.brandName,
      logo: GuestHomeContentSource.approved.logo,
      color: Theme.of(context).colorScheme.primary,
    ),
    child: NavigatorPopHandler<Object?>(
      onPopWithResult: (_) => _nav.currentState?.maybePop(),
      child: Navigator(
        key: _nav,
        onGenerateRoute: (_) => MaterialPageRoute<void>(
          builder: (_) => widget.onboarding
              ? OnboardingScreen(
                  onFinished: (BuildContext context, OnboardingExit exit) {
                    if (exit == OnboardingExit.bookDemo) {
                      return _actions.onBookDemo(context);
                    }
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute<void>(
                        builder: (_) => const WelcomeScreen(),
                      ),
                    );
                  },
                )
              : const WelcomeScreen(),
        ),
      ),
    ),
  );
}
