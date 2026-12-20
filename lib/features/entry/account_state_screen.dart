import 'package:material_ui/material_ui.dart';

import '../../core/content/academy_channels.dart';
import '../../core/platform/external_links.dart';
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
    return switch (state) {
      AccountState.notLinked => _notLinked(context),
      AccountState.disabled => _paused(context),
      AccountState.sessionExpired => _expired(context),
      AccountState.offline => _offline(context),
    };
  }

  /// Guest browsing, when this screen sits inside the entry flow.
  (String, VoidCallback)? _guestLink(BuildContext context) {
    final EntryScope? scope = context
        .dependOnInheritedWidgetOfExactType<EntryScope>();
    if (scope == null) return null;
    return ('Explore as Guest', () => scope.actions.onExploreGuest(context));
  }

  Widget _notLinked(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return PopScope(
      canPop: false,
      child: EntryScaffold(
        showBack: false,
        title: 'This account isn’t linked yet',
        leading: _badge(c, SvIcon.alert),
        bottom: SvPill(
          label: 'Sign out',
          onPressed: onPrimary ?? () => _defaultAction(context),
        ),
        children: <Widget>[
          Semantics(
            liveRegion: true,
            child: Text(
              '${mobileNumber == null ? 'This number' : formatMobile(mobileNumber!)} '
              'is not registered with the academy. Ask the academy to add it, '
              'then sign in again.',
              style: SvType.support.copyWith(color: c.textPrimary),
            ),
          ),
        ],
      ),
    );
  }

  /// Stitch X03 Account Paused by Academy.
  Widget _paused(BuildContext context) {
    final (String, VoidCallback)? guest = _guestLink(context);
    return PopScope(
      canPop: false,
      child: EntryScaffold(
        showBack: false,
        tag: 'Access Paused',
        title: 'Your Account Is Paused',
        leading: _badge(SvColors.of(context), SvIcon.lock),
        subtitle:
            'The academy has paused access to this account. Your records are '
            'kept safely. Please contact the academy to restore access.',
        bottom: SvPill(
          label: 'Call the Academy (9866513521)',
          icon: Icons.call_outlined,
          onPressed: () => callAcademy(context),
        ),
        footer: EntryFooter(
          links: <(String, VoidCallback)>[
            (
              'WhatsApp the Academy',
              () => ExternalLinks.open(
                context,
                AcademyChannels.whatsApp(
                  'Hello SaMaVeDa team, my app account shows as paused. '
                  'Could you please check it?',
                ),
                failure: 'WhatsApp could not be opened.',
              ),
            ),
            ?guest,
            ('Sign Out', onPrimary ?? () => _defaultAction(context)),
          ],
        ),
        children: const <Widget>[
          EntryNote(
            'What you can still do: browse SaMaVeDa as a guest, call or '
            'WhatsApp the academy, or visit any branch during office hours.',
          ),
          SizedBox(height: SvSpace.s8),
          EntryNote(
            'If you think this is a mistake, the academy can check it for you.',
          ),
        ],
      ),
    );
  }

  /// Stitch X02 Session Expired.
  Widget _expired(BuildContext context) => PopScope(
    canPop: false,
    child: EntryScaffold(
      showBack: false,
      title: 'Please Sign In Again',
      subtitle:
          'For your family’s privacy, you were signed out after a period of '
          'inactivity. Your classes, fees and messages are safe.',
      leading: _badge(SvColors.of(context), SvIcon.clock),
      bottom: SvPill(
        label: 'Sign In Again',
        onPressed: onPrimary ?? () => _defaultAction(context),
      ),
      footer: EntryFooter(
        links: <(String, VoidCallback)>[entryHelpLink(context)],
      ),
      children: const <Widget>[],
    ),
  );

  /// Stitch X04 No Internet Connection. It opens when signing in fails
  /// offline, before anything is saved for this person, so the saved list
  /// says so honestly.
  Widget _offline(BuildContext context) => EntryScaffold(
    showBack: false,
    tag: 'You’re offline',
    title: 'You’re Offline',
    subtitle: 'Check your mobile data or Wi-Fi, then try again.',
    leading: _badge(SvColors.of(context), SvIcon.offline),
    bottom: SvPill(
      label: 'Try Again',
      onPressed: onPrimary ?? () => _defaultAction(context),
    ),
    footer: EntryFooter(
      links: <(String, VoidCallback)>[
        ('Call the Academy (9866513521)', () => callAcademy(context)),
      ],
    ),
    children: const <Widget>[
      EntryNote(
        'Saved on this phone: nothing yet. Your classes, fees and messages '
        'appear once you are signed in and online.',
      ),
    ],
  );

  Widget _badge(SvColors c, SvIcon icon) => Align(
    alignment: Alignment.centerLeft,
    child: Container(
      width: 56,
      height: 56,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: c.surface, shape: BoxShape.circle),
      child: SvIconView(icon, size: 24, color: c.primary),
    ),
  );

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
