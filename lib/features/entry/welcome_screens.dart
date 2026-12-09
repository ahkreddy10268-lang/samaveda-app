import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/test_mode/test_mode.dart';
import '../../design_system/design_system.dart';
import 'entry_contract.dart';
import 'entry_widgets.dart';
import 'sign_in_screens.dart';
import 'test_sign_in_screen.dart';
import '../sound/sound_screens.dart';

Future<T?> _push<T>(BuildContext context, Widget screen) =>
    Navigator.of(context).push<T>(MaterialPageRoute<T>(builder: (_) => screen));

/// Entry / Welcome (Figma 12738:1542). First screen for anyone signed out.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final EntryScope scope = EntryScope.of(context);
    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            SvSpace.screen,
            SvSpace.s16,
            SvSpace.screen,
            SvSpace.s24,
          ),
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: scope.logo ?? const SizedBox.shrink(),
                  ),
                ),
                const SoundToggleButton(),
              ],
            ),
            const SizedBox(height: SvSpace.s24),
            Semantics(
              header: true,
              child: Text(
                'Welcome to SaMaVeDa Music Academy',
                style: SvType.display.copyWith(color: c.primary),
              ),
            ),
            const SizedBox(height: SvSpace.s8),
            Text(
              'Vocal, Violin and Keyboard at five branches across Hyderabad.',
              style: SvType.support.copyWith(color: c.textSecondaryAa),
            ),
            const SizedBox(height: SvSpace.s24),
            _WelcomeCard(
              onBrand: true,
              icon: SvIcon.shield,
              title: 'Already with SaMaVeDa Music Academy?',
              body: 'For students, parents and guardians, teachers and academy staff.',
              actions: <Widget>[
                EntryOnBrandPill(
                  label: 'Sign in',
                  onPressed: () => _push<void>(
                    context,
                    const ChooseRoleScreen(mode: RoleMode.signIn),
                  ),
                ),
                entryGap,
                EntryOnBrandPill(
                  label: 'Activate my account',
                  outlined: true,
                  onPressed: () => _push<void>(
                    context,
                    const ChooseRoleScreen(mode: RoleMode.activate),
                  ),
                ),
              ],
            ),
            const SizedBox(height: SvSpace.s16),
            _WelcomeCard(
              onBrand: false,
              icon: SvIcon.compass,
              title: 'New to SaMaVeDa Music Academy?',
              body: 'Look around without an account: courses, branches, events and our teachers.',
              actions: <Widget>[
                SvPill(
                  label: 'Explore as a guest',
                  onPressed: () => scope.actions.onExploreGuest(context),
                ),
                const SizedBox(height: SvSpace.s8),
                SvPill(
                  label: 'Book a Free Demo Class',
                  style: SvPillStyle.gold,
                  onPressed: () => scope.actions.onBookDemo(context),
                ),
              ],
            ),
            if (TestMode.enabled) ...<Widget>[
              const SizedBox(height: SvSpace.s16),
              SvPill(
                label: '${TestSignInScreen.title} (test mode)',
                style: SvPillStyle.outlined,
                onPressed: () => _push<void>(context, const TestSignInScreen()),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard({
    required this.onBrand,
    required this.icon,
    required this.title,
    required this.body,
    required this.actions,
  });

  final bool onBrand;
  final SvIcon icon;
  final String title;
  final String body;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final Color titleColor = onBrand ? c.onBrand : c.primary;
    final Color bodyColor = onBrand ? c.onBrand : c.textSecondaryAa;
    return Container(
      padding: const EdgeInsets.all(SvSpace.s20),
      decoration: BoxDecoration(
        color: onBrand ? c.brandFill : c.surface,
        borderRadius: BorderRadius.circular(SvRadius.x2l),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(top: 5),
                child: SvIconView(
                  icon,
                  size: 18,
                  color: onBrand ? c.accentOnBrand : c.gold700,
                ),
              ),
              const SizedBox(width: SvSpace.s8),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: SvType.sectionTitle.copyWith(color: titleColor),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: SvSpace.s8),
          Text(body, style: SvType.support.copyWith(color: bodyColor)),
          const SizedBox(height: SvSpace.s20),
          ...actions,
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
    final SvColors c = SvColors.of(context);
    final EntryScope scope = EntryScope.of(context);
    final bool signIn = mode == RoleMode.signIn;
    return EntryScaffold(
      title: signIn ? 'Sign in' : 'Activate your account',
      subtitle: signIn
          ? 'Choose who you are. Accounts are set up by SaMaVeDa Music Academy.'
          : 'Accounts are created by SaMaVeDa Music Academy. Choose who you are to see how to start.',
      children: <Widget>[
        SvNavRow(
          title: 'Student',
          subtitle: signIn
              ? 'Learning, practice and Musical Growth'
              : 'Set up by the academy with your family',
          icon: SvIcon.music,
          // Test mode only: seeded students sign in by email. Release keeps
          // the pending screen until the student-login policy is decided
          // (open decision D92, tied to the age cutoff).
          onTap: () => _push<void>(
            context,
            TestMode.enabled && signIn
                ? const StaffSignInScreen(neutral: true)
                : const StudentAccessScreen(),
          ),
        ),
        entryGap,
        SvNavRow(
          title: 'Parent or guardian',
          subtitle: signIn
              ? 'Sign in with your mobile number'
              : 'Use the mobile number given at admission',
          icon: SvIcon.family,
          onTap: () => _push<void>(
            context,
            signIn ? const PhoneSignInScreen() : const ActivateParentScreen(),
          ),
        ),
        entryGap,
        SvNavRow(
          title: 'Teacher',
          subtitle: signIn
              ? 'Sign in with your academy email'
              : 'Accept your email invitation',
          icon: SvIcon.book,
          onTap: () => _push<void>(
            context,
            signIn ? const StaffSignInScreen() : const AcceptInvitationScreen(),
          ),
        ),
        entryGap,
        SvNavRow(
          title: 'Admin or owner',
          subtitle: signIn
              ? 'Academy administration'
              : 'Created by the academy owner only',
          icon: SvIcon.sliders,
          onTap: () => _push<void>(context, const StaffSignInScreen()),
        ),
        if (signIn) ...<Widget>[
          const SizedBox(height: SvSpace.s20),
          Semantics(
            header: true,
            child: Text(
              'Just looking?',
              style: SvType.rowTitle.copyWith(color: c.primary),
            ),
          ),
          entryGap,
          SvNavRow(
            title: 'Guest',
            subtitle: 'Explore the academy without an account',
            icon: SvIcon.compass,
            onTap: () => scope.actions.onExploreGuest(context),
          ),
        ],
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
      title: 'Activate a parent account',
      subtitle: 'Accounts are created by SaMaVeDa Music Academy.',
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
      title: 'Accept your invitation',
      subtitle: 'Accounts are created by SaMaVeDa Music Academy.',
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
    final SvColors c = SvColors.of(context);
    final EntryScope scope = EntryScope.of(context);
    final void Function(BuildContext)? preview = kDebugMode
        ? scope.actions.onStudentPreview
        : null;
    return EntryScaffold(
      title: 'Student access',
      subtitle: 'Your learning, practice and Musical Growth in one place.',
      children: <Widget>[
        SvPendingCard(
          feature: 'Student accounts aren’t open yet',
          purpose:
              'The academy sets up each student account itself, together with your family. '
              'Until then, your parent or guardian can follow your classes from their account.',
          opensWhen: 'Opens when the academy approves student sign-in.',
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
        const SizedBox(height: SvSpace.s24),
        Semantics(
          header: true,
          child: Text(
            'Meanwhile',
            style: SvType.rowTitle.copyWith(color: c.primary),
          ),
        ),
        entryGap,
        SvNavRow(
          title: 'Sign in as a parent',
          subtitle: 'Follow your child from a guardian account',
          icon: SvIcon.family,
          onTap: () => _push<void>(context, const PhoneSignInScreen()),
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
          title: 'Explore as a guest',
          subtitle: 'Courses, branches and events',
          icon: SvIcon.compass,
          onTap: () => scope.actions.onExploreGuest(context),
        ),
      ],
    );
  }
}
