import 'package:material_ui/material_ui.dart';

import '../../guest/data/figma_drafts.dart';
import '../../guest/screens/figma_draft_views.dart';

import '../../../core/content/pending.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/nav_row.dart';
import '../../../core/widgets/brand_backdrop.dart';
import '../../../core/widgets/detail_scaffold.dart';
import '../../../core/widgets/draft_content.dart';
import '../../../core/widgets/section_header.dart';
import '../../branches/data/branch_catalog.dart';
import '../../branches/domain/branch.dart';
import '../../branches/presentation/widgets/branch_list.dart';
import '../../courses/data/course_catalog.dart';
import '../../courses/domain/course.dart';
import '../../courses/presentation/widgets/course_carousel.dart';
import '../data/about_content.dart';

/// About SaMaVeDa (Figma `screen-about-academy`).
///
/// Client builds show only confirmed facts: the name, the three courses and
/// the five branches (as Figma's stat tiles, list and carousel). Story,
/// mission, other stats, awards and contact details are unverified Figma
/// copy shown only in content-review builds.
class AboutScreen extends StatelessWidget {
  const AboutScreen({
    super.key,
    required this.onBack,
    required this.onBookDemo,
    required this.onCourseSelected,
    required this.onBranchSelected,
    this.onOpenFaculty,
    this.onOpenEvents,
    this.onOpenCommunity,
    this.onTestimonials,
    this.onContact,
    this.onLegal,
  });

  final VoidCallback onBack;
  final VoidCallback onBookDemo;
  final ValueChanged<Course> onCourseSelected;
  final ValueChanged<Branch> onBranchSelected;

  /// Opens Our gurus; the row is hidden when not wired.
  final VoidCallback? onOpenFaculty;

  /// Public discovery rows; each hidden when not wired.
  final VoidCallback? onOpenEvents;
  final VoidCallback? onOpenCommunity;

  /// Original About & Info frames whose Figma Back returns to About (D74).
  final VoidCallback? onTestimonials;
  final VoidCallback? onContact;
  final VoidCallback? onLegal;

