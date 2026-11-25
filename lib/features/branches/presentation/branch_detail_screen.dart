import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/detail_scaffold.dart';
import '../../../core/widgets/draft_content.dart';
import '../../../core/widgets/replaceable_image.dart';
import '../../courses/data/course_catalog.dart';
import '../../courses/domain/course.dart';
import '../data/branch_catalog.dart';
import '../domain/branch.dart';

/// Branch detail (Figma `screen-branch-detail`, node 12652:21451).
///
/// Every build: hero (the branch's own photo slot), name, back and the
/// sticky "Book a Free Demo Class" CTA. Location, phone, hours and courses
/// are unverified Figma copy, shown only in review builds. The phone is not
/// dialable and "Open in Google Maps" stays disabled until the address is
/// verified.
class BranchDetailScreen extends StatelessWidget {
  const BranchDetailScreen({
    super.key,
    required this.branch,
    required this.onBack,
    required this.onBookDemo,
    required this.onCourseSelected,
  });

  static const String bookDemoLabel = 'Book a Free Demo Class';

  final Branch branch;
  final VoidCallback onBack;
  final VoidCallback onBookDemo;
  final ValueChanged<Course> onCourseSelected;

  @override
  Widget build(BuildContext context) {
    final BranchDraft? draft = branch.draft;
    return DetailScaffold(
      ctaLabel: bookDemoLabel,
      onCta: onBookDemo,
      slivers: <Widget>[
        // Figma `branch-hero`: 220 pt, title only.
        SliverToBoxAdapter(
          child: DetailHero(
            media: branch.image,
            title: branch.title,
            height: 220,
            backTooltip: 'Back to branches',
            onBack: onBack,
          ),
        ),
        if (draft != null)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.l,
              AppSpace.l,
              AppSpace.l,
              AppSpace.xxl,
            ),
            sliver: SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSize.contentMaxWidth,
                  ),
                  child: DraftContent(
                    child: _DraftBody(
                      draft: draft,
                      onCourseSelected: onCourseSelected,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _DraftBody extends StatelessWidget {
  const _DraftBody({required this.draft, required this.onCourseSelected});

  final BranchDraft draft;
  final ValueChanged<Course> onCourseSelected;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final String? phone = draft.phone;
    final String? hours = draft.weekdayHours;
    final String? sunday = draft.sundayNote;
    final List<Course> courses = <Course>[
      for (final String id in draft.coursesOffered)
        if (CourseCatalog.byId(id) case final Course c) c,
    ];
    Widget heading(String label) => Semantics(
      header: true,
      child: Text(label, style: text.titleLarge?.copyWith(fontSize: 20)),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        heading('Location & Details'),
        const SizedBox(height: AppSpace.s),
        Text(draft.fullAddress ?? draft.shortAddress, style: text.bodyMedium),
        if (phone != null) ...<Widget>[
          const SizedBox(height: AppSpace.s),
          Row(
            children: <Widget>[
              Icon(Icons.phone_outlined, size: 16, color: scheme.secondary),
              const SizedBox(width: AppSpace.s),
              Flexible(
                child: Text(
                  'Phone: $phone',
                  style: text.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: AppSpace.xl),
        // Figma `map-placeholder`: 130 pt illustrated map with a centred
        // pill (disabled until the address is verified).
        SizedBox(
          height: 130,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                const ReplaceableImage(media: BranchCatalog.mapIllustration),
                Center(
                  child: FilledButton(
                    onPressed: null,
                    style: FilledButton.styleFrom(
                      disabledBackgroundColor: scheme.primary.withValues(
                        alpha: 0.7,
                      ),
                      disabledForegroundColor: scheme.onPrimary,
                      textStyle: text.labelLarge,
                    ),
                    child: const Text('Open in Google Maps'),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (hours != null) ...<Widget>[
          const SizedBox(height: AppSpace.xl),
          heading('Academy Hours'),
          const SizedBox(height: AppSpace.s),
          Text(hours, style: text.bodyMedium),
          if (sunday != null) ...<Widget>[
            const SizedBox(height: AppSpace.s),
            Text(
              sunday,
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ],
        if (courses.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpace.xl),
          heading('Courses Offered Here'),
          const SizedBox(height: AppSpace.s),
          Wrap(
            spacing: AppSpace.s,
            runSpacing: AppSpace.s,
            children: <Widget>[
              for (final Course c in courses)
                ActionChip(
                  label: Text(c.name),
                  tooltip: 'Open ${c.name} course',
                  onPressed: () => onCourseSelected(c),
                  backgroundColor: scheme.surfaceContainer,
                  side: BorderSide.none,
                  shape: const StadiumBorder(),
                  labelStyle: text.labelMedium?.copyWith(color: scheme.primary),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
