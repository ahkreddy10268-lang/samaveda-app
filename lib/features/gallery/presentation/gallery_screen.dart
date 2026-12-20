import 'package:animations/animations.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/content/academy_channels.dart';
import '../../../core/platform/external_links.dart';
import '../../../design_system/design_system.dart';
import '../../branches/presentation/branches_screen.dart';
import '../../courses/presentation/courses_screen.dart';
import '../data/story_stitch.dart';
import 'story_detail_screen.dart';

/// Moments in Music — Google Stitch G28: the featured story, category
/// chips, a two-column story grid, then branches and the free demo. Every
/// story card grows into its G29 page.
class GalleryScreen extends StatefulWidget {
  const GalleryScreen({
    super.key,
    required this.onBack,
    required this.onCourseSelected,
    required this.onAllCourses,
    required this.onBranches,
    required this.onBookDemo,
  });

  static const String title = 'Moments in Music';

  final VoidCallback onBack;
  final ValueChanged<String> onCourseSelected;
  final VoidCallback onAllCourses;
  final VoidCallback onBranches;
  final VoidCallback onBookDemo;

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  static const List<String> _filters = <String>[
    'All',
    'Vocal',
    'Violin',
    'Keyboard',
  ];

  String _filter = 'All';

  Widget _detail(BuildContext ctx, StoryStitch s) => StoryDetailScreen(
    story: s,
    onBack: () => Navigator.of(ctx).maybePop(),
    onCourseSelected: widget.onCourseSelected,
    onAllCourses: () {
      Navigator.of(ctx).maybePop();
      widget.onAllCourses();
    },
    onBookDemo: widget.onBookDemo,
  );

  /// Wide stories take a row; narrow ones pair up. A narrow story left
  /// without a partner takes the row rather than leave a hole.
  List<List<StoryStitch>> _rows(List<StoryStitch> stories) {
    final List<List<StoryStitch>> rows = <List<StoryStitch>>[];
    List<StoryStitch>? open;
    for (final StoryStitch s in stories) {
      if (s.wide || _filter != 'All') {
        if (open != null) rows.add(open);
        open = null;
        rows.add(<StoryStitch>[s]);
      } else if (open == null) {
        open = <StoryStitch>[s];
      } else {
        rows.add(<StoryStitch>[...open, s]);
        open = null;
      }
    }
    if (open != null) rows.add(open);
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final List<StoryStitch> visible = <StoryStitch>[
      for (final StoryStitch s in StoryStitchContent.stories)
        if (_filter == 'All' || s.category == _filter) s,
    ];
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
            BackLogoBar(onBack: widget.onBack),
            const SizedBox(height: SvSpace.s16),
            Semantics(
              header: true,
              child: Text(
                GalleryScreen.title,
                style: SvType.h1.copyWith(color: c.textPrimary),
              ),
            ),
            const SizedBox(height: SvSpace.s8),
            Text(
              'Explore the joy of learning, practice and musical expression.',
              style: SvType.body.copyWith(color: c.textSecondaryAa),
            ),
            const SizedBox(height: SvSpace.s16),
            SvEntrance(
              index: 0,
              child: StoryCard(
                story: StoryStitchContent.featured,
                featured: true,
                detailBuilder: _detail,
              ),
            ),
            const SizedBox(height: SvSpace.s12),
            Wrap(
              spacing: SvSpace.s8,
              children: <Widget>[
                for (final String f in _filters)
                  _FilterChip(
                    label: f,
                    selected: f == _filter,
                    onTap: () => setState(() => _filter = f),
                  ),
              ],
            ),
            const SizedBox(height: SvSpace.s12),
            AnimatedSize(
              duration: SvMotion.of(context).medium,
              curve: SvMotion.emphasized,
              alignment: Alignment.topCenter,
              child: AnimatedSwitcher(
                duration: SvMotion.of(context).normal,
                child: Column(
                  key: ValueKey<String>(_filter),
                  children: <Widget>[
                    for (final List<StoryStitch> row in _rows(visible))
                      Padding(
                        padding: const EdgeInsets.only(bottom: SvSpace.s12),
                        child: row.length == 1
                            ? StoryCard(
                                story: row.single,
                                detailBuilder: _detail,
                              )
                            : IntrinsicHeight(
                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: <Widget>[
                                    for (final StoryStitch s
                                        in row) ...<Widget>[
                                      if (s != row.first)
                                        const SizedBox(width: SvSpace.s12),
                                      Expanded(
                                        child: StoryCard(
                                          story: s,
                                          compact: true,
                                          detailBuilder: _detail,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: SvSpace.s4),
            SvNavRow(
              title: 'More Moments on YouTube',
              subtitle: 'Performances and lessons on our channel',
              iconData: Icons.smart_display_outlined,
              trailing: Icon(
                Icons.open_in_new_rounded,
                size: 18,
                color: c.primary,
              ),
              onTap: () => ExternalLinks.open(
                context,
                AcademyChannels.youTube,
                failure: 'Could not open YouTube on this device.',
              ),
            ),
            const SizedBox(height: SvSpace.s16),
            _BranchesCard(onTap: widget.onBranches),
            const SizedBox(height: SvSpace.s16),
            BeginJourneyCard(
              body:
                  'Discover the learning opportunities available at SaMaVeDa.',
              note:
                  'Submitting a request does not confirm a visit. The academy '
                  'will review your request and respond.',
              onRequest: widget.onBookDemo,
            ),
          ],
        ),
      ),
    );
  }
}

/// A G28 story card. [featured]: photo under a maroon fade with the text
/// on it; otherwise photo above, category tag, serif title and blurb.
class StoryCard extends StatelessWidget {
  const StoryCard({
    super.key,
    required this.story,
    required this.detailBuilder,
    this.featured = false,
    this.compact = false,
  });

  final StoryStitch story;
  final bool featured;
  final bool compact;
  final Widget Function(BuildContext context, StoryStitch story) detailBuilder;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final SvMotion m = SvMotion.of(context);
    Widget content(VoidCallback open) => Semantics(
      button: true,
      label:
          '${featured ? 'Featured story. ' : ''}${story.title}. '
          '${story.blurb}',
      excludeSemantics: true,
      child: SvPressScale(
        enabled: true,
        child: InkWell(
          onTap: () {
            SvHaptics.select();
            open();
          },
          child: featured ? _featured(c) : _plain(c),
        ),
      ),
    );
    return OpenContainer<void>(
      transitionDuration: m.reduced ? Duration.zero : m.slow,
      transitionType: ContainerTransitionType.fadeThrough,
      closedElevation: 0,
      openElevation: 0,
      closedColor: featured ? c.brandFill : c.white,
      openColor: c.background,
      middleColor: c.background,
      closedShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(SvRadius.x2l),
        side: featured ? BorderSide.none : BorderSide(color: c.divider),
      ),
      tappable: false,
      closedBuilder: (BuildContext _, VoidCallback open) => content(open),
      openBuilder: (BuildContext ctx, VoidCallback _) =>
          detailBuilder(ctx, story),
    );
  }

  Widget _featured(SvColors c) => Stack(
    children: <Widget>[
      Positioned.fill(
        child: Image.asset(
          story.image,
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
                c.brandFill.withValues(alpha: 0.1),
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
          SvSpace.s64 + SvSpace.s24,
          SvSpace.s16,
          SvSpace.s16,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: SvSpace.s8,
                vertical: SvSpace.s4,
              ),
              decoration: ShapeDecoration(
                color: c.white,
                shape: const StadiumBorder(),
              ),
              child: Text(
                'FEATURED STORY',
                style: SvType.overline.copyWith(color: c.primary),
              ),
            ),
            const SizedBox(height: SvSpace.s8),
            Text(story.title, style: SvType.h1.copyWith(color: c.onBrand)),
            const SizedBox(height: SvSpace.s8),
            Text(story.blurb, style: SvType.caption.copyWith(color: c.onBrand)),
          ],
        ),
      ),
    ],
  );

