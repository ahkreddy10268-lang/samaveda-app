import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';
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
  });

  final AccountState state;

  /// 10 digits; shown on "not linked" so the person sees which number failed.
  final String? mobileNumber;

  /// Overrides the default action. Required for [AccountState.offline]
  /// (retry) and [AccountState.sessionExpired] (go to sign-in).
  final VoidCallback? onPrimary;

  @override
  Widget build(BuildContext context) {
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

  Future<void> _defaultAction(BuildContext context) async {
    final NavigatorState nav = Navigator.of(context);
    if (state == AccountState.notLinked || state == AccountState.disabled) {
      await EntryScope.of(context).auth.signOut();
    }
    nav.popUntil((Route<dynamic> r) => r.isFirst);
  }
}
