import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/brand_page.dart';
import '../../../core/widgets/pill_button.dart';
import '../../admin/data/academy_repository.dart';
import '../../admin/presentation/admin_shell.dart';
import '../../guardian/presentation/guardian_home.dart';
import '../data/identity_service.dart';
import '../domain/session.dart';

/// Gives guest screens access to sign-in when a backend is configured.
class IdentityScope extends InheritedWidget {
  const IdentityScope({super.key, required this.service, required super.child});

  final IdentityService service;

  static IdentityService? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<IdentityScope>()?.service;

  @override
  bool updateShouldNotify(IdentityScope oldWidget) =>
      service != oldWidget.service;
}

/// App root once a backend exists: signed out → the Guest app; signed in →
/// the home for the account's role; problem states → explained clearly.
class SessionGate extends StatefulWidget {
  const SessionGate({
    super.key,
    required this.service,
    required this.guest,
    this.repository,
  });

  final IdentityService service;
  final Widget guest;

  /// Defaults to the Firestore repository.
  final AcademyRepository? repository;

  @override
  State<SessionGate> createState() => _SessionGateState();
}

class _SessionGateState extends State<SessionGate> {
  late final Stream<Session> _sessions = widget.service.sessions();
  late final AcademyRepository _repo = widget.repository ?? AcademyRepository();

  @override
  Widget build(BuildContext context) => IdentityScope(
    service: widget.service,
    child: StreamBuilder<Session>(
      stream: _sessions,
      builder: (BuildContext context, AsyncSnapshot<Session> snap) {
        final Session session = snap.data ?? const SessionLoading();
        final VoidCallback signOut = widget.service.signOut;
        return switch (session) {
          SessionLoading() => const _Loading(),
          SignedOut() => widget.guest,
          ActiveSession(role: AppRole.admin || AppRole.staff) => AdminShell(
            session: session,
            repository: _repo,
            service: widget.service,
          ),
          ActiveSession(role: AppRole.guardian) => GuardianHome(
            session: session,
            repository: _repo,
            onSignOut: signOut,
          ),
          ActiveSession(:final AppRole role) => AccountStatusScreen(
            icon: Icons.construction_outlined,
            title: 'Welcome to SaMaVeDa',
            message: role == AppRole.teacher
                ? 'Your Teacher workspace is being prepared. The academy will '
                      'let you know when it opens.'
                : 'Your student space is being prepared. The academy will let '
                      'you know when it opens.',
            onSignOut: signOut,
          ),
          UnapprovedSession(:final String identifier) => AccountStatusScreen(
            icon: Icons.person_search_outlined,
            title: "This account isn't linked yet",
            message:
                '$identifier is not registered with the academy. Please ask '
                'the academy to add it, then sign in again.',
            onSignOut: signOut,
          ),
          DisabledSession() => AccountStatusScreen(
            icon: Icons.block_outlined,
            title: 'Account disabled',
            message:
                'This account has been disabled. Please contact the academy.',
            onSignOut: signOut,
          ),
          ExpiredSession() => AccountStatusScreen(
            icon: Icons.lock_clock_outlined,
            title: 'Session expired',
            message: 'For your security, please sign in again.',
            onSignOut: signOut,
            signOutLabel: 'Sign in again',
          ),
        };
      },
    ),
  );
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Semantics(
        label: 'Loading your account',
        child: CircularProgressIndicator(
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    ),
  );
}

/// Full-screen account state with a single way out.
class AccountStatusScreen extends StatelessWidget {
  const AccountStatusScreen({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    required this.onSignOut,
    this.signOutLabel = 'Sign out',
  });

  final IconData icon;
  final String title;
  final String message;
  final VoidCallback onSignOut;
  final String signOutLabel;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: AppTheme.systemBars,
    child: Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpace.xxl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSize.contentMaxWidth,
              ),
              child: Column(
                children: <Widget>[
                  BrandEmptyState(icon: icon, title: title, message: message),
                  const SizedBox(height: AppSpace.xl),
                  PillButton.outlined(
                    label: signOutLabel,
                    onPressed: onSignOut,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
