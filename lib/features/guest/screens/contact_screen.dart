import 'package:material_ui/material_ui.dart';

import '../../../core/content/academy_channels.dart';
import '../../../core/platform/external_links.dart';
import '../../../design_system/design_system.dart';
import '../../branches/data/branch_catalog.dart';
import '../../branches/domain/branch.dart';
import '../../branches/presentation/branches_screen.dart';
import '../../courses/presentation/courses_screen.dart';
import 'watch_practise_screen.dart';

/// Contact the Academy — Google Stitch GU02, with the owner's confirmed
/// channels blended in (2026-12-18): Stitch's "email not configured" note
/// becomes the academy email, and Follow SaMaVeDa plus Watch & Practise
/// are added before the free-demo card.
class ContactAcademyScreen extends StatelessWidget {
  const ContactAcademyScreen({
    super.key,
    required this.onBranchSelected,
    this.onBack,
    this.onBookDemo,
    this.onWatchPractise,
  });

  final ValueChanged<Branch> onBranchSelected;
  final VoidCallback? onBack;
  final VoidCallback? onBookDemo;
  final VoidCallback? onWatchPractise;

  /// Stitch GU02 order and labels.
  static const List<(String, String)> _branches = <(String, String)>[
    ('gachibowli', 'Hyderabad'),
    ('kondapur', 'Hyderabad'),
    ('nallagandla', 'Hyderabad'),
    ('miyapur', 'Mayuri Nagar, Hyderabad'),
    ('madinaguda', 'Hyderabad'),
  ];

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final VoidCallback? back = onBack;
    final VoidCallback? demo = onBookDemo;
    final VoidCallback? watch = onWatchPractise;
    void open(Uri uri, String what) {
      SvHaptics.light();
      ExternalLinks.open(
        context,
        uri,
        failure: 'Could not open $what. Call ${AcademyChannels.phoneDisplay}.',
      );
    }

