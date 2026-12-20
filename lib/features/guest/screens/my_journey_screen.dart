import 'package:material_ui/material_ui.dart';

import '../../../core/theme/guest_theme.dart';
import '../../../design_system/design_system.dart';
import '../../booking/data/last_request_store.dart';
import '../../booking/presentation/widgets/booking_stitch.dart';
import '../../journey/data/journey_repository.dart';
import '../../journey/domain/guest_request.dart';
import '../../journey/presentation/journey_screens.dart';
import '../../journey/presentation/lookup_screens.dart';

/// My Journey tab — Stitch G41 (no request on this device) and G42 (the
/// latest request). A verified lookup (G44/G45) replaces the device copy
/// with the academy's record.
class MyJourneyScreen extends StatefulWidget {
  const MyJourneyScreen({
    super.key,
    required this.onBookDemo,
    this.links,
    this.repository,
    this.onViewIntroduction,
  });

  final VoidCallback onBookDemo;
  final JourneyLinks? links;
  final JourneyRepository? repository;

  /// Replays the onboarding introduction.
  final VoidCallback? onViewIntroduction;

  static const String title = 'Your Musical Journey';
  static const String noRequestTitle = 'No Demo Request Yet';
  static const String findLabel = 'Find My Request';
  static const String detailsLabel = 'View Request Details';

  @override
  State<MyJourneyScreen> createState() => _MyJourneyScreenState();
}

class _MyJourneyScreenState extends State<MyJourneyScreen> {
  @override
  void initState() {
    super.initState();
    LastRequestStore.ensureLoaded();
  }

  JourneyLinks get _links =>
      widget.links ?? JourneyLinks(bookDemo: widget.onBookDemo);
  JourneyRepository get _repo => widget.repository ?? journeyRepository;

  void _open(Widget page) =>
      Navigator.of(context).push(guestRoute<void>(builder: (_) => page));

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<SentRequest?>(
    valueListenable: LastRequestStore.latest,
    builder: (BuildContext context, SentRequest? sent, _) =>
        ValueListenableBuilder<List<GuestRequest>?>(
          valueListenable: JourneySession.verified,
          builder: (BuildContext context, List<GuestRequest>? found, _) {
            final GuestRequest? r = (found != null && found.isNotEmpty)
                ? found.first
                : sent == null
                ? null
                : GuestRequest.local(sent);
            return r == null ? _none(context) : _found(context, r);
          },
        ),
  );

  Widget _find() => SvTextAction(
    label: MyJourneyScreen.findLabel,
    onPressed: () => _open(FindRequestScreen(repository: _repo, links: _links)),
  );

  Widget _intro() => widget.onViewIntroduction == null
      ? const SizedBox.shrink()
      : SvTextAction(
          label: 'View introduction',
          onPressed: widget.onViewIntroduction,
        );

