import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';
import '../branches/presentation/branches_screen.dart' show callAcademy;
import 'entry_contract.dart';
import 'entry_widgets.dart';

enum AccountState { notLinked, disabled, sessionExpired, offline }

/// G05 Not linked, G06 Account disabled, G07 Session expired, G08 Offline.
/// The app can open these from anywhere (for example when a token refresh
/// fails); inside the entry flow they open after a sign-in result.
class AccountStateScreen extends StatelessWidget {
  const AccountStateScreen({
    super.key,
    required this.state,
    this.mobileNumber,
    this.onPrimary,
    this.parent = false,
  });

  final AccountState state;

  /// Parent phone sign-in: "not linked" shows Stitch
  /// parent-account-not-ready-yet instead of the general card.
  final bool parent;

  /// 10 digits; shown on "not linked" so the person sees which number failed.
  final String? mobileNumber;

  /// Overrides the default action. Required for [AccountState.offline]
  /// (retry) and [AccountState.sessionExpired] (go to sign-in).
  final VoidCallback? onPrimary;

  @override
  Widget build(BuildContext context) {
    if (parent && state == AccountState.notLinked) {
      return _parentNotReady(context);
    }
    final SvColors c = SvColors.of(context);
    final (
      SvIcon icon,
      String title,
      String message,
      String action,
    ) = switch (state) {
      AccountState.notLinked => (
        SvIcon.alert,
        'This account isn’t linked yet',
        '${mobileNumber == null ? 'This number' : formatMobile(mobileNumber!)} is not registered '
            'with the academy. Ask the academy to add it, then sign in again.',
        'Sign out',
      ),
      AccountState.disabled => (
        SvIcon.lock,
        'Account disabled',
        'This account has been disabled. Please contact the academy.',
        'OK',
      ),
      AccountState.sessionExpired => (
        SvIcon.clock,
        'Session expired',
        'For your security, please sign in again.',
        'Sign in again',
      ),
      AccountState.offline => (
        SvIcon.offline,
        'You are offline',
        'Connect to the internet and try again. What you saw last stays on screen.',
        'Try again',
      ),
    };

    return PopScope(
      // Back from "not linked" / "disabled" would return to a half-signed-in
      // form; the action below signs out and returns to the start instead.
      canPop: state == AccountState.offline,
      child: EntryScaffold(
        showBack: false,
        title: title,
        leading: Align(
          alignment: Alignment.centerLeft,
          child: Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: c.surface, shape: BoxShape.circle),
            child: SvIconView(icon, size: 24, color: c.primary),
          ),
        ),
        bottom: SvPill(
          label: action,
          onPressed: onPrimary ?? () => _defaultAction(context),
        ),
        children: <Widget>[
          Semantics(
            liveRegion: true,
            child: Text(
              message,
              style: SvType.support.copyWith(color: c.textPrimary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _parentNotReady(BuildContext context) => PopScope(
    canPop: false,
    child: EntryScaffold(
      showBack: false,
      tag: 'Parent Access',
      title: 'Your Parent Account Isn’t Ready Yet',
      subtitle:
          'Your access to the SaMaVeDa Parent Portal may need to be set up by '
          'the academy team.',
      bottom: SvPill(
        label: 'Contact the Academy',
        icon: Icons.call_outlined,
        onPressed: () => callAcademy(context),
      ),
      footer: EntryPlainAction(
        label: 'Try Another Number',
        onPressed: () async {
          final NavigatorState nav = Navigator.of(context);
          await EntryScope.of(context).auth.signOut();
          nav.pop();
        },
      ),
      children: <Widget>[
        if (mobileNumber != null)
          Text(
            '${formatMobile(mobileNumber!)} is not linked to a parent account '
            'yet.',
            style: SvType.support.copyWith(
              color: SvColors.of(context).textPrimary,
            ),
          ),
        const SizedBox(height: SvSpace.s12),
        const EntryNote(
          'What You Can Do: if you have already enrolled your child or '
          'received an invitation, please contact the academy so the team can '
          'check your account details.',
        ),
        const SizedBox(height: SvSpace.s8),
        const EntryNote(
          'Have an Academy Invitation? Parent invitation codes are not in use '
          'yet. The academy activates parent accounts directly.',
        ),
      ],
    ),
  );

  Future<void> _defaultAction(BuildContext context) async {
    final NavigatorState nav = Navigator.of(context);
    if (state == AccountState.notLinked || state == AccountState.disabled) {
      await EntryScope.of(context).auth.signOut();
    }
    nav.popUntil((Route<dynamic> r) => r.isFirst);
  }
}