  static const String title = 'About SaMaVeDa';

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    Widget padded(Widget child) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.l),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSize.contentMaxWidth),
          child: SizedBox(width: double.infinity, child: child),
        ),
      ),
    );

    Widget draft<T>(Pending<T> field, Widget Function(T) build) {
      if (!DraftContent.visible(context, verified: field.verified)) {
        return const SizedBox.shrink();
      }
      return padded(
        Padding(
          padding: const EdgeInsets.only(top: AppSpace.xxl),
          child: DraftContent(
            verified: field.verified,
            child: build(field.value),
          ),
        ),
      );
    }

    return DetailScaffold(
      ctaLabel: 'Book a Free Demo Class',
      onCta: onBookDemo,
      slivers: <Widget>[
        SliverToBoxAdapter(
          child: DetailHero(
            // Figma building photo: content-review builds only.
            media: FigmaDraftViews.on(context) ? FigmaDrafts.aboutHero : null,
            backdrop: FigmaDraftViews.on(context)
                ? null
                : const BrandBackdrop(
                    seed: 7,
                    alignment: Alignment(0.9, -0.3),
                    mandalaScale: 1.5,
                  ),
            label: 'Academy',
            title: title,
            height: 220,
            backTooltip: 'Back',
            onBack: onBack,
          ),
        ),
        SliverList.list(
          children: <Widget>[
            const SizedBox(height: AppSpace.xxl),
            padded(
              Text(
                'SaMaVeDa Music Academy teaches Vocal, Violin and Keyboard '
                'across five branches.',
                style: text.bodyMedium?.copyWith(height: 22 / 14),
              ),
            ),
            const SizedBox(height: AppSpace.xl),
            padded(
              _Stats(
                stats: <(String, String)>[
                  ('${CourseCatalog.courses.length}', 'Courses'),
                  ('${BranchCatalog.branches.length}', 'Branches'),
                ],
              ),
            ),
            draft<String>(
              AboutContent.story,
              (String v) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const SectionHeader(title: 'Our Story'),
                  const SizedBox(height: AppSpace.s),
                  Text(v, style: text.bodyMedium),
                ],
              ),
            ),
            draft<String>(AboutContent.mission, (String v) => _Mission(v)),
            draft<List<(String, String)>>(
              AboutContent.stats,
              (List<(String, String)> v) => _Stats(stats: v),
            ),
            draft<List<String>>(
              AboutContent.awards,
              (List<String> v) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const SectionHeader(title: 'Awards & Recognition'),
                  for (final String a in v)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpace.s),
                      child: Text('★  $a', style: text.bodyMedium),
                    ),
                ],
              ),
            ),
            draft<String>(
              AboutContent.phone,
              (String v) => Text(
                'Contact (Figma): $v · ${AboutContent.email.value} · '
                '${AboutContent.officeHours.value}',
                style: text.bodySmall,
              ),
            ),
            const SizedBox(height: AppSpace.xxl),
            padded(const SectionHeader(title: 'What we teach')),
            const SizedBox(height: AppSpace.l),
            CourseCarousel(
              courses: CourseCatalog.courses,
              onCourseSelected: onCourseSelected,
            ),
            if (onOpenFaculty case final VoidCallback open) ...<Widget>[
              const SizedBox(height: AppSpace.l),
              padded(
                NavRow(
                  icon: Icons.school_outlined,
                  title: 'Our teachers',
                  subtitle: 'The teachers of Vocal, Violin and Keyboard',
                  onTap: open,
                ),
              ),
            ],
            if (onOpenEvents case final VoidCallback open)
              padded(
                NavRow(
                  icon: Icons.event_outlined,
                  title: 'Academy events',
                  subtitle: 'Concerts, workshops and festivals',
                  onTap: open,
                ),
              ),
            if (onOpenCommunity case final VoidCallback open)
              padded(
                NavRow(
                  icon: Icons.campaign_outlined,
                  title: 'Community news',
                  subtitle: 'Public news and recitals from the academy',
                  onTap: open,
                ),
              ),
            const SizedBox(height: AppSpace.xxl),
            padded(const SectionHeader(title: 'Our branches')),
            const SizedBox(height: AppSpace.m),
            padded(
              BranchList(
                branches: BranchCatalog.branches,
                onBranchSelected: onBranchSelected,
              ),
            ),
            const SizedBox(height: AppSpace.xxl),
            padded(const SectionHeader(title: 'More from the academy')),
            const SizedBox(height: AppSpace.m),
            for (final (IconData icon, String title, VoidCallback? go)
                in <(IconData, String, VoidCallback?)>[
                  (
                    Icons.format_quote_outlined,
                    'What Our Students Say',
                    onTestimonials,
                  ),
                  (Icons.call_outlined, 'Contact Us', onContact),
                  (Icons.gavel_outlined, 'Legal Information', onLegal),
                ])
              if (go != null)
                padded(NavRow(icon: icon, title: title, onTap: go)),
            const SizedBox(height: AppSpace.xxl),
          ],
        ),
      ],
    );
  }
}

/// Figma stat tiles: Cormorant value over a small grey label.
class _Stats extends StatelessWidget {
  const _Stats({required this.stats});

  final List<(String, String)> stats;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return Wrap(
      spacing: AppSpace.m,
      runSpacing: AppSpace.m,
      children: <Widget>[
        for (final (String value, String label) in stats)
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 140),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.xl,
                vertical: AppSpace.l,
              ),
              decoration: BoxDecoration(
                color: scheme.surfaceContainer,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: AppTokens.of(context).cardBorder),
              ),
              child: MergeSemantics(
                child: Column(
                  children: <Widget>[
                    Text(
                      value,
                      style: text.displaySmall?.copyWith(fontSize: 26),
                    ),
                    Text(
                      label,
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Figma mission quote card.
class _Mission extends StatelessWidget {
  const _Mission(this.quote);

  final String quote;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSpace.xl),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        children: <Widget>[
          Text(
            '"$quote"',
            textAlign: TextAlign.center,
            style: text.titleMedium?.copyWith(
              fontStyle: FontStyle.italic,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: AppSpace.s),
          Text(
            'OUR MISSION',
            style: text.labelSmall?.copyWith(color: AppTokens.of(context).link),
          ),
        ],
      ),
    );
  }
}
