import 'package:animations/animations.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';
import '../../branches/presentation/branches_screen.dart';
import '../../courses/presentation/courses_screen.dart';
import '../data/event_stitch.dart';
import 'event_concept_screen.dart';

/// Music, Learning & Events — Google Stitch G30: banner, category chips,
/// one card per event concept ("Event information to be announced"), the
/// call card and branches. A card grows into its G31 page.
class EventsScreen extends StatefulWidget {
  const EventsScreen({
    super.key,
    this.onBack,
    this.onBookDemo,
    this.onViewBranches,
    this.onCourseSelected,
  });

  static const String title = 'Music, Learning & Events';

  /// Shown as the back circle when the screen is pushed; null on a tab.
  final VoidCallback? onBack;

  /// Kept for callers; Stitch G30 offers the call card instead.
  final VoidCallback? onBookDemo;
  final VoidCallback? onViewBranches;
  final ValueChanged<String>? onCourseSelected;

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  String _filter = EventStitchContent.categories.first;

  Widget _detail(BuildContext ctx, EventStitch e) => EventConceptScreen(
    event: e,
    onBack: () => Navigator.of(ctx).maybePop(),
    onCourseSelected: widget.onCourseSelected,
    onViewBranches: widget.onViewBranches == null
        ? null
        : () {
            Navigator.of(ctx).maybePop();
            widget.onViewBranches!();
          },
  );

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final List<EventStitch> visible = <EventStitch>[
      for (final EventStitch e in EventStitchContent.all)
        if (_filter == 'All' || e.category == _filter) e,
    ];
    final VoidCallback? back = widget.onBack;
    final VoidCallback? branches = widget.onViewBranches;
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
            if (back != null)
              BackLogoBar(onBack: back)
            else
              const Align(alignment: Alignment.centerLeft, child: SvLogo()),
            const SizedBox(height: SvSpace.s16),
            Semantics(
              header: true,
              child: Text(
                EventsScreen.title,
                style: SvType.h1.copyWith(color: c.textPrimary),
              ),
            ),
            const SizedBox(height: SvSpace.s8),
            Text(
              'Discover musical experiences, cultural celebrations and '
              'opportunities to connect through music.',
              style: SvType.body.copyWith(color: c.textSecondaryAa),
            ),
            const SizedBox(height: SvSpace.s16),
            SvEntrance(index: 0, child: _Banner()),
            const SizedBox(height: SvSpace.s12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: <Widget>[
                  for (final String f
                      in EventStitchContent.categories) ...<Widget>[
                    if (f != EventStitchContent.categories.first)
                      const SizedBox(width: SvSpace.s8),
                    _FilterChip(
                      label: f,
                      selected: f == _filter,
                      onTap: () => setState(() => _filter = f),
                    ),
                  ],
                ],
              ),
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
                    for (final EventStitch e in visible)
                      Padding(
                        padding: const EdgeInsets.only(bottom: SvSpace.s16),
                        child: EventConceptCard(
                          event: e,
                          detailBuilder: _detail,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const _StayConnected(),
            if (branches != null) ...<Widget>[
              const SizedBox(height: SvSpace.s16),
              Container(
                padding: const EdgeInsets.all(SvSpace.s16),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(SvRadius.x2l),
                  border: Border.all(color: c.divider),
                ),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  runSpacing: SvSpace.s12,
                  children: <Widget>[
                    Text(
                      'Find Your Learning Location',
                      style: SvType.h2.copyWith(color: c.textPrimary),
                    ),
                    SvPill(
                      label: 'Explore Our Branches',
                      style: SvPillStyle.outlined,
                      onPressed: branches,
                    ),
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

class _Banner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(SvRadius.x2l),
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: Image.asset(
              'assets/stitch/events_banner.jpg',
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
              SvSpace.s64 + SvSpace.s16,
              SvSpace.s16,
              SvSpace.s16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Celebrating the Joy of Music',
                  style: SvType.h1.copyWith(color: c.onBrand),
                ),
                const SizedBox(height: SvSpace.s8),
                Text(
                  'Explore the many ways music, learning and cultural '
                  'traditions come together.',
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

/// Stitch event card: photo, category, title, description, "Event
/// information to be announced" and "Explore →"; grows into its page.
class EventConceptCard extends StatelessWidget {
  const EventConceptCard({
    super.key,
    required this.event,
    required this.detailBuilder,
  });

  final EventStitch event;
  final Widget Function(BuildContext context, EventStitch event) detailBuilder;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final SvMotion m = SvMotion.of(context);
    return OpenContainer<void>(
      transitionDuration: m.reduced ? Duration.zero : m.slow,
      transitionType: ContainerTransitionType.fadeThrough,
      closedElevation: 0,
      openElevation: 0,
      closedColor: c.white,
      openColor: c.background,
      middleColor: c.background,
      closedShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(SvRadius.x2l),
        side: BorderSide(color: c.divider),
      ),
      tappable: false,
      openBuilder: (BuildContext ctx, VoidCallback _) =>
          detailBuilder(ctx, event),
      closedBuilder: (BuildContext _, VoidCallback open) => Semantics(
        button: true,
        label: '${event.title}. ${event.category}. Explore',
        excludeSemantics: true,
        child: SvPressScale(
          enabled: true,
          child: InkWell(
            onTap: () {
              SvHaptics.select();
              open();
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                AspectRatio(
                  aspectRatio: 2.1,
                  child: Image.asset(
                    event.image,
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(SvSpace.s16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      CategoryTag(event.category),
                      const SizedBox(height: SvSpace.s8),
                      Text(
                        event.title,
                        style: SvType.h2.copyWith(color: c.primary),
                      ),
                      const SizedBox(height: SvSpace.s4),
                      Text(
                        event.description,
                        style: SvType.caption.copyWith(
                          color: c.textSecondaryAa,
                        ),
                      ),
                      Divider(height: SvSpace.s24, color: c.divider),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              'Event information to be announced',
                              style: SvType.caption.copyWith(color: c.accent),
                            ),
                          ),
                          const SizedBox(width: SvSpace.s8),
                          Text(
                            'Explore',
                            style: SvType.label.copyWith(color: c.primary),
                          ),
                          const SizedBox(width: SvSpace.s4),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 16,
                            color: c.primary,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StayConnected extends StatelessWidget {
  const _StayConnected();

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Container(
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
              'Stay Connected with SaMaVeDa',
              style: SvType.h2.copyWith(color: c.onBrand),
            ),
          ),
          const SizedBox(height: SvSpace.s8),
          Text(
            'Contact the academy to enquire about upcoming musical '
            'experiences and announcements.',
            style: SvType.caption.copyWith(color: c.onBrand),
          ),
          const SizedBox(height: SvSpace.s16),
          SvPill(
            label: 'Call Academy',
            style: SvPillStyle.gold,
            icon: Icons.call_outlined,
            onPressed: () => callAcademy(context),
          ),
          const SizedBox(height: SvSpace.s8),
          Text(
            'Academy Contact: 9866513521',
            textAlign: TextAlign.center,
            style: SvType.caption.copyWith(color: c.onBrand),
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
      label: 'Show $label',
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
