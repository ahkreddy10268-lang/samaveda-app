import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/brand_button.dart';
import '../../../core/widgets/draft_content.dart';
import '../../../core/widgets/pill_button.dart';
import '../../../core/widgets/replaceable_image.dart';
import '../../branches/data/branch_catalog.dart';
import '../data/course_catalog.dart';
import '../domain/course.dart';

/// Course Directory (Figma `screen-courses-listing`, node 12652:20822), with
/// the `screen-search-no-results` state (node 12652:20982).
///
/// Courses are bundled, so there is no loading or network-error state.
class CoursesScreen extends StatefulWidget {
  const CoursesScreen({
    super.key,
    required this.onCourseSelected,
    this.onBranchesSelected,
    this.onBookDemo,
    this.courses = CourseCatalog.courses,
  });

  /// "Not sure which course?" card at the end; hidden when null.
  final VoidCallback? onBookDemo;

  final ValueChanged<Course> onCourseSelected;

  /// Opens Our Branches; the entry card is hidden when null.
  final VoidCallback? onBranchesSelected;
  final List<Course> courses;

  @override
  State<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends State<CoursesScreen> {
  final TextEditingController _query = TextEditingController();

  /// Selected filter chip; null is "All".
  String? _filterId;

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
        if ((_filterId == null || c.id == _filterId) &&
            (q.isEmpty || c.name.toLowerCase().contains(q)))
          c,
    ];
  }

  void _browseAll() => setState(() {
    _query.clear();
    _filterId = null;
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final List<Course> visible = _visible;
    return CustomScrollView(
      slivers: <Widget>[
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.l,
            AppSpace.l,
            AppSpace.l,
            SvSpace.s0,
          ),
          sliver: SliverList.list(
            children: <Widget>[
              Semantics(
                header: true,
                child: Text(
                  'Course Directory',
                  style: Theme.of(context).textTheme.displaySmall
                      ?.copyWith(color: scheme.primary, height: null),
                ),
              ),
              const SizedBox(height: AppSpace.xs),
              Text(
                'Vocal, Violin and Keyboard.',
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: AppSpace.l),
              _SearchField(controller: _query),
              const SizedBox(height: AppSpace.s),
              _FilterChips(
                courses: widget.courses,
                selectedId: _filterId,
                onSelected: (String? id) => setState(() => _filterId = id),
              ),
            ],
          ),
        ),
        if (visible.isEmpty)
          SliverToBoxAdapter(
            child: _NoResults(
              query: _query.text.trim(),
              onBrowseAll: _browseAll,
              popular: <String>[for (final Course c in widget.courses) c.name],
              onSearch: (String q) => setState(() {
                _query.text = q;
                _filterId = null;
              }),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.l,
              AppSpace.s,
              AppSpace.l,
              AppSpace.xl,
            ),
            sliver: SliverList.separated(
              itemCount: visible.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpace.xl),
              itemBuilder: (BuildContext context, int i) => Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSize.contentMaxWidth,
                  ),
                  child: CourseListCard(
                    course: visible[i],
                    onTap: () => widget.onCourseSelected(visible[i]),
                  ),
                ),
              ),
            ),
          ),
        if (widget.onBranchesSelected case final VoidCallback open
            when visible.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.l,
              SvSpace.s0,
              AppSpace.l,
              AppSpace.xxl,
            ),
            sliver: SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSize.contentMaxWidth,
                  ),
                  child: _BranchesEntry(onTap: open),
                ),
              ),
            ),
          ),
        if (widget.onBookDemo case final VoidCallback book)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.l,
              SvSpace.s0,
              AppSpace.l,
              AppSpace.xxl,
            ),
            sliver: SliverToBoxAdapter(child: _NotSure(onBookDemo: book)),
          ),
      ],
    );
  }
}