  /// G41.
  Widget _none(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final JourneyLinks l = _links;
    return BookingStitchPage(
      title: MyJourneyScreen.title,
      subtitle:
          'Your journey with SaMaVeDa begins with a first step. Your demo '
          'requests and next steps will appear here.',
      children: <Widget>[
        BookingCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Center(child: SvIconTile(Icons.explore_outlined)),
              const SizedBox(height: SvSpace.s12),
              Semantics(
                header: true,
                child: Text(
                  MyJourneyScreen.noRequestTitle,
                  textAlign: TextAlign.center,
                  style: SvType.title.copyWith(color: c.primary),
                ),
              ),
              const SizedBox(height: SvSpace.s8),
              Text(
                "You haven't submitted a demo request on this device yet. "
                'Explore our learning offerings and find a branch that '
                'suits you.',
                textAlign: TextAlign.center,
                style: SvType.body.copyWith(color: c.textSecondaryAa),
              ),
              const SizedBox(height: SvSpace.s16),
              SvPill(
                label: 'Request a Free Demo',
                trailingIcon: Icons.arrow_forward_rounded,
                onPressed: l.onBookDemo,
              ),
              if (l.courses case final VoidCallback go)
                SvTextAction(label: 'Explore Courses', onPressed: go),
              _find(),
            ],
          ),
        ),
        const BookingHeading('Explore SaMaVeDa'),
        for (final (IconData icon, String label, VoidCallback? go)
            in <(IconData, String, VoidCallback?)>[
              (Icons.location_on_outlined, 'Our Branches', l.branches),
              (Icons.person_outline_rounded, 'Meet Our Gurus', l.gurus),
              (Icons.photo_library_outlined, 'Moments in Music', l.moments),
              (Icons.help_outline_rounded, 'Frequently Asked Questions', l.faq),
            ])
          if (go != null) SvNavRow(iconData: icon, title: label, onTap: go),
        const SizedBox(height: SvSpace.s16),
        const BookingHelpCard(
          title: 'Need Help Getting Started?',
          body:
              'Our academy team can help you understand the learning '
              'options and branch timings.',
        ),
        _intro(),
      ],
    );
  }

  /// G42.
  Widget _found(BuildContext context, GuestRequest r) {
    final SvColors c = SvColors.of(context);
    final JourneyLinks l = _links;
    final List<String> steps = <String>[
      'Request received|Your demo request has been submitted.',
      'Academy review|The academy will review your preferences.',
      'Academy follow-up|The academy will contact you about the next steps.',
    ];
    return BookingStitchPage(
      title: MyJourneyScreen.title,
      subtitle: r.verified
          ? 'Here is your latest demo request from the academy.'
          : 'Here is the latest demo request available on this device.',
      children: <Widget>[
        BookingCard(
          title: 'Your Demo Request',
          trailing: SvChip(label: r.statusLabel, tone: SvChipTone.brand),
          child: BookingRows(<(String, String)>[
            ('Reference', r.reference),
            ("Learner's name", r.learnerName ?? '—'),
            ('Learning offering', courseName(r.courseId)),
            if (r.bookingFor case final who?) ('Learner type', who.label),
            ('Preferred branch', branchName(r.branchId)),
            if (r.preference case final String p) ('Your preferred timing', p),
          ]),
        ),
        const SizedBox(height: SvSpace.s12),
        SvPill(
          label: MyJourneyScreen.detailsLabel,
          trailingIcon: Icons.arrow_forward_rounded,
          onPressed: () => _open(
            RequestDetailsScreen(request: r, repository: _repo, links: l),
          ),
        ),
        if (l.courses case final VoidCallback go)
          SvTextAction(label: 'Explore Courses', onPressed: go),
        if (!r.verified) _find(),
        const BookingHeading('What Happens Next?'),
        for (final (int i, String s) in steps.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: SvSpace.s12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                CircleAvatar(
                  radius: 14,
                  backgroundColor: i == 0 ? c.primary : c.iconTile,
                  child: i == 0
                      ? Icon(Icons.check_rounded, size: 16, color: c.onBrand)
                      : Text(
                          '${i + 1}',
                          style: SvType.label.copyWith(color: c.primary),
                        ),
                ),
                const SizedBox(width: SvSpace.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        s.split('|').first,
                        style: SvType.bodyBold.copyWith(color: c.textPrimary),
                      ),
                      Text(
                        s.split('|').last,
                        style: SvType.caption.copyWith(
                          color: c.textSecondaryAa,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: SvSpace.s8),
        const BookingHelpCard(
          title: 'Questions About Your Request?',
          body: 'Contact the academy if you need help with your demo request.',
        ),
        if (!r.verified)
          Padding(
            padding: const EdgeInsets.only(top: SvSpace.s12),
            child: Text(
              'This screen shows the latest request available on this device.',
              textAlign: TextAlign.center,
              style: SvType.caption.copyWith(color: c.textSecondaryAa),
            ),
          ),
        _intro(),
      ],
    );
  }
}
