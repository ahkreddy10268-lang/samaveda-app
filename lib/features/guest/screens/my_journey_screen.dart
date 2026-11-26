import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/brand_button.dart';
import '../../../core/widgets/brand_page.dart';
import '../../../core/widgets/nav_row.dart';
import '../../../core/widgets/section_header.dart';
import '../../identity/data/identity_service.dart';
import '../../identity/presentation/session_gate.dart';
import '../../identity/presentation/sign_in_screens.dart';
import '../../../core/widgets/pill_button.dart';

/// My Journey for guests (Figma `screen-my-journey`, node 12652:22343).
///
/// Kept from Figma: title, welcome card and its CTA. Left out until
/// verified: "What Saamaveda Offers You" claims, FAQ answers and WhatsApp.
/// Sign-in has no backend yet, so it explains that honestly.
class MyJourneyScreen extends StatelessWidget {
  const MyJourneyScreen({
    super.key,
    this.onBookDemo,
    this.onViewIntroduction,
    this.onAbout,
    this.onLearning,
    this.onSchedule,
  });

  final VoidCallback? onBookDemo;

  /// Explore rows; each hidden when null. Learning and Schedule open the
  /// guest restriction screens.
  final VoidCallback? onAbout;
  final VoidCallback? onLearning;
  final VoidCallback? onSchedule;

  /// Replays the onboarding introduction.
  final VoidCallback? onViewIntroduction;

  static const String signInLabel = 'Sign in / Register';
  static const String signInSoonTitle = 'Accounts open soon';

  void _signIn(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    builder: (BuildContext context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.xxl,
          0,
          AppSpace.xxl,
          AppSpace.xxl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Semantics(
              header: true,
              child: Text(
                signInSoonTitle,
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontSize: 24,
                ),
              ),
            ),
            const SizedBox(height: AppSpace.s),
            Text(
              "Student and family sign-in isn't available in this version "
              'of the app yet.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpace.xl),
            PillButton.filled(
              label: 'OK',
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final AppTokens tokens = AppTokens.of(context);
    final VoidCallback? intro = onViewIntroduction;
    return BrandPage(
      title: 'My Journey',
      subtitle: 'Welcome to SaMaVeDa Music Academy',
      children: <Widget>[
        const SizedBox(height: AppSpace.xxl),
        // Figma welcome card: maroon, 24 pt radius, gold CTA.
        Container(
          padding: const EdgeInsets.all(AppSpace.xl),
          decoration: BoxDecoration(
            color: scheme.primary,
            borderRadius: BorderRadius.circular(AppRadius.xl),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Semantics(
                header: true,
                child: Text(
                  'Welcome, Music Explorer',
                  style: text.displaySmall?.copyWith(
                    color: tokens.onHero,
                    fontSize: 24,
                  ),
                ),
              ),
              const SizedBox(height: AppSpace.l),
              BrandButton(
                label: 'Book a Free Demo Class',
                onPressed: onBookDemo,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.xxl),
        Container(
          padding: const EdgeInsets.all(AppSpace.xl),
          decoration: BoxDecoration(
            color: scheme.surfaceContainer,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: tokens.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text('Already a student?', style: text.titleLarge),
              const SizedBox(height: AppSpace.xs),
              Text(
                'Sign in to follow your learning, practice and Musical '
                'Growth.',
                style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: AppSpace.l),
              PillButton.outlined(
                label: signInLabel,
                onPressed: () {
                  final IdentityService? identity = IdentityScope.of(context);
                  identity == null
                      ? _signIn(context)
                      : Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => SignInScreen(service: identity),
                          ),
                        );
                },
              ),
            ],
          ),
        ),
        if (onAbout != null ||
            onLearning != null ||
            onSchedule != null) ...<Widget>[
          const SizedBox(height: AppSpace.xxl),
          const SectionHeader(title: 'Explore'),
          const SizedBox(height: AppSpace.m),
          if (onAbout case final VoidCallback open)
            NavRow(
              icon: Icons.account_balance_outlined,
              title: 'About SaMaVeDa',
              subtitle: 'Our courses and branches',
              onTap: open,
            ),
          if (onLearning case final VoidCallback open)
            NavRow(
              icon: Icons.menu_book_outlined,
              title: 'Learning',
              subtitle: 'For enrolled students',
              locked: true,
              onTap: open,
            ),
          if (onSchedule case final VoidCallback open)
            NavRow(
              icon: Icons.event_note_outlined,
              title: 'Class Schedule',
              subtitle: 'For enrolled students',
              locked: true,
              onTap: open,
            ),
        ],
        if (intro != null) ...<Widget>[
          const SizedBox(height: AppSpace.l),
          Center(
            child: TextButton(
              onPressed: intro,
              style: TextButton.styleFrom(
                foregroundColor: tokens.link,
                minimumSize: const Size(48, 48),
                textStyle: text.labelLarge,
              ),
              child: const Text('View introduction'),
            ),
          ),
        ],
      ],
    );
  }
}
