import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/preview/preview_mode.dart';
import '../../core/test_mode/test_mode.dart';
import '../../design_system/design_system.dart';
import 'entry_contract.dart';
import 'entry_widgets.dart';
import 'sign_in_screens.dart';
import 'test_sign_in_screen.dart';
import '../sound/sound_screens.dart';

Future<T?> _push<T>(BuildContext context, Widget screen) =>
    Navigator.of(context).push<T>(MaterialPageRoute<T>(builder: (_) => screen));

/// Entry / Welcome — Google Stitch G05 "Welcome / Choose Your Path".
/// First screen for anyone signed out: guest first, then members.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final EntryScope scope = EntryScope.of(context);
    final TextStyle link = SvType.label;
    return Scaffold(
      backgroundColor: c.background,
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[c.background, c.surface],
          ),
        ),
        child: SafeArea(
          child: CustomScrollView(
            slivers: <Widget>[
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: SvSpace.s20),
                sliver: SliverList.list(
                  children: <Widget>[
                    const SizedBox(height: SvSpace.s12),
                    Row(
                      children: <Widget>[
                        const SvLogo(),
                        const SizedBox(width: SvSpace.s12),
                        Expanded(
                          child: ExcludeSemantics(
                            child: Text(
                              'MUSIC ACADEMY',
                              style: SvType.overline.copyWith(
                                color: c.gold700,
                                letterSpacing: 1.5,
                              ),
                            ),
                          ),
                        ),
                        const SoundToggleButton(),
                      ],
                    ),
                    const SizedBox(height: SvSpace.s12),
                    _Hero(colors: c),
                    const SizedBox(height: SvSpace.s24),
                    Semantics(
                      header: true,
                      child: Text(
                        'Your Musical Journey Starts Here',
                        style: SvType.display.copyWith(color: c.textPrimary),
                      ),
                    ),
                    const SizedBox(height: SvSpace.s8),
                    Text(
                      'Discover the art of Indian classical music, explore our '
                      'learning experiences and find the right beginning for '
                      'your musical journey.',
                      style: SvType.body.copyWith(color: c.textSecondaryAa),
                    ),
                    const SizedBox(height: SvSpace.s24),
                  ],
                ),
              ),
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    SvSpace.s20,
                    0,
                    SvSpace.s20,
                    SvSpace.s24,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: <Widget>[
                      SvPill(
                        label: 'Explore as Guest',
                        height: 48,
                        trailingIcon: Icons.arrow_forward_rounded,
                        onPressed: () => scope.actions.onExploreGuest(context),
                      ),
                      const SizedBox(height: SvSpace.s8),
                      SvPill(
                        label: "I'm Already a Member",
                        height: 48,
                        style: SvPillStyle.outlined,
                        onPressed: () => _push<void>(
                          context,
                          const ChooseRoleScreen(mode: RoleMode.signIn),
                        ),
                      ),
                      const SizedBox(height: SvSpace.s8),
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: SvSpace.s8,
                        children: <Widget>[
                          SvTextAction(
                            label: 'Activate My Account',
                            style: link.copyWith(color: c.accent),
                            onPressed: () => _push<void>(
                              context,
                              const ChooseRoleScreen(mode: RoleMode.activate),
                            ),
                          ),
                          ExcludeSemantics(
                            child: Text(
                              '•',
                              style: link.copyWith(color: c.divider),
                            ),
                          ),
                          SvTextAction(
                            label: 'Book a Free Demo',
                            style: link.copyWith(color: c.primary),
                            onPressed: () => scope.actions.onBookDemo(context),
                          ),
                        ],
                      ),
                      if (TestMode.enabled)
                        SvTextAction(
                          label: '${TestSignInScreen.title} (test mode)',
                          onPressed: () =>
                              _push<void>(context, const TestSignInScreen()),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Stitch editorial hero: studio photo, maroon fade, gold eyebrow.
class _Hero extends StatelessWidget {
  const _Hero({required this.colors});

  final SvColors colors;

  @override
  Widget build(BuildContext context) {
    final SvColors c = colors;
    return Container(
      height: 256,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: c.brandFill,
        borderRadius: BorderRadius.circular(SvRadius.xl),
        border: Border.all(color: c.divider),
        boxShadow: SvShadow.elevated,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Image.asset(
            'assets/stitch/welcome_hero.jpg',
            fit: BoxFit.cover,
            semanticLabel:
                'Sunlit music studio with instruments on a woven rug',
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                // Solid under the eyebrow so gold stays above 4.5:1.
                stops: const <double>[0, 0.22, 0.6, 1],
                colors: <Color>[
                  c.brandFill,
                  c.brandFill,
                  c.brandFill.withValues(alpha: 0.2),
                  c.brandFill.withValues(alpha: 0),
                ],
              ),
            ),
          ),
          Positioned(
            left: SvSpace.s16,
            bottom: SvSpace.s16,
            child: Text(
              'OPEN TO ALL LEARNERS',
              style: SvType.overline.copyWith(
                color: c.accentOnBrand,
                letterSpacing: 2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum RoleMode { signIn, activate }

/// Entry / Sign in — choose role (12738:1572) and
/// Entry / Activate — choose role (12738:1623). The role picked here only
/// chooses the sign-in method; the account's real role comes from the
/// backend after sign-in.
class ChooseRoleScreen extends StatelessWidget {
  const ChooseRoleScreen({super.key, required this.mode});

  final RoleMode mode;

  @override
  Widget build(BuildContext context) {
    final bool signIn = mode == RoleMode.signIn;
    return EntryScaffold(
      title: signIn ? 'Welcome Back to SaMaVeDa' : 'Activate your account',
      subtitle: signIn
          ? 'Choose your account type to continue to your academy space.'
          : 'Accounts are created by SaMaVeDa Music Academy. Choose who you are to see how to start.',
      footer: EntryFooter(
        links: <(String, VoidCallback)>[
          if (signIn)
            (
              'Activate My Account',
              () => _push<void>(
                context,
                const ChooseRoleScreen(mode: RoleMode.activate),
              ),
            ),
          entryHelpLink(context),
        ],
      ),
      children: <Widget>[
        SvNavRow(
          title: 'Student',
          subtitle: signIn
              ? 'Continue your learning journey.'
              : 'Set up by the academy with your family',
          icon: SvIcon.music,
          // Test mode only: seeded students sign in by email. Release keeps
          // the pending screen until the student-login policy is decided
          // (open decision D92, tied to the age cutoff).
          onTap: () {
            PreviewMode.openRole = 'student';
            _push<void>(
              context,
              (TestMode.enabled || PreviewMode.openLogin) && signIn
                  ? const StaffSignInScreen(neutral: true)
                  : const StudentAccessScreen(),
            );
          },
        ),
        entryGap,
        SvNavRow(
          title: 'Parent / Guardian',
          subtitle: signIn
              ? "Stay connected with your child's learning."
              : 'Use the mobile number given at admission',
          iconData: Icons.family_restroom_outlined,
          onTap: () {
            PreviewMode.openRole = 'guardian';
            _push<void>(
              context,
              signIn ? const PhoneSignInScreen() : const ActivateParentScreen(),
            );
          },
        ),
        entryGap,
        SvNavRow(
          title: 'Teacher / Guru',
          subtitle: signIn
              ? 'Access your teaching workspace.'
              : 'Accept your email invitation',
          iconData: Icons.cast_for_education_outlined,
          onTap: () {
            PreviewMode.openRole = 'teacher';
            _push<void>(
              context,
              signIn
                  ? const StaffSignInScreen()
                  : const AcceptInvitationScreen(),
            );
          },
        ),
        entryGap,
        SvNavRow(
          title: 'Academy Admin',
          subtitle: signIn
              ? 'Access academy operations.'
              : 'Created by the academy owner only',
          iconData: Icons.admin_panel_settings_outlined,
          onTap: () {
            PreviewMode.openRole = 'admin';
            _push<void>(context, const StaffSignInScreen(admin: true));
          },
        ),
      ],
    );
  }
}

/// Entry / Activate a parent account (12741:1723).
class ActivateParentScreen extends StatelessWidget {
  const ActivateParentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return EntryScaffold(
      title: 'Activate Your SaMaVeDa Account',
      subtitle:
          'Account activation is available to people who have been invited '
          'by SaMaVeDa. Parents use the mobile number given at admission.',
      tag: 'Invitation',
      bottom: SvPill(
        label: 'Continue with mobile number',
        onPressed: () => _push<void>(context, const PhoneSignInScreen()),
      ),
      children: const <Widget>[
        EntrySteps(<String>[
          'At admission, the academy registers your mobile number.',
          'Sign in with that number and enter the one-time code we send.',
          'Your children appear once the academy links them to you.',
        ]),
        SizedBox(height: SvSpace.s8),
        EntryNote(
          'If your number isn’t recognised, ask your branch to add it.',
        ),
      ],
    );
  }
}

/// Entry / Accept teacher invitation (12741:1751).
class AcceptInvitationScreen extends StatelessWidget {
  const AcceptInvitationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return EntryScaffold(
      title: 'Activate Your SaMaVeDa Account',
      subtitle:
          'Have you received an invitation from the academy? Use your '
          'invitation to begin setting up your account.',
      tag: 'Invitation',
      bottom: SvPill(
        label: 'Go to teacher sign-in',
        onPressed: () => _push<void>(context, const StaffSignInScreen()),
      ),
      children: const <Widget>[
        EntrySteps(<String>[
          'The academy invites each teacher by work email.',
          'Open the link in the invitation email to set your password.',
          'Then sign in with that email and password.',
        ]),
        SizedBox(height: SvSpace.s8),
        EntryNote(
          'Didn’t get the email? Use “Reset password” on the sign-in screen, '
          'or ask the academy admin to invite you again.',
        ),
      ],
    );
  }
}

/// Entry / Student access — pending activation (12738:1663).
class StudentAccessScreen extends StatelessWidget {
  const StudentAccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final EntryScope scope = EntryScope.of(context);
    final void Function(BuildContext)? preview = kDebugMode
        ? scope.actions.onStudentPreview
        : null;
    return EntryScaffold(
      title: 'Your Learning Space Is Waiting',
      subtitle:
          'Your academy account may need to be activated or linked before you '
          'can access your student learning space.',
      tag: 'Student Access',
      children: <Widget>[
        const EntryNote(
          'Need help accessing your account? Your parent or guardian, or the '
          'academy team, can help confirm that your student account is ready.',
        ),
        if (preview != null) ...<Widget>[
          const SizedBox(height: SvSpace.s16),
          const EntryNote(
            'Preview builds only: open the Student experience with synthetic data. '
            'No account is created and nothing is sent to the academy.',
          ),
          const SizedBox(height: SvSpace.s8),
          SvPill(
            label: 'Preview as a student (debug preview only)',
            style: SvPillStyle.outlined,
            onPressed: () => preview(context),
          ),
        ],
        const SizedBox(height: SvSpace.s20),
        SvNavRow(
          title: 'Continue as Parent / Guardian',
          subtitle: 'Follow your child from a guardian account',
          icon: SvIcon.family,
          onTap: () => _push<void>(context, const PhoneSignInScreen()),
        ),
        entryGap,
        SvNavRow(
          title: 'Contact the Academy — 9866513521',
          subtitle: 'Call the academy team',
          icon: SvIcon.phone,
          onTap: entryHelpLink(context).$2,
        ),
        entryGap,
        SvNavRow(
          title: 'Ask at your branch',
          subtitle: 'Find your SaMaVeDa Music Academy branch',
          icon: SvIcon.pin,
          onTap: () => scope.actions.onFindBranch(context),
        ),
        entryGap,
        SvNavRow(
          title: 'Explore SaMaVeDa as Guest',
          subtitle: 'Courses, branches and events',
          icon: SvIcon.compass,
          onTap: () => scope.actions.onExploreGuest(context),
        ),
      ],
    );
  }
}
