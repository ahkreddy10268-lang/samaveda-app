import 'package:material_ui/material_ui.dart';

import '../../../core/content/media_ref.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/brand_lockup.dart';
import '../../../core/widgets/brand_page.dart';
import '../../../core/widgets/detail_page.dart';
import '../../../core/widgets/nav_row.dart';
import '../../../core/widgets/section_header.dart';
import '../../booking/presentation/whatsapp_sheet.dart';
import '../../branches/data/branch_catalog.dart';
import '../../branches/domain/branch.dart';
import '../../../core/widgets/draft_content.dart';
import '../data/figma_drafts.dart';
import 'figma_draft_views.dart';

/// Original Guest frames from Figma page "Guest" (`12215:14251`), section
/// 07 — About & Info, 06 (gallery) and 10 (404). The layouts follow the
/// frames; content the academy has not approved (testimonials, phone,
/// email, office hours, FAQ answers, legal text, photos) is replaced by an
/// honest pending line instead of being shown as fact (D74).

const String _pending =
    'The academy will publish this soon. Your branch can answer it today.';

/// Figma `screen-course-faq` (`12652:21903`).
class CourseFaqScreen extends StatefulWidget {
  const CourseFaqScreen({super.key});

  static const List<(String, String, String?)> questions =
      <(String, String, String?)>[
        (
          'Admissions',
          'What happens in a free demo class?',
          'You try a class at the branch you choose. The academy confirms '
              'the date and time with you before the class.',
        ),
        ('Admissions', 'Do I need prior experience in music?', null),
        (
          'Admissions',
          'What age groups does SaMaVeDa Music Academy teach?',
          null,
        ),
        ('Courses', 'How are classes structured?', null),
        ('Courses', 'What instruments do I need?', null),
        ('Schedule', 'Can I switch between courses?', null),
        (
          'Fees',
          'What is the fee structure?',
          'Fees are shared by your branch at admission.',
        ),
      ];

  @override
  State<CourseFaqScreen> createState() => _CourseFaqScreenState();
}

class _CourseFaqScreenState extends State<CourseFaqScreen> {
  static const List<String> _filters = <String>[
    'All',
    'Admissions',
    'Courses',
    'Schedule',
    'Fees',
  ];
  int _filter = 0;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return DetailPage(
      title: 'Frequently Asked Questions',
      subtitle: 'Everything you need to know about learning at the academy.',
      children: <Widget>[
        const SizedBox(height: AppSpace.l),
        Wrap(
          spacing: AppSpace.s,
          runSpacing: AppSpace.s,
          children: <Widget>[
            for (int i = 0; i < _filters.length; i++)
              ChoiceChip(
                label: Text(_filters[i]),
                selected: i == _filter,
                onSelected: (_) => setState(() => _filter = i),
              ),
          ],
        ),
        const SizedBox(height: AppSpace.l),
        for (final (String group, String q, String? a)
            in CourseFaqScreen.questions)
          if (_filter == 0 || _filters[_filter] == group)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.s),
              child: Material(
                color: scheme.surfaceContainer,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                clipBehavior: Clip.antiAlias,
                child: ExpansionTile(
                  shape: const Border(),
                  // Figma: sans question text; the first starts open.
                  initiallyExpanded: q == CourseFaqScreen.questions.first.$2,
                  title: Text(
                    q,
                    style: text.labelLarge?.copyWith(fontSize: 15),
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(
                    AppSpace.l,
                    0,
                    AppSpace.l,
                    AppSpace.l,
                  ),
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (q == CourseFaqScreen.questions.first.$2 &&
                        FigmaDraftViews.on(context))
                      DraftContent(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpace.s),
                          child: Text(FigmaDrafts.faqDemoAnswer),
                        ),
                      ),
                    Text(
                      a ?? _pending,
                      style: text.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        const SizedBox(height: AppSpace.l),
        const GuestWhatsAppCard(
          title: 'Still have questions?',
          body: 'Send the academy a message on WhatsApp.',
          dark: true,
        ),
      ],
    );
  }
}

/// Shared "Chat on WhatsApp" card (opens the WhatsApp preview sheet).
class GuestWhatsAppCard extends StatelessWidget {
  const GuestWhatsAppCard({
    super.key,
    required this.title,
    required this.body,
    this.dark = false,
  });

  final String title;
  final String body;