/// PROPOSED (not in Figma): entry to Our Branches. Figma places the branch
/// listing under the Courses tab but gives it no entry point. Built from the
/// Guest Home feature-row pattern: 40 pt disc icon, title, confirmed names.
class _BranchesEntry extends StatelessWidget {
  const _BranchesEntry({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: 'Our five branches',
      excludeSemantics: true,
      child: Material(
        color: scheme.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: AppTokens.of(context).cardBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.xl),
            child: Row(
              children: <Widget>[
                Container(
                  width: AppSize.featureDisc,
                  height: AppSize.featureDisc,
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.location_on_outlined,
                    size: AppSize.featureIcon + 2,
                    color: AppTokens.of(context).iconOnBrand,
                  ),
                ),
                const SizedBox(width: AppSpace.l),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Our five branches',
                        style: text.titleLarge?.copyWith(fontSize: 20),
                      ),
                      const SizedBox(height: AppSpace.xs),
                      Text(
                        [for (final b in BranchCatalog.branches) b.name]
                            .join(' · '),
                        style: text.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpace.s),
                Icon(Icons.chevron_right_rounded, color: scheme.primary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Figma `Search` primitive: white pill, grey border, trailing search icon.
class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final OutlineInputBorder border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.xl),
      borderSide: BorderSide(color: scheme.outline),
    );
    return TextField(
      controller: controller,
      textInputAction: TextInputAction.search,
      style: Theme.of(context).textTheme.bodyMedium,
      decoration: InputDecoration(
        // Figma: "Search ragas, instruments, gurus..." — narrowed to what
        // the search can actually match (course names).
        hintText: 'Search courses',
        hintStyle: Theme.of(context).textTheme.bodyMedium
            ?.copyWith(color: scheme.onSurfaceVariant),
        filled: true,
        fillColor: Colors.white,
        isDense: true,
        constraints: const BoxConstraints(minHeight: 48),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpace.l,
          vertical: AppSpace.m,
        ),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: BorderSide(color: scheme.primary),
        ),
        suffixIcon: controller.text.isEmpty
            ? Icon(Icons.search_rounded, color: scheme.onSurface)
            : IconButton(
                tooltip: 'Clear search',
                icon: Icon(Icons.cancel_outlined, color: scheme.onSurface),
                onPressed: controller.clear,
              ),
      ),
    );
  }
}

/// All / Vocal / Violin / Keyboard. Chips are 32 pt as designed inside a
/// 48 dp tap row.
class _FilterChips extends StatelessWidget {
  const _FilterChips({
    required this.courses,
    required this.selectedId,
    required this.onSelected,
  });

  final List<Course> courses;
  final String? selectedId;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    Widget chip(String label, String? id) {
      final ColorScheme scheme = Theme.of(context).colorScheme;
      final bool selected = id == selectedId;
      return Semantics(
        button: true,
        selected: selected,
        label: 'Show $label courses',
        excludeSemantics: true,
        child: InkWell(
          onTap: () => onSelected(id),
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Center(
              widthFactor: 1,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.l,
                  vertical: AppSpace.s,
                ),
                decoration: BoxDecoration(
                  color: selected ? scheme.primary : scheme.surfaceContainer,
                  border: Border.all(
                    color: selected ? scheme.primary : Colors.white,
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: selected ? scheme.onPrimary : scheme.primary,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: <Widget>[
          chip('All', null),
          for (final Course c in courses) ...<Widget>[
            const SizedBox(width: AppSpace.s),
            chip(c.name, c.id),
          ],
        ],
      ),
    );
  }
}

/// Figma course `card`: 160 pt image, then label row, title and "Explore".
class CourseListCard extends StatelessWidget {
  const CourseListCard({super.key, required this.course, required this.onTap});

  final Course course;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final AppTokens tokens = AppTokens.of(context);
    final CourseDraft? draft = course.draft;
    return Semantics(
      button: true,
      label: '${course.name} course',
      child: Material(
        color: scheme.surfaceContainer,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: tokens.cardBorder),
        ),
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SizedBox(
                height: 160,
                child: ReplaceableImage(media: course.cardImage),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpace.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    ExcludeSemantics(
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: scheme.secondary,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: AppSpace.s),
                          Text(
                            course.name.toUpperCase(),
                            style: text.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              letterSpacing: 0,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpace.xs),
                    Text(
                      course.name,
                      style: text.titleLarge?.copyWith(fontSize: 20),
                    ),
                    if (draft != null &&
                        DraftContent.visible(
                          context,
                          verified: draft.verified,
                        )) ...<Widget>[
                      const SizedBox(height: AppSpace.m),
                      DraftContent(
                        verified: draft.verified,
                        child: _CardDraft(draft: draft),
                      ),
                    ],
                    const SizedBox(height: AppSpace.m),
                    Align(
                      alignment: Alignment.centerRight,
                      child: ExcludeSemantics(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              'Explore',
                              style: text.labelLarge?.copyWith(
                                color: scheme.primary,
                              ),
                            ),
                            const SizedBox(width: AppSpace.xs),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 16,
                              color: scheme.primary,
                            ),
                          ],
                        ),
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
  }
}

