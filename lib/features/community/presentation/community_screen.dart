import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';
import '../../guest/screens/watch_practise_screen.dart';

/// A Community Connected Through Music — Google Stitch G32: a photo hero,
/// four community themes, Explore More Musical Moments and the closing
/// call to action. The owner's official channels are blended in
/// (2026-12-18): Watch & Practise joins the links and Follow SaMaVeDa sits
/// before the call to action.
class CommunityScreen extends StatelessWidget {
  const CommunityScreen({
    super.key,
    this.onBookDemo,
    this.onViewEvents,
    this.onOpenMoments,
    this.onGurus,
    this.onCourses,
    this.onWatchPractise,
  });

  static const String title = 'A Community Connected Through Music';

  final VoidCallback? onBookDemo;
  final VoidCallback? onViewEvents;
  final VoidCallback? onOpenMoments;
  final VoidCallback? onGurus;
  final VoidCallback? onCourses;
  final VoidCallback? onWatchPractise;

  static const List<(String, String, String)> _themes =
      <(String, String, String)>[
        (
          'assets/stitch/story_togetherness.jpg',
          'Learning Together',
          'Music learning can be a meaningful shared journey for children, '
              'adults and families.',
        ),
        (
          'assets/stitch/story_instruments.jpg',
          'Celebrating Musical Traditions',
          'Explore the traditions, compositions and instruments that make '
              'Indian classical music rich and expressive.',
        ),
        (
          'assets/stitch/community_families.jpg',
          'Families and Musical Discovery',
          'Discover how families can encourage curiosity, listening and '
              'regular musical practice.',
        ),
        (
          'assets/stitch/community_generations.jpg',
          'Music Across Generations',
          'Experience the joy of musical appreciation across ages and '
              'generations.',
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final List<(IconData, String, VoidCallback?)> links =
        <(IconData, String, VoidCallback?)>[
          (Icons.photo_library_outlined, 'Gallery & Stories', onOpenMoments),
          (Icons.event_outlined, 'Events & Experiences', onViewEvents),
          (Icons.person_outline, 'Meet Our Gurus', onGurus),
          (Icons.smart_display_outlined, 'Watch & Practise', onWatchPractise),
          (Icons.menu_book_outlined, 'Explore Courses', onCourses),
        ];
    final VoidCallback? courses = onCourses;
    final VoidCallback? demo = onBookDemo;
    return Material(
      color: c.background,
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            SvSpace.screen,
            SvSpace.s16,
            SvSpace.screen,
            SvSpace.s48 + SvSpace.s64,
          ),
          children: <Widget>[
            const Align(alignment: Alignment.centerLeft, child: SvLogo()),
            const SizedBox(height: SvSpace.s16),
            Semantics(
              header: true,
              child: Text(
                title,
                style: SvType.h1.copyWith(color: c.textPrimary),
              ),
            ),
            const SizedBox(height: SvSpace.s8),
            Text(
              'Discover the joy of learning, sharing and appreciating music '
              'together.',
              style: SvType.body.copyWith(color: c.textSecondaryAa),
            ),
            const SizedBox(height: SvSpace.s16),
            const SvEntrance(index: 0, child: _Hero()),
            for (final (String image, String t, String body) in _themes)
              Padding(
                padding: const EdgeInsets.only(top: SvSpace.s16),
                child: _ThemeCard(image: image, title: t, body: body),
              ),
            const SizedBox(height: SvSpace.s16),
            Container(
              padding: const EdgeInsets.all(SvSpace.s16),
              decoration: BoxDecoration(
                color: c.white,
                borderRadius: BorderRadius.circular(SvRadius.x2l),
                border: Border.all(color: c.divider),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Semantics(
                    header: true,
                    child: Text(
                      'Explore More Musical Moments',
                      style: SvType.h2.copyWith(color: c.primary),
                    ),
                  ),
                  for (final (IconData icon, String label, VoidCallback? tap)
                      in links)
                    if (tap != null)
                      Padding(
                        padding: const EdgeInsets.only(top: SvSpace.s8),
                        child: SvNavRow(
                          title: label,
                          iconData: icon,
                          onTap: tap,
                        ),
                      ),
                ],
              ),
            ),
            const SizedBox(height: SvSpace.s16),
            const StayConnectedCard(),
            if (courses != null || demo != null) ...<Widget>[
              const SizedBox(height: SvSpace.s16),
              Container(
                padding: const EdgeInsets.all(SvSpace.s16),
                decoration: BoxDecoration(
                  color: c.brandFill,
                  borderRadius: BorderRadius.circular(SvRadius.x2l),
                  boxShadow: SvShadow.elevated,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Semantics(
                      header: true,
                      child: Text(
                        'Begin Your Own Musical Journey',
                        style: SvType.h2.copyWith(color: c.onBrand),
                      ),
                    ),
                    const SizedBox(height: SvSpace.s8),
                    Text(
                      'Explore learning opportunities at SaMaVeDa and discover '
                      'where your musical journey can begin.',
                      style: SvType.caption.copyWith(color: c.onBrand),
                    ),
                    if (courses != null) ...<Widget>[
                      const SizedBox(height: SvSpace.s16),
                      SvPill(
                        label: 'Explore Courses',
                        style: SvPillStyle.gold,
                        trailingIcon: Icons.arrow_forward_rounded,
                        onPressed: courses,
                      ),
                    ],
                    if (demo != null) ...<Widget>[
                      const SizedBox(height: SvSpace.s8),
                      SvPill(
                        label: 'Request a Free Demo',
                        style: SvPillStyle.ghost,
                        onPressed: demo,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(SvRadius.x2l),
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: Image.asset(
              'assets/stitch/community_hero.jpg',
              fit: BoxFit.cover,
              excludeFromSemantics: true,
            ),
          ),
          // Solid maroon behind the text keeps it readable at any size.
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const <double>[0, 0.45, 0.7],
                  colors: <Color>[
                    c.brandFill.withValues(alpha: 0.15),
                    c.brandFill.withValues(alpha: 0.85),
                    c.brandFill,
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              SvSpace.s16,
              SvSpace.s64 + SvSpace.s32,
              SvSpace.s16,
              SvSpace.s16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Where Music Brings Us Together',
                  style: SvType.h1.copyWith(color: c.onBrand),
                ),
                const SizedBox(height: SvSpace.s8),
                Text(
                  'Explore a shared appreciation for Indian classical music, '
                  'learning and cultural expression.',
                  style: SvType.caption.copyWith(color: c.onBrand),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeCard extends StatelessWidget {
  const _ThemeCard({
    required this.image,
    required this.title,
    required this.body,
  });

  final String image;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: c.white,
        borderRadius: BorderRadius.circular(SvRadius.x2l),
        border: Border.all(color: c.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AspectRatio(
            aspectRatio: 2,
            child: Image.asset(
              image,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(SvSpace.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: SvType.h2.copyWith(color: c.primary)),
                const SizedBox(height: SvSpace.s4),
                Text(
                  body,
                  style: SvType.caption.copyWith(color: c.textSecondaryAa),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
