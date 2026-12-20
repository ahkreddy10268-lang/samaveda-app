import 'package:animations/animations.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';
import '../data/course_catalog.dart';
import '../data/course_stitch.dart';
import '../domain/course.dart';

/// Course Directory — Google Stitch G22.
///
/// Search matches course names and descriptions; the chips filter by
/// Stitch category (All / Vocal / Instrumental). With [detailBuilder] a
/// card grows into its detail page (container transform) and shrinks back
/// on Back; without it the tap goes to [onCourseSelected].
class CoursesScreen extends StatefulWidget {
  const CoursesScreen({
    super.key,
    required this.onCourseSelected,
    this.detailBuilder,
    this.onBranchesSelected,
    this.onBookDemo,
    this.courses = CourseCatalog.courses,
  });

  final ValueChanged<Course> onCourseSelected;

  /// Builds the detail page opened from a card.
  final Widget Function(BuildContext context, Course course)? detailBuilder;

  /// "Find Classes Near You"; hidden when null.
  final VoidCallback? onBranchesSelected;

  /// "Begin Your Musical Journey"; hidden when null.
  final VoidCallback? onBookDemo;
  final List<Course> courses;

  @override
  State<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends State<CoursesScreen> {
  static const List<String> _filters = <String>['All', 'Vocal', 'Instrumental'];

  final TextEditingController _query = TextEditingController();
  String _filter = 'All';

  @override
  void initState() {
    super.initState();
    _query.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  List<Course> get _visible {
    final String q = _query.text.trim().toLowerCase();
    return <Course>[
      for (final Course c in widget.courses)
        if (CourseStitchContent.of(c.id) case final CourseStitch s
            when (_filter == 'All' || s.category == _filter) &&
                (q.isEmpty ||
                    c.name.toLowerCase().contains(q) ||
                    s.blurb.toLowerCase().contains(q)))
          c,
    ];
  }

  void _reset() => setState(() {
    _query.clear();
    _filter = 'All';
  });

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final List<Course> visible = _visible;
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        SvSpace.screen,
        SvSpace.s24,
        SvSpace.screen,
        SvSpace.s48 + SvSpace.s64,
      ),
      children: <Widget>[
        SvEntrance(
          index: 0,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Semantics(
                header: true,
                child: Text(
                  'Explore Our Courses',
                  style: SvType.h1.copyWith(color: c.textPrimary),
                ),
              ),
              const SizedBox(height: SvSpace.s8),
              Text(
                'Discover musical learning opportunities and find a path '
                'that inspires you.',
                style: SvType.body.copyWith(color: c.textSecondaryAa),
              ),
            ],
          ),
        ),
        const SizedBox(height: SvSpace.s16),
        _SearchField(controller: _query),
        const SizedBox(height: SvSpace.s8),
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
        // Cards cross-fade as the filter or search changes.
        AnimatedSize(
          duration: SvMotion.of(context).medium,
          curve: SvMotion.emphasized,
          alignment: Alignment.topCenter,
          child: AnimatedSwitcher(
            duration: SvMotion.of(context).normal,
            child: visible.isEmpty
                ? _NoResults(
                    key: const ValueKey<String>('none'),
                    onReset: _reset,
                  )
                : Column(
                    key: ValueKey<String>(
                      visible.map((Course v) => v.id).join(),
                    ),
                    children: <Widget>[
                      for (final Course course in visible)
                        Padding(
                          padding: const EdgeInsets.only(bottom: SvSpace.s16),
                          child: CourseListCard(
                            course: course,
                            onTap: () => widget.onCourseSelected(course),
                            detailBuilder: widget.detailBuilder,
                          ),
                        ),
                    ],
                  ),
          ),
        ),
        if (widget.onBranchesSelected case final VoidCallback open) ...<Widget>[
          const SizedBox(height: SvSpace.s8),
          _NearYou(onTap: open),
        ],
        if (widget.onBookDemo case final VoidCallback book) ...<Widget>[
          const SizedBox(height: SvSpace.s16),
          BeginJourneyCard(
            body: 'Interested in learning with SaMaVeDa? Request a free demo.',
            note:
                'Submitting a request does not confirm a visit. The academy '
                'will review your request and respond.',
            onRequest: book,
          ),
        ],
      ],
    );
  }
}

/// Stitch course card: photo, serif name with category tag, description,
/// "View Details →". Grows into the detail page when [detailBuilder] is set.
class CourseListCard extends StatelessWidget {
  const CourseListCard({
    super.key,
    required this.course,
    required this.onTap,
    this.detailBuilder,
  });