  /// Figma FAQ variant: maroon card, gold centred title.
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSpace.xl),
      decoration: BoxDecoration(
        color: dark ? scheme.primary : scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            title,
            textAlign: dark ? TextAlign.center : null,
            style: text.titleLarge?.copyWith(
              color: dark ? scheme.secondary : null,
            ),
          ),
          const SizedBox(height: AppSpace.xs),
          Text(
            body,
            textAlign: dark ? TextAlign.center : null,
            style: text.bodySmall?.copyWith(
              color: dark ? scheme.onPrimary : scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpace.l),
          FilledButton.icon(
            onPressed: () => WhatsAppShare.showEnquiry(context),
            icon: const Icon(Icons.chat_outlined),
            label: const Text('Chat on WhatsApp'),
            style: FilledButton.styleFrom(
              backgroundColor: WhatsAppShare.green,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(48),
            ),
          ),
        ],
      ),
    );
  }
}

/// Figma `screen-contact-academy` (`12652:21834`). Phone, email and office
/// hours differ between Figma frames and are unconfirmed, so they are not
/// shown; WhatsApp opens with the guest choosing the chat.
class ContactAcademyScreen extends StatelessWidget {
  const ContactAcademyScreen({super.key, required this.onBranchSelected});

  final ValueChanged<Branch> onBranchSelected;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    if (FigmaDraftViews.on(context)) {
      return const DetailPage(
        title: 'Contact Us',
        subtitle: "We're here to help you begin your musical journey.",
        children: <Widget>[
          SizedBox(height: AppSpace.xl),
          ContactDraft(),
          SizedBox(height: AppSpace.l),
          GuestWhatsAppCard(
            title: 'Chat with us on WhatsApp',
            body: 'WhatsApp opens with a message; you choose the chat.',
          ),
        ],
      );
    }
    return DetailPage(
      title: 'Contact Us',
      subtitle: "We're here to help you begin your musical journey.",
      children: <Widget>[
        const SizedBox(height: AppSpace.xl),
        NavRow(
          icon: Icons.call_outlined,
          title: 'Phone Support',
          subtitle: 'Number awaiting academy confirmation',
          locked: true,
          onTap: () => ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'The academy phone number is being confirmed. '
                'Visit or message your branch for now.',
              ),
            ),
          ),
        ),
        NavRow(
          icon: Icons.mail_outline,
          title: 'Email Address',
          subtitle: 'Email awaiting academy confirmation',
          locked: true,
          onTap: () => ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('The academy email address is being confirmed.'),
            ),
          ),
        ),
        const SizedBox(height: AppSpace.m),
        const GuestWhatsAppCard(
          title: 'Chat with us on WhatsApp',
          body: 'WhatsApp opens with a message; you choose the chat.',
        ),
        const SizedBox(height: AppSpace.xxl),
        const SectionHeader(title: 'Our branches'),
        const SizedBox(height: AppSpace.m),
        for (final Branch b in BranchCatalog.branches)
          NavRow(
            icon: Icons.location_on_outlined,
            title: '${b.name} Branch',
            subtitle: b.shortAddress?.value ?? 'Address to be confirmed',
            onTap: () => onBranchSelected(b),
          ),
        const SizedBox(height: AppSpace.l),
        Text('Academy Office Hours', style: text.titleLarge),
        const SizedBox(height: AppSpace.xs),
        Text(
          'Hours are being confirmed by the academy.',
          style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

/// Figma `screen-testimonials` (`12652:21776`): the student quotes, names
/// and ratings are not approved, so the frame shows its empty state.
class TestimonialsScreen extends StatelessWidget {
  const TestimonialsScreen({super.key});

  @override
  Widget build(BuildContext context) => FigmaDraftViews.on(context)
      ? DetailPage(
          title: 'What Our Students Say',
          subtitle: FigmaDrafts.testimonialsSubtitle,
          children: const <Widget>[
            SizedBox(height: AppSpace.xl),
            TestimonialsDraft(),
          ],
        )
      : const DetailPage(
          title: 'What Our Students Say',
          subtitle: 'Stories from students and families at the academy.',
          children: <Widget>[
            BrandEmptyState(
              icon: Icons.format_quote_outlined,
              title: 'Stories coming soon',
              message:
                  'Student and family stories will appear here once the academy '
                  'approves them.',
            ),
          ],
        );
}

/// Figma `screen-privacy-terms` (`12652:21976`): the Privacy Policy and
/// Terms tabs. The legal text is held until the academy supplies it.
class LegalInformationScreen extends StatefulWidget {
  const LegalInformationScreen({super.key});

  @override
  State<LegalInformationScreen> createState() => _LegalInformationScreenState();
}

class _LegalInformationScreenState extends State<LegalInformationScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) => DetailPage(
    title: 'Legal Information',
    children: <Widget>[
      const SizedBox(height: AppSpace.l),
      SegmentedButton<int>(
        showSelectedIcon: false,
        segments: const <ButtonSegment<int>>[
          ButtonSegment<int>(value: 0, label: Text('Privacy Policy')),
          ButtonSegment<int>(value: 1, label: Text('Terms & Conditions')),
        ],
        selected: <int>{_tab},
        onSelectionChanged: (Set<int> s) => setState(() => _tab = s.first),
      ),
      if (_tab == 0 && FigmaDraftViews.on(context)) ...<Widget>[
        const SizedBox(height: AppSpace.l),
        const PrivacyDraft(),
      ] else
        BrandEmptyState(
          icon: _tab == 0 ? Icons.privacy_tip_outlined : Icons.gavel_outlined,
          title: _tab == 0 ? 'Privacy Policy' : 'Terms & Conditions',
          message:
              'Not published yet. The academy will supply this text before '
              'release. Until then, only test records are stored and no '
              'consent is collected.',
        ),
    ],
  );
}