  Widget _plain(SvColors c) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      AspectRatio(
        aspectRatio: compact ? 1.35 : 1.8,
        child: Image.asset(
          story.image,
          fit: BoxFit.cover,
          excludeFromSemantics: true,
        ),
      ),
      Padding(
        padding: const EdgeInsets.all(SvSpace.s12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  CategoryTag(story.category),
                  const SizedBox(height: SvSpace.s8),
                  Text(
                    story.title,
                    style: SvType.h2.copyWith(color: c.primary),
                  ),
                  const SizedBox(height: SvSpace.s4),
                  Text(
                    story.blurb,
                    style: SvType.caption.copyWith(color: c.textSecondaryAa),
                  ),
                ],
              ),
            ),
            if (!compact) ...<Widget>[
              const SizedBox(width: SvSpace.s8),
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: c.divider),
                ),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 16,
                  color: c.primary,
                ),
              ),
            ],
          ],
        ),
      ),
    ],
  );
}

class _BranchesCard extends StatelessWidget {
  const _BranchesCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Container(
      padding: const EdgeInsets.all(SvSpace.s16),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(SvRadius.x2l),
        border: Border.all(color: c.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(Icons.location_on_outlined, size: 18, color: c.accent),
              const SizedBox(width: SvSpace.s8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Learn Music at SaMaVeDa',
                      style: SvType.h2.copyWith(color: c.textPrimary),
                    ),
                    const SizedBox(height: SvSpace.s4),
                    Text(
                      'Explore our academy locations and find a learning '
                      'space near you.',
                      style: SvType.caption.copyWith(color: c.textSecondaryAa),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: SvSpace.s12),
          SvPill(
            label: 'Explore Our Branches',
            style: SvPillStyle.outlined,
            trailingIcon: Icons.arrow_forward_rounded,
            onPressed: onTap,
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: 'Show $label stories',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (!selected) SvHaptics.select();
          onTap();
        },
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: SvTarget.min),
          child: Center(
            widthFactor: 1,
            child: AnimatedContainer(
              duration: SvMotion.of(context).normal,
              curve: SvMotion.emphasized,
              padding: const EdgeInsets.symmetric(
                horizontal: SvSpace.s16,
                vertical: SvSpace.s4,
              ),
              decoration: ShapeDecoration(
                color: selected ? c.brandFill : c.white,
                shape: StadiumBorder(
                  side: BorderSide(color: selected ? c.brandFill : c.divider),
                ),
              ),
              child: Text(
                label,
                style: SvType.label.copyWith(
                  color: selected ? c.onBrand : c.textPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