  final Course course;
  final VoidCallback onTap;
  final Widget Function(BuildContext context, Course course)? detailBuilder;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final SvMotion m = SvMotion.of(context);
    final CourseStitch? s = CourseStitchContent.of(course.id);
    final ShapeBorder shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(SvRadius.x2l),
      side: BorderSide(color: c.divider),
    );
    Widget card(VoidCallback open) => Semantics(
      button: true,
      label: '${course.name}. View Details',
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
              if (s != null)
                AspectRatio(
                  aspectRatio: 2,
                  child: Image.asset(
                    s.image,
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(SvSpace.s16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            course.name,
                            style: SvType.h2.copyWith(color: c.textPrimary),
                          ),
                        ),
                        if (s != null) CategoryTag(s.category),
                      ],
                    ),
                    if (s != null) ...<Widget>[
                      const SizedBox(height: SvSpace.s8),
                      Text(
                        s.blurb,
                        style: SvType.caption.copyWith(
                          color: c.textSecondaryAa,
                        ),
                      ),
                    ],
                    Divider(height: SvSpace.s24, color: c.divider),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            'View Details',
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
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    final Widget Function(BuildContext, Course)? builder = detailBuilder;
    if (builder == null) {
      return Material(
        color: c.white,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: card(onTap),
      );
    }
    return OpenContainer<void>(
      transitionDuration: m.reduced ? Duration.zero : m.slow,
      transitionType: ContainerTransitionType.fadeThrough,
      closedElevation: 0,
      openElevation: 0,
      closedColor: c.white,
      openColor: c.background,
      middleColor: c.background,
      closedShape: shape,
      tappable: false,
      closedBuilder: (BuildContext _, VoidCallback open) => card(open),
      openBuilder: (BuildContext ctx, VoidCallback _) => builder(ctx, course),
    );
  }
}

/// Small gold-cream category tag ("Vocal", "Instrumental").
class CategoryTag extends StatelessWidget {
  const CategoryTag(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: SvSpace.s8,
        vertical: SvSpace.s4,
      ),
      decoration: ShapeDecoration(
        color: c.iconTile,
        shape: const StadiumBorder(),
      ),
      child: Text(label, style: SvType.caption.copyWith(color: c.accent)),
    );
  }
}

/// Stitch maroon "Begin Your Musical Journey" card with the gold CTA.
class BeginJourneyCard extends StatelessWidget {
  const BeginJourneyCard({
    super.key,
    required this.body,
    required this.note,
    required this.onRequest,
    this.label = 'Request a Free Demo',
    this.title = 'Begin Your Musical Journey',
  });

  final String body;
  final String note;
  final String label;
  final String title;
  final VoidCallback onRequest;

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
            child: Text(title, style: SvType.h2.copyWith(color: c.onBrand)),
          ),
          const SizedBox(height: SvSpace.s8),
          Text(body, style: SvType.caption.copyWith(color: c.onBrand)),
          const SizedBox(height: SvSpace.s16),
          SvPill(
            label: label,
            style: SvPillStyle.gold,
            trailingIcon: Icons.arrow_forward_rounded,
            onPressed: onRequest,
          ),
          const SizedBox(height: SvSpace.s12),
          Text(note, style: SvType.caption.copyWith(color: c.onBrand)),
        ],
      ),
    );
  }
}

class _NearYou extends StatelessWidget {
  const _NearYou({required this.onTap});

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
                      'Find Classes Near You',
                      style: SvType.h2.copyWith(color: c.textPrimary),
                    ),
                    const SizedBox(height: SvSpace.s4),
                    Text(
                      'Explore the SaMaVeDa locations and weekly class '
                      'timings.',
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

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final OutlineInputBorder border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(SvRadius.full),
      borderSide: BorderSide(color: c.divider),
    );
    return TextField(
      controller: controller,
      textInputAction: TextInputAction.search,
      style: SvType.body.copyWith(color: c.textPrimary),
      decoration: InputDecoration(
        hintText: 'Search courses',
        hintStyle: SvType.body.copyWith(color: c.textSecondaryAa),
        filled: true,
        fillColor: c.white,
        prefixIcon: Icon(Icons.search_rounded, color: c.textSecondaryAa),
        suffixIcon: controller.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Clear search',
                icon: Icon(Icons.close_rounded, color: c.textPrimary),
                onPressed: controller.clear,
              ),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: BorderSide(color: c.primary, width: 1.5),
        ),
      ),
    );
  }
}

/// Stitch filter pill; colour slides between states.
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
      label: 'Show $label courses',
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

class _NoResults extends StatelessWidget {
  const _NoResults({super.key, required this.onReset});

  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: SvSpace.s32),
      child: Column(
        children: <Widget>[
          Text(
            'No matching courses found.',
            textAlign: TextAlign.center,
            style: SvType.title.copyWith(color: c.textPrimary),
          ),
          const SizedBox(height: SvSpace.s4),
          Text(
            'Try a different search or explore another category.',
            textAlign: TextAlign.center,
            style: SvType.caption.copyWith(color: c.textSecondaryAa),
          ),
          const SizedBox(height: SvSpace.s12),
          SvTextAction(label: 'Reset Search', onPressed: onReset),
        ],
      ),
    );
  }
}
