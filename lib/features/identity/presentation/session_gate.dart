import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';

import '../../../core/widgets/brand_page.dart';
import '../../../core/widgets/offline_banner.dart';
import '../../admin/data/academy_repository.dart';
import '../../admin/presentation/admin_shell.dart';
import '../../entry/account_state_screen.dart';
import '../../student/presentation/student_home.dart';
import '../../teacher/presentation/teacher_home.dart';
import '../../guardian/presentation/guardian_home.dart';
import '../data/identity_service.dart';
import '../domain/session.dart';
import 'sign_in_screens.dart';
import '../../family/family_repository.dart';
import '../../teacher/data/class_repository.dart';
import '../../events/events_data.dart';
import '../../messages/messages.dart';
import '../../../core/sound/sound_port.dart';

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
    this.classes,
    this.family,
    this.messages,
    this.welcome,
    this.signOutOnOpen = false,
  });

  /// D99: every app open goes Splash → intro → Login, even for an account
  /// that was signed in last time, so the saved session is ended first.
  final bool signOutOnOpen;

  final IdentityService service;
  final Widget guest;

  /// First run only: shown instead of [guest] while signed out, until the
  /// person signs in or chooses to explore as a guest.
  final Widget Function(VoidCallback onGuest)? welcome;

  /// Defaults to the Firestore repository.
  final AcademyRepository? repository;

  /// Parent and student reads about a child (D90); same default rule.
  final FamilyRepository? family;

  /// Questions, messages and announcements (D90 step 6); same default rule.
  final MessagesRepository? messages;

  /// Teacher class records; defaults to Firestore when [repository] is the
  /// default too (preview and test builds pass their own or none).
  final ClassRepository? classes;

  @override
  State<SessionGate> createState() => _SessionGateState();
}

class _SessionGateState extends State<SessionGate> with WidgetsBindingObserver {
  late final AcademyRepository _repo = widget.repository ?? AcademyRepository();
  late final ClassRepository? _classes =
      widget.classes ??
      (widget.repository == null ? FirestoreClassRepository() : null);
  late final FamilyRepository? _family =
      widget.family ??
      (widget.repository == null ? FirestoreFamilyRepository() : null);

  late final MessagesRepository? _messages =
      widget.messages ??
      (widget.repository == null ? FirestoreMessagesRepository() : null);

  /// Gives a parent, student or teacher home the child reads, when there are any.
  /// M06 for teachers: the strip shows while their classes come from cache.
  Widget _teacherFrame(Widget home) => switch (_classes) {
    final FirestoreClassRepository c => OfflineFrame(
      saved: c.showingSavedData,
      child: home,
    ),
    _ => home,
  };

  Widget _withFamily(Widget home) {
    final FamilyRepository? f = _family;
    return _withMessages(
      f == null ? home : FamilyHost(repository: f, child: home),
    );
  }

  Widget _withMessages(Widget home) {
    final MessagesRepository? m = _messages;
    return m == null ? home : MessagesHost(repository: m, child: home);
  }

  late final StreamSubscription<Session> _sub;
  Session _session = const SessionLoading();
  late bool _showWelcome = widget.welcome != null;

  /// True until the open-time sign-out finishes; restored sessions are
  /// ignored meanwhile so no Home flashes before Login.
  late bool _opening = widget.signOutOnOpen;

