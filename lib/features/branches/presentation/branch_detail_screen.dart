import 'package:material_ui/material_ui.dart';

import '../../../core/content/pending.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/brand_backdrop.dart';
import '../../../core/widgets/detail_scaffold.dart';
import '../../../core/widgets/draft_content.dart';
import '../../../core/widgets/section_header.dart';
import '../../courses/data/course_catalog.dart';
import '../../courses/domain/course.dart';
import '../../courses/presentation/widgets/course_carousel.dart';
import '../data/branch_catalog.dart';
import '../domain/branch.dart';
import 'widgets/branch_list.dart';

/// Branch detail (Figma `screen-branch-detail`, node 12652:21451).
///
/// Always shown: hero, academy courses, the other branches and the sticky
/// "Book a Free Demo Class". Address, phone, hours and the courses taught at
/// this branch appear once their [Pending] flag is verified; until then only
/// content-review builds show them, inside a Draft frame. Google Maps is not
/// linked until an address is verified.
class BranchDetailScreen extends StatelessWidget {
  const BranchDetailScreen({
    super.key,
    required this.branch,
    required this.onBack,
    required this.onBookDemo,
    required this.onCourseSelected,
    required this.onBranchSelected,
  });

  static const String bookDemoLabel = 'Book a Free Demo Class';

  final Branch branch;
  final VoidCallback onBack;
  final VoidCallback onBookDemo;
  final ValueChanged<Course> onCourseSelected;
  final ValueChanged<Branch> onBranchSelected;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Pending<List<String>>? offered = branch.coursesOffered;
    final bool branchCourses = offered != null && offered.verified;
    final List<Course> courses = branchCourses
        ? <Course>[
            for (final String id in offered.value) ?CourseCatalog.byId(id),
          ]
        : CourseCatalog.courses;
    final List<Branch> others = <Branch>[
      for (final Branch b in BranchCatalog.branches)
        if (b.id != branch.id) b,
    ];

    Widget padded(Widget child) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.l),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSize.contentMaxWidth),
          // Full width so headings and rows start at the left margin.
          child: SizedBox(width: double.infinity, child: child),
        ),
      ),
    );

    return DetailScaffold(
      ctaLabel: bookDemoLabel,
      onCta: onBookDemo,
      slivers: <Widget>[
        // Figma `branch-hero`: 220 pt. Brand backdrop until a real photo is
        // approved.
        SliverToBoxAdapter(
          child: DetailHero(
            media: branch.photo,
            backdrop: branch.photo == null
                ? BrandBackdrop(
                    seed: BranchCatalog.indexOf(branch),
                    alignment: const Alignment(0.9, -0.3),
                    mandalaScale: 1.5,
                  )
                : null,
            label: 'Branch',
            title: branch.title,
            height: 220,
            backTooltip: 'Back',
            onBack: onBack,
          ),
        ),
        SliverList.list(
          children: <Widget>[
            _VisitDetails(branch: branch, padded: padded),
            const SizedBox(height: AppSpace.xxl),
            padded(
              SectionHeader(
                title: branchCourses
                    ? 'Courses at ${branch.name}'
                    : 'Explore our courses',
              ),
            ),
            if (!branchCourses) ...<Widget>[
              const SizedBox(height: AppSpace.xs),
              padded(
                Text(
                  'Courses offered across SaMaVeDa Music Academy.',
                  style: text.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
            const SizedBox(height: AppSpace.l),
            CourseCarousel(
              courses: courses,
              onCourseSelected: onCourseSelected,
            ),
            if (offered != null && !offered.verified)
              padded(
                Padding(
                  padding: const EdgeInsets.only(top: AppSpace.l),
                  child: _OfferedDraft(ids: offered.value),
                ),
              ),
            const SizedBox(height: AppSpace.x3l),
            padded(const SectionHeader(title: 'Other branches')),
            const SizedBox(height: AppSpace.m),
            padded(
              BranchList(branches: others, onBranchSelected: onBranchSelected),
            ),
            const SizedBox(height: AppSpace.xxl),
          ],
        ),
      ],
    );
  }
}

/// Location, phone and hours — each shown only when verified (or framed as
/// Draft in content-review builds). Collapses entirely when none apply.
class _VisitDetails extends StatelessWidget {
  const _VisitDetails({required this.branch, required this.padded});

  final Branch branch;
  final Widget Function(Widget) padded;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final List<Widget> rows = <Widget>[];

    void add(Pending<String>? field, Widget Function(String) build) {
      if (field == null) return;
      if (!DraftContent.visible(context, verified: field.verified)) return;
      rows.add(
        Padding(
          padding: const EdgeInsets.only(top: AppSpace.s),
          child: DraftContent(
            verified: field.verified,
            child: build(field.value),
          ),
        ),
      );
    }

    add(
      branch.fullAddress ?? branch.shortAddress,
      (String v) => _IconLine(icon: Icons.location_on_outlined, text: v),
    );
    add(
      branch.phone,
      (String v) => _IconLine(icon: Icons.phone_outlined, text: v),
    );
    add(
      branch.weekdayHours,
      (String v) => _IconLine(icon: Icons.schedule_outlined, text: v),
    );
    add(
      branch.sundayNote,
      (String v) => Text(
        v,
        style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
      ),
    );

    if (rows.isEmpty) return const SizedBox(height: AppSpace.s);
    return padded(
      Padding(
        padding: const EdgeInsets.only(top: AppSpace.xxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const SectionHeader(title: 'Visit the branch'),
            ...rows,
          ],
        ),
      ),
    );
  }
}

class _IconLine extends StatelessWidget {
  const _IconLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: 18, color: Theme.of(context).colorScheme.secondary),
        const SizedBox(width: AppSpace.s),
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
        ),
      ],
    );
  }
}

/// Review builds only: Figma's per-branch course list, awaiting
/// verification.
class _OfferedDraft extends StatelessWidget {
  const _OfferedDraft({required this.ids});

  final List<String> ids;

  @override
  Widget build(BuildContext context) {
    final String names = <String>[
      for (final String id in ids) ?CourseCatalog.byId(id)?.name,
    ].join(', ');
    return DraftContent(
      child: Text(
        'Courses taught at this branch: $names',
        style: Theme.of(context).textTheme.bodySmall,
      ),
    );
  }
}