/// Figma `screen-gallery` (`12652:21501`) "Academy Moments": the category
/// chips work; photos appear once the academy supplies them.
class AcademyMomentsScreen extends StatefulWidget {
  const AcademyMomentsScreen({super.key});

  @override
  State<AcademyMomentsScreen> createState() => _AcademyMomentsScreenState();
}

class _AcademyMomentsScreenState extends State<AcademyMomentsScreen> {
  static const List<String> _f = <String>[
    'All',
    'Performances',
    'Campus',
    'Students',
    'Events',
  ];
  int _sel = 0;

  @override
  Widget build(BuildContext context) => DetailPage(
    title: 'Academy Moments',
    subtitle: 'Glimpses of our musical heritage and students.',
    children: <Widget>[
      const SizedBox(height: AppSpace.l),
      Wrap(
        spacing: AppSpace.s,
        runSpacing: AppSpace.s,
        children: <Widget>[
          for (int i = 0; i < _f.length; i++)
            ChoiceChip(
              label: Text(_f[i]),
              selected: i == _sel,
              onSelected: (_) => setState(() => _sel = i),
            ),
        ],
      ),
      if (FigmaDraftViews.on(context) &&
          FigmaDrafts.gallery.any(
            ((MediaRef, String) g) => _sel == 0 || g.$2 == _f[_sel],
          )) ...<Widget>[
        const SizedBox(height: AppSpace.l),
        GalleryDraftGrid(category: _f[_sel]),
      ] else
        BrandEmptyState(
          icon: Icons.photo_library_outlined,
          title: 'No photos yet',
          message:
              '${_sel == 0 ? 'Academy' : _f[_sel]} photos will appear here once '
              'the academy shares them.',
        ),
    ],
  );
}

/// Figma `screen-404` (`12652:22624`): unknown destinations. Logo bar with
/// close, icon tile, message, full-width Go to Home, Contact Support.
class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key, required this.onHome, this.onContact});

  final VoidCallback onHome;

  /// Opens Contact Us; the link is hidden when null.
  final VoidCallback? onContact;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: BrandLockup(
                      name: 'SaMaVeDa Music Academy',
                      color: scheme.primary,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: onHome,
                    icon: Icon(Icons.close, color: scheme.primary),
                  ),
                ],
              ),
              const Spacer(),
              Center(
                child: Container(
                  width: 104,
                  height: 104,
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Icon(
                    Icons.explore_off_outlined,
                    size: 40,
                    color: scheme.primary,
                  ),
                ),
              ),
              const SizedBox(height: AppSpace.xl),
              Semantics(
                header: true,
                child: Text(
                  'Page Not Found',
                  textAlign: TextAlign.center,
                  style: text.displaySmall?.copyWith(color: scheme.primary),
                ),
              ),
              const SizedBox(height: AppSpace.s),
              Text(
                "The page you're looking for doesn't exist or has been moved.",
                textAlign: TextAlign.center,
                style: text.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpace.xl),
              FilledButton(
                onPressed: onHome,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  shape: const StadiumBorder(),
                ),
                child: const Text('Go to Home'),
              ),
              if (onContact case final VoidCallback contact)
                TextButton(
                  onPressed: contact,
                  style: TextButton.styleFrom(
                    foregroundColor: AppTokens.of(context).link,
                    minimumSize: const Size(48, 48),
                    textStyle: text.labelLarge?.copyWith(
                      decoration: TextDecoration.underline,
                    ),
                  ),
                  child: const Text('Contact Support'),
                ),
              const Spacer(flex: 2),
            ],
          ),
        ),
      ),
    );
  }
}
