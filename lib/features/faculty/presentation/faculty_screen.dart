import 'package:animations/animations.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';
import '../../branches/presentation/branches_screen.dart';
import '../../courses/presentation/courses_screen.dart';
import '../data/guru_stitch.dart';
import 'guru_profile_screen.dart';

/// Meet Our Gurus — Google Stitch G26: search, discipline chips and one
/// card per guru. A card grows into the G27 profile (container transform).
/// Profiles are Stitch's illustrative ones, with monogram portraits.
class FacultyScreen extends StatefulWidget {
  const FacultyScreen({
    super.key,
    required this.onBack,
    required this.onBookDemo,
    required this.onExploreCourses,
    this.onFindBranch,
    this.onCourseSelected,
  });

  static const String title = 'Meet Our Gurus';

  final VoidCallback onBack;
  final VoidCallback onBookDemo;
  final VoidCallback onExploreCourses;

  /// Kept for callers; Stitch G26 has no branch link.
  final VoidCallback? onFindBranch;

  /// Opens a course from a profile's "Related Learning Offering".
  final ValueChanged<String>? onCourseSelected;

  @override
  State<FacultyScreen> createState() => _FacultyScreenState();
}

class _FacultyScreenState extends State<FacultyScreen> {
  static const List<String> _filters = <String>[
    'All',
    'Vocal',
    'Violin',
    'Keyboard',
  ];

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

  List<GuruStitch> get _visible {
    final String q = _query.text.trim().toLowerCase();
    return <GuruStitch>[
      for (final GuruStitch g in GuruStitchContent.all)
        if ((_filter == 'All' || g.focus == _filter) &&
            (q.isEmpty ||
                g.name.toLowerCase().contains(q) ||
                g.focus.toLowerCase().contains(q)))
          g,
    ];
  }

  void _reset() => setState(() {
    _query.clear();
    _filter = 'All';
  });

  Widget _profile(BuildContext ctx, GuruStitch g) => GuruProfileScreen(
    initial: g,
    onBack: () => Navigator.of(ctx).maybePop(),
    onBookDemo: widget.onBookDemo,
    onExploreCourses: () {
      Navigator.of(ctx).maybePop();
      widget.onExploreCourses();
    },
    onCourseSelected: widget.onCourseSelected,
  );

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final List<GuruStitch> visible = _visible;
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
            SvEntrance(
              index: 0,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Semantics(
                    header: true,
                    child: Text(
                      FacultyScreen.title,
                      style: SvType.h1.copyWith(color: c.textPrimary),
                    ),
                  ),
                  const SizedBox(height: SvSpace.s8),
                  Text(
                    'Discover the musical guidance and learning approaches '
                    'that can inspire your journey.',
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
                          visible.map((GuruStitch g) => g.id).join(),
                        ),
                        children: <Widget>[
                          for (final GuruStitch g in visible)
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: SvSpace.s16,
                              ),
                              child: GuruCard(
                                guru: g,
                                profileBuilder: _profile,
                              ),
                            ),
                        ],
                      ),
              ),
            ),
            _ExploreCard(onTap: widget.onExploreCourses),
          ],
        ),
      ),
    );
  }
}

/// Monogram portrait: maroon field, gold serif initials. Stands in for a
/// photo until the academy approves one.
class GuruMonogram extends StatelessWidget {
  const GuruMonogram({super.key, required this.guru, required this.style});

  final GuruStitch guru;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return ColoredBox(
      color: c.brandFill,
      child: Center(
        child: ExcludeSemantics(
          child: Text(
            GuruStitchContent.initials(guru),
            style: style.copyWith(color: c.accentOnBrand, letterSpacing: 2),
          ),
        ),
      ),
    );
  }
}

/// Stitch guru card: gold-ringed monogram, name, focus tag, blurb and
/// "View Profile →"; grows into the profile.
class GuruCard extends StatelessWidget {
  const GuruCard({super.key, required this.guru, required this.profileBuilder});

  final GuruStitch guru;
  final Widget Function(BuildContext context, GuruStitch guru) profileBuilder;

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
          profileBuilder(ctx, guru),
      closedBuilder: (BuildContext _, VoidCallback open) => Semantics(
        button: true,
        label: '${guru.name}, ${guru.focus}. View Profile',
        excludeSemantics: true,
        child: SvPressScale(
          enabled: true,
          child: InkWell(
            onTap: () {
              SvHaptics.select();
              open();
            },
            child: Padding(
              padding: const EdgeInsets.all(SvSpace.s16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Container(
                        width: 64,
                        height: 64,
                        padding: const EdgeInsets.all(SvSpace.s4 / 2),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: c.accentOnBrand, width: 2),
                        ),
                        child: ClipOval(
                          child: GuruMonogram(guru: guru, style: SvType.h2),
                        ),
                      ),
                      const SizedBox(width: SvSpace.s16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              guru.name,
                              style: SvType.h2.copyWith(color: c.textPrimary),
                            ),
                            const SizedBox(height: SvSpace.s4),
                            CategoryTag(guru.focus),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: SvSpace.s12),
                  Text(
                    guru.blurb,
                    style: SvType.caption.copyWith(color: c.textSecondaryAa),
                  ),
                  Divider(height: SvSpace.s24, color: c.divider),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            'View Profile',
                            style: SvType.label.copyWith(color: c.primary),
                          ),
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
          ),
        ),
      ),
    );
  }
}

class _ExploreCard extends StatelessWidget {
  const _ExploreCard({required this.onTap});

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
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        runSpacing: SvSpace.s12,
        children: <Widget>[
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                'Explore Learning Opportunities',
                style: SvType.title.copyWith(color: c.textPrimary),
              ),
              const SizedBox(height: SvSpace.s4),
              Text(
                'Browse academy course paths.',
                style: SvType.caption.copyWith(color: c.textSecondaryAa),
              ),
            ],
          ),
          SvPill(label: 'Explore Courses', onPressed: onTap),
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
        hintText: 'Search Gurus',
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
      label: 'Show $label gurus',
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
            'No matching Gurus found.',
            textAlign: TextAlign.center,
            style: SvType.title.copyWith(color: c.textPrimary),
          ),
          const SizedBox(height: SvSpace.s4),
          Text(
            'Try another search or explore the available profiles.',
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
