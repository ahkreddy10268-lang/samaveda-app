import 'package:material_ui/material_ui.dart';

import '../../../core/theme/guest_theme.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/brand_button.dart';
import '../../../core/widgets/brand_page.dart';
import '../../../core/widgets/nav_row.dart';
import '../../../core/widgets/section_header.dart';
import '../../booking/presentation/whatsapp_sheet.dart';
import '../../identity/data/identity_service.dart';
import '../../identity/presentation/session_gate.dart';
import '../../identity/presentation/sign_in_screens.dart';
import '../../../core/widgets/pill_button.dart';
import '../../booking/data/last_request_store.dart';
import '../../booking/presentation/your_request_screen.dart';
import '../../branches/data/branch_catalog.dart';
import '../../courses/data/course_catalog.dart';

/// My Journey for guests (Figma `screen-my-journey`, node 12652:22343).
///
/// Original frame order (D74): welcome card and CTA, "What Saamaveda Offers
/// You" (three cards, now linked to Courses, Faculty and Community with
/// verified wording), "Common Questions" (opens the FAQ) and "Have specific
/// queries?" (WhatsApp). Added after them because the app needs them: Sign
/// in, the guest's latest demo request, and Explore (About, branches).
class MyJourneyScreen extends StatelessWidget {
  const MyJourneyScreen({
    super.key,
    this.onBookDemo,
    this.onViewIntroduction,
    this.onAbout,
    this.onBranches,
    this.onLearning,
    this.onSchedule,
    this.onCourses,
    this.onFaculty,
    this.onCommunity,
    this.onFaq,
  });

  /// "What Saamaveda Offers You" and "Common Questions" destinations.
  final VoidCallback? onCourses;
  final VoidCallback? onFaculty;
  final VoidCallback? onCommunity;
  final VoidCallback? onFaq;

  final VoidCallback? onBookDemo;

  /// Explore rows; each hidden when null. Learning and Schedule open the
  /// guest restriction screens.
  final VoidCallback? onAbout;
  final VoidCallback? onBranches;
  final VoidCallback? onLearning;
  final VoidCallback? onSchedule;

  /// Replays the onboarding introduction.
  final VoidCallback? onViewIntroduction;

  static const String signInLabel = 'Sign in';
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
              const SizedBox(height: AppSpace.xs),
              Text(
                'Unlock traditional sangeetham secrets.',
                style: text.bodyMedium?.copyWith(color: tokens.onHero),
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
        const SectionHeader(title: 'What SaMaVeDa Music Academy Offers You'),
        const SizedBox(height: AppSpace.m),
        for (final (String title, String body, VoidCallback? go)
            in <(String, String, VoidCallback?)>[
              (
                'Structured Curriculum',
                'Vocal, Violin and Keyboard courses',
                onCourses,
              ),
              ('Our Teachers', 'Meet the academy teachers', onFaculty),
              (
                'Performance Sabhas',
                'Recitals and events from the academy',
                onCommunity,
              ),
            ])
          if (go != null) _CompactRow(title: title, subtitle: body, onTap: go),
        if (onFaq case final VoidCallback faq) ...<Widget>[
          const SizedBox(height: AppSpace.xl),
          const SectionHeader(title: 'Common Questions'),
          const SizedBox(height: AppSpace.m),
          for (final String q in const <String>[
            'What happens in a free demo class?',
            'What age groups does SaMaVeDa Music Academy teach?',
            'Do I need prior experience with classical music?',
          ])
            _CompactRow(title: q, onTap: faq),
        ],
        const SizedBox(height: AppSpace.m),
        // Figma inline link line.
        Center(
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Text(
                'Have specific queries? ',
                style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
              TextButton(
                onPressed: () => WhatsAppShare.showEnquiry(context),
                style: TextButton.styleFrom(
                  foregroundColor: tokens.link,
                  minimumSize: const Size(48, 48),
                  padding: EdgeInsets.zero,
                  textStyle: text.labelLarge,
                ),
                child: const Text('Chat on WhatsApp'),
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
                          guestRoute<void>(
                            builder: (_) => SignInScreen(service: identity),
                          ),
                        );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.xxl),
        const _LatestRequest(),
        if (onAbout != null ||
            onBranches != null ||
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
          if (onBranches case final VoidCallback open)
            NavRow(
              icon: Icons.location_on_outlined,
              title: 'Find a branch',
              subtitle: 'Five branches across Hyderabad',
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

/// What a guest can know about a demo request they sent. Guests have no
/// account, so the app cannot look a request up; it never shows anyone's
/// requests here.
class _RequestNote extends StatelessWidget {
  const _RequestNote();

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpace.l),
        decoration: BoxDecoration(
          color: scheme.surfaceContainer,
          borderRadius: BorderRadius.circular(AppRadius.lg + 4),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(Icons.confirmation_number_outlined, color: scheme.primary),
            const SizedBox(width: AppSpace.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Semantics(
                    header: true,
                    child: Text(
                      'Sent a demo request?',
                      style: text.titleMedium,
                    ),
                  ),
                  const SizedBox(height: AppSpace.xs),
                  Text(
                    'Your booking reference is on the confirmation screen. '
                    'Keep it to quote to the academy. Request history '
                    'appears here once guest accounts open.',
                    style: text.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The request this device sent, if any; otherwise where a reference lives.
class _LatestRequest extends StatefulWidget {
  const _LatestRequest();

  @override
  State<_LatestRequest> createState() => _LatestRequestState();
}

class _LatestRequestState extends State<_LatestRequest> {
  @override
  void initState() {
    super.initState();
    LastRequestStore.ensureLoaded();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<SentRequest?>(
    valueListenable: LastRequestStore.latest,
    builder: (BuildContext context, SentRequest? r, _) {
      if (r == null) return const _RequestNote();
      return NavRow(
        icon: Icons.confirmation_number_outlined,
        title: 'Your demo request',
        subtitle:
            '${r.reference} · ${CourseCatalog.byId(r.courseId)?.name ?? ''} '
            'at ${BranchCatalog.byId(r.branchId)?.name ?? ''} · received',
        onTap: () => Navigator.of(
          context,
        ).push(guestRoute<void>(builder: (_) => YourRequestScreen(request: r))),
      );
    },
  );
}

/// Figma My Journey row: sand card, gold dot when it has a caption
/// (offers), chevron when it is a question.
class _CompactRow extends StatelessWidget {
  const _CompactRow({required this.title, required this.onTap, this.subtitle});

  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final String? sub = subtitle;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.s),
      child: Material(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.l,
                vertical: AppSpace.m,
              ),
              child: Row(
                children: <Widget>[
                  if (sub != null) ...<Widget>[
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: scheme.secondary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: AppSpace.m),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          title,
                          style: sub == null
                              ? text.bodyMedium
                              : text.titleSmall?.copyWith(
                                  color: scheme.primary,
                                ),
                        ),
                        if (sub != null)
                          Text(
                            sub,
                            style: text.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (sub == null)
                    Icon(Icons.chevron_right, color: scheme.primary),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