    return Material(
      color: c.background,
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            SvSpace.screen,
            SvSpace.s8,
            SvSpace.screen,
            SvSpace.s48 + SvSpace.s64,
          ),
          children: <Widget>[
            if (back != null) BackLogoBar(onBack: back),
            const SizedBox(height: SvSpace.s16),
            Text(
              'CONTACT THE ACADEMY',
              style: SvType.overline.copyWith(color: c.accent),
            ),
            const SizedBox(height: SvSpace.s8),
            Semantics(
              header: true,
              child: Text(
                "We're Here to Help",
                style: SvType.h1.copyWith(color: c.textPrimary),
              ),
            ),
            const SizedBox(height: SvSpace.s8),
            Text(
              'Have a question about our courses, a free demo, or whether '
              'online or in-person learning suits you best? Reach out '
              'directly and we will be glad to guide you.',
              style: SvType.body.copyWith(color: c.textSecondaryAa),
            ),
            const SizedBox(height: SvSpace.s16),
            _Card(
              title: 'Reach Us Directly',
              trailing: AcademyChannels.phoneDisplay,
              children: <Widget>[
                SvPill(
                  label: 'Call ${AcademyChannels.phoneDisplay}',
                  icon: Icons.call_outlined,
                  onPressed: () => open(AcademyChannels.call, 'the phone app'),
                ),
                const SizedBox(height: SvSpace.s8),
                _SoftPill(
                  label: 'Message on WhatsApp',
                  icon: Icons.chat_outlined,
                  onTap: () => open(AcademyChannels.whatsApp(), 'WhatsApp'),
                ),
                const SizedBox(height: SvSpace.s8),
                Text(
                  'WhatsApp opens a prefilled message for you to review before '
                  'sending. Nothing is sent automatically.',
                  style: SvType.caption.copyWith(color: c.textSecondaryAa),
                ),
                const SizedBox(height: SvSpace.s12),
                SvNavRow(
                  title: 'Email the Academy',
                  subtitle: AcademyChannels.email,
                  iconData: Icons.mail_outline,
                  onTap: () => open(AcademyChannels.mail, 'your email app'),
                ),
              ],
            ),
            const SizedBox(height: SvSpace.s16),
            _Card(
              title: 'What You Can Ask About',
              children: <Widget>[
                Text(
                  'Our team can help with questions about any of our approved '
                  'learning offerings and formats:',
                  style: SvType.caption.copyWith(color: c.textSecondaryAa),
                ),
                const SizedBox(height: SvSpace.s8),
                const Wrap(
                  spacing: SvSpace.s8,
                  runSpacing: SvSpace.s8,
                  children: <Widget>[
                    CategoryTag('Vocal'),
                    CategoryTag('Violin'),
                    CategoryTag('Keyboard'),
                    CategoryTag('Online Learning'),
                    CategoryTag('Offline Learning (Hyderabad)'),
                  ],
                ),
                const SizedBox(height: SvSpace.s12),
                Text(
                  'International learners and learners outside Hyderabad can '
                  'join through Online Learning. In-person branch classes are '
                  'available only at our five Hyderabad locations below.',
                  style: SvType.caption.copyWith(color: c.textPrimary),
                ),
              ],
            ),
            const SizedBox(height: SvSpace.s24),
            const SvSectionHeader(title: 'Find a Branch'),
            const SizedBox(height: SvSpace.s4),
            Text(
              'Five Hyderabad class locations (branch addresses are class '
              'centres, not a central office).',
              style: SvType.caption.copyWith(color: c.textSecondaryAa),
            ),
            const SizedBox(height: SvSpace.s12),
            for (final (String id, String area) in _branches)
              if (BranchCatalog.byId(id) case final Branch b)
                Padding(
                  padding: const EdgeInsets.only(bottom: SvSpace.s8),
                  child: SvNavRow(
                    title: b.name,
                    subtitle: '$area · View schedule & directions',
                    iconData: Icons.location_on_outlined,
                    onTap: () => onBranchSelected(b),
                  ),
                ),
            if (watch != null) ...<Widget>[
              const SizedBox(height: SvSpace.s16),
              SvNavRow(
                title: 'Watch & Practise',
                subtitle: 'YouTube channel and practice sheets',
                iconData: Icons.smart_display_outlined,
                onTap: watch,
              ),
            ],
            const SizedBox(height: SvSpace.s16),
            const StayConnectedCard(),
            if (demo != null) ...<Widget>[
              const SizedBox(height: SvSpace.s16),
              BeginJourneyCard(
                title: 'Ready for a Free Demo?',
                label: 'Book a Free Demo',
                body:
                    'Share your course and learning preferences to request a '
                    'free demo with the academy.',
                note:
                    'Submitting a request does not confirm a visit. The '
                    'academy will review your request and respond.',
                onRequest: demo,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.title, required this.children, this.trailing});

  final String title;
  final String? trailing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final String? t = trailing;
    return Container(
      padding: const EdgeInsets.all(SvSpace.s16),
      decoration: BoxDecoration(
        color: c.white,
        borderRadius: BorderRadius.circular(SvRadius.x2l),
        border: Border.all(color: c.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: SvSpace.s8,
            children: <Widget>[
              Semantics(
                header: true,
                child: Text(title, style: SvType.h2.copyWith(color: c.primary)),
              ),
              if (t != null)
                Text(t, style: SvType.caption.copyWith(color: c.textPrimary)),
            ],
          ),
          const SizedBox(height: SvSpace.s12),
          ...children,
        ],
      ),
    );
  }
}

class _SoftPill extends StatelessWidget {
  const _SoftPill({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: SvPressScale(
        enabled: true,
        child: Material(
          color: c.iconTile,
          shape: StadiumBorder(side: BorderSide(color: c.divider)),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: SvTarget.min),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Icon(icon, size: 18, color: c.primary),
                  const SizedBox(width: SvSpace.s8),
                  Flexible(
                    child: Text(
                      label,
                      style: SvType.label.copyWith(color: c.primary),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
