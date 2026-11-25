import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/draft_content.dart';
import '../../../core/widgets/detail_scaffold.dart';
import '../domain/course.dart';

/// Course detail (Figma `screen-course-detail`, `-violin`, `-keyboard`).
///
/// Approved in every build: hero image slot, course name, back, and the
/// sticky "Book a Free Demo Class" CTA. Overview, outcomes, structure and
/// class facts are unverified Figma copy, shown only in review builds inside
/// a [DraftContent] frame.
class CourseDetailScreen extends StatelessWidget {
  const CourseDetailScreen({
    super.key,
    required this.course,
    required this.onBack,
    required this.onBookDemo,
  });

  static const String bookDemoLabel = 'Book a Free Demo Class';

  final Course course;
  final VoidCallback onBack;
  final VoidCallback onBookDemo;

  @override
  Widget build(BuildContext context) {
    final CourseDraft? draft = course.draft;
    return DetailScaffold(
      ctaLabel: bookDemoLabel,
      onCta: onBookDemo,
      slivers: <Widget>[
        // Figma `course-hero`: 260 pt, gold course label.
        SliverToBoxAdapter(
          child: DetailHero(
            media: course.heroImage,
            title: course.name,
            label: course.name,
            height: 260,
            backTooltip: 'Back',
            onBack: onBack,
          ),
        ),
        if (draft != null)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.l,
              AppSpace.xxl,
              AppSpace.l,
              AppSpace.x3l,
            ),
            sliver: SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSize.contentMaxWidth,
                  ),
                  child: DraftContent(child: _DraftBody(draft: draft)),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Overview, Learning Outcomes, Course Structure and the three facts.
class _DraftBody extends StatelessWidget {
  const _DraftBody({required this.draft});

  final CourseDraft draft;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final AppTokens tokens = AppTokens.of(context);
    Widget heading(String label, {double size = 20}) => Semantics(
      header: true,
      child: Text(label, style: text.titleLarge?.copyWith(fontSize: size)),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        heading('Overview', size: 22),
        const SizedBox(height: AppSpace.s),
        Text(draft.overview, style: text.bodyMedium?.copyWith(height: 22 / 14)),
        const SizedBox(height: AppSpace.x3l),
        heading('Learning Outcomes'),
        const SizedBox(height: AppSpace.m),
        for (final String outcome in draft.outcomes)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.m),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Icon(Icons.check, size: 12, color: tokens.onHero),
                ),
                const SizedBox(width: AppSpace.m),
                Expanded(child: Text(outcome, style: text.bodySmall)),
              ],
            ),
          ),
        const SizedBox(height: AppSpace.xl),
        heading('Course Structure'),
        const SizedBox(height: AppSpace.m),
        for (final CourseModule m in draft.modules)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: AppSpace.s),
            padding: const EdgeInsets.all(AppSpace.l),
            decoration: BoxDecoration(
              color: scheme.surfaceContainer,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpace.s,
                  children: <Widget>[
                    Text(m.name, style: text.titleMedium),
                    Text(
                      m.weeks,
                      style: text.labelSmall?.copyWith(
                        color: tokens.link,
                        letterSpacing: 0,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.s),
                Text(
                  m.summary,
                  style: text.bodySmall?.copyWith(height: 16 / 12),
                ),
              ],
            ),
          ),
        const SizedBox(height: AppSpace.xxl),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (int i = 0; i < draft.facts.length; i++) ...<Widget>[
                if (i > 0) const SizedBox(width: AppSpace.s),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(AppSpace.m),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainer,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Column(
                      children: <Widget>[
                        Text(
                          draft.facts[i].label.toUpperCase(),
                          textAlign: TextAlign.center,
                          style: text.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w400,
                            letterSpacing: 0,
                          ),
                        ),
                        const SizedBox(height: AppSpace.xs),
                        Text(
                          draft.facts[i].value,
                          textAlign: TextAlign.center,
                          style: text.titleMedium?.copyWith(fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