/// Figma level badge, marketing title, summary and duration.
class _CardDraft extends StatelessWidget {
  const _CardDraft({required this.draft});

  final CourseDraft draft;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.s,
            vertical: AppSpace.xs,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppRadius.xs),
          ),
          child: Text(
            draft.level,
            style: text.labelSmall?.copyWith(
              color: scheme.primary,
              fontWeight: FontWeight.w700,
              letterSpacing: 0,
            ),
          ),
        ),
        const SizedBox(height: AppSpace.xs),
        Text(draft.title, style: text.titleLarge?.copyWith(fontSize: 20)),
        const SizedBox(height: AppSpace.m),
        Text(draft.summary, style: text.bodySmall),
        const SizedBox(height: AppSpace.m),
        Text(
          draft.duration,
          style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

/// Figma `empty-state-container`. "Popular Searches" lists the approved
/// courses only (the Figma suggestions include Veena, which is not taught).
class _NoResults extends StatelessWidget {
  const _NoResults({
    required this.query,
    required this.onBrowseAll,
    required this.popular,
    required this.onSearch,
  });

  final String query;
  final VoidCallback onBrowseAll;
  final List<String> popular;
  final ValueChanged<String> onSearch;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final TextStyle? body = text.bodyMedium?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.xxl,
        vertical: AppSpace.x4l,
      ),
      child: Column(
        children: <Widget>[
          Container(
            width: 100,
            height: 100,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: scheme.surfaceContainer,
              borderRadius: BorderRadius.circular(32),
            ),
            child: SvgPicture.asset(
              'assets/icons/empty_music.svg',
              width: 44,
              height: 44,
              excludeFromSemantics: true,
            ),
          ),
          const SizedBox(height: 28),
          Semantics(
            header: true,
            liveRegion: true,
            child: Text(
              'No Courses Found',
              textAlign: TextAlign.center,
              style: text.displaySmall?.copyWith(
                color: scheme.primary,
                height: null,
              ),
            ),
          ),
          const SizedBox(height: AppSpace.m),
          Text.rich(
            TextSpan(
              style: body,
              children: <InlineSpan>[
                const TextSpan(text: "We couldn't find courses matching "),
                TextSpan(
                  text: '"$query"',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: scheme.primary,
                  ),
                ),
                const TextSpan(
                  text:
                      '. Try a different search term or browse our course '
                      'categories.',
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 28),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpace.l),
            decoration: BoxDecoration(
              color: scheme.surfaceContainer,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Column(
              children: <Widget>[
                Text(
                  'POPULAR SEARCHES',
                  style: text.labelSmall?.copyWith(
                    color: AppTokens.of(context).link,
                    letterSpacing: 1,
                  ),
                ),
                Wrap(
                  alignment: WrapAlignment.center,
                  children: <Widget>[
                    for (final String q in popular)
                      TextButton(
                        onPressed: () => onSearch(q),
                        style: TextButton.styleFrom(
                          foregroundColor: scheme.primary,
                          minimumSize: const Size(48, 48),
                          textStyle: text.labelLarge?.copyWith(
                            decoration: TextDecoration.underline,
                          ),
                        ),
                        child: Text(q),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.xl),
          PillButton.outlined(
            label: 'Browse All Courses',
            onPressed: onBrowseAll,
          ),
        ],
      ),
    );
  }
}

/// Canonical Figma "Not sure which course?" closing card: maroon, gold CTA.
class _NotSure extends StatelessWidget {
  const _NotSure({required this.onBookDemo});

  final VoidCallback onBookDemo;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final AppTokens tokens = AppTokens.of(context);
    return Container(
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
              'Not sure which course?',
              style: text.titleLarge?.copyWith(color: tokens.onHero),
            ),
          ),
          const SizedBox(height: AppSpace.xs),
          Text(
            'Hear a class first. The demo class is free.',
            style: text.bodyMedium?.copyWith(color: tokens.onHero),
          ),
          const SizedBox(height: AppSpace.l),
          BrandButton(label: 'Book a Free Demo Class', onPressed: onBookDemo),
        ],
      ),
    );
  }
}