  /// The account whose pages may be open; cleared when access ends.
  String? _activeUid;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.repository == null) {
      EventsScope.active ??= FirestoreEventsRepository();
    }
    _sub = widget.service.sessions().listen(_show);
    if (_opening) {
      widget.service.signOut().whenComplete(() {
        _opening = false;
        _show(const SignedOut());
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _sub.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _session is ActiveSession) {
      widget.service.recheck();
    }
  }

  void _show(Session s) {
    if (!mounted) return;
    if (_opening && s is! SessionLoading) return;
    if (s is SessionLoading) return setState(() => _session = s);
    final String? uid = s is ActiveSession ? s.uid : null;
    // Signed out, disabled, expired or another account: close every page
    // opened under the old session so none of it stays reachable.
    if (_activeUid != null && uid != _activeUid) {
      Navigator.of(context).popUntil((Route<dynamic> r) => r.isFirst);
    }
    // The role home appears for this account: one soft Sa (if sound is on).
    if (uid != null && uid != _activeUid) Sound.cue(SoundCue.signedIn);
    _activeUid = uid;
    setState(() {
      _session = s;
      // After any sign-in, a later sign-out lands on Guest Home.
      if (s is ActiveSession) _showWelcome = false;
    });
  }

  /// Disabled/expired: the account is already signed out; show the guest app.
  void _leave() {
    widget.service.signOut();
    _show(const SignedOut());
  }

  void _signInAgain() {
    _leave();
    if (widget.welcome != null) return setState(() => _showWelcome = true);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SignInScreen(service: widget.service),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Session session = _session;
    final VoidCallback signOut = widget.service.signOut;
    return IdentityScope(
      service: widget.service,
      child: Builder(
        builder: (BuildContext context) {
          return switch (session) {
            SessionLoading() => const _Loading(),
            SignedOut() => switch (widget.welcome) {
              final Widget Function(VoidCallback) w when _showWelcome => w(
                () => setState(() => _showWelcome = false),
              ),
              _ => widget.guest,
            },
            // M06: the screens that read academy records show the offline
            // strip while those records come from the phone's saved copy.
            ActiveSession(role: AppRole.admin) => OfflineFrame(
              saved: _repo.showingSavedData,
              child: _withMessages(
                AdminShell(
                  session: session,
                  repository: _repo,
                  service: widget.service,
                ),
              ),
            ),
            ActiveSession(role: AppRole.staff) => OfflineFrame(
              saved: _repo.showingSavedData,
              child: _withMessages(
                BranchStaffShell(
                  session: session,
                  repository: _repo,
                  service: widget.service,
                ),
              ),
            ),
            ActiveSession(role: AppRole.guardian) => OfflineFrame(
              saved: _repo.showingSavedData,
              child: _withFamily(
                GuardianHome(
                  session: session,
                  repository: _repo,
                  onSignOut: signOut,
                ),
              ),
            ),
            ActiveSession(role: AppRole.teacher) => _teacherFrame(
              _withFamily(
                TeacherHome(
                  session: session,
                  onSignOut: signOut,
                  classes: _classes,
                ),
              ),
            ),
            ActiveSession(role: AppRole.student) => _withFamily(
              StudentHome(session: session, onSignOut: signOut),
            ),
            // G05 names a mobile number; email accounts keep the plain card.
            UnapprovedSession(:final String identifier)
                when identifier.startsWith('+91') =>
              AccountStateScreen(
                state: AccountState.notLinked,
                mobileNumber: identifier.substring(3),
                onPrimary: signOut,
              ),
            UnapprovedSession(:final String identifier) => AccountStatusScreen(
              icon: Icons.person_search_outlined,
              title: "This account isn't linked yet",
              message:
                  '$identifier is not registered with the academy. Please ask '
                  'the academy to add it, then sign in again.',
              onSignOut: signOut,
            ),
            DisabledSession() => AccountStateScreen(
              state: AccountState.disabled,
              onPrimary: _leave,
            ),
            ExpiredSession() => AccountStateScreen(
              state: AccountState.sessionExpired,
              onPrimary: _signInAgain,
            ),
          };
        },
      ),
    );
  }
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
    value: SvTheme.systemBars(Brightness.light),
    child: Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(SvSpace.s24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: SvLayout.contentMaxWidth,
              ),
              // One full-width card that owns its action (D33).
              child: BrandEmptyState(
                icon: icon,
                title: title,
                message: message,
                actionLabel: signOutLabel,
                onAction: onSignOut,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
