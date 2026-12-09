import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';

import '../../guest/data/figma_drafts.dart';
import '../../guest/screens/figma_draft_views.dart';

import '../../../core/content/pending.dart';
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
import '../domain/academy_event.dart';
import 'widgets/event_card.dart';

/// Event Details (Figma `screen-event-detail`, node 12652:21607).
///
/// Date, venue, time, about, highlights and performers each show only when
/// verified (Draft-framed in review builds). Figma's "Register for Event"
/// and registration-success screen are not implemented: registration rules
/// and backend are undefined, so the CTA is Book a Free Demo Class.
class EventDetailScreen extends StatelessWidget {
  const EventDetailScreen({
    super.key,
    required this.event,
    required this.onBack,
    required this.onBookDemo,
    required this.onCourseSelected,
    required this.onBranchSelected,
  });

  final AcademyEvent event;
  final VoidCallback onBack;
  final VoidCallback onBookDemo;
  final ValueChanged<Course> onCourseSelected;
  final ValueChanged<Branch> onBranchSelected;

  static const String ctaLabel = 'Book a Free Demo Class';

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final Branch? branch = event.branchId == null
        ? null
        : BranchCatalog.byId(event.branchId!);

    Widget padded(Widget child) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: SvSpace.s16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: SvLayout.contentMaxWidth),
          child: SizedBox(width: double.infinity, child: child),
        ),
      ),
    );

    Widget section<T>(
      Pending<T>? field,
      String title,
      Widget Function(T value) body,
    ) {
      if (!showField(context, field)) return const SizedBox.shrink();
      return padded(
        Padding(
          padding: const EdgeInsets.only(top: SvSpace.s24),
          child: DraftContent(
            verified: field!.verified,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SectionHeader(title: title),
                const SizedBox(height: SvSpace.s8),
                body(field.value),
              ],
            ),
          ),
        ),
      );
    }

    return DetailScaffold(
      ctaLabel: ctaLabel,
      onCta: onBookDemo,
      demoCta: true,
      slivers: <Widget>[
        SliverToBoxAdapter(
          child: DetailHero(
            media: event.image,
            backdrop: event.image == null
                ? BrandBackdrop(
                    seed: event.id.length,
                    alignment: const Alignment(0.9, -0.3),
                    mandalaScale: 1.5,
                  )
                : null,
            label: event.category.label,
            title: event.title,
            height: 220,
            backTooltip: 'Back',
            onBack: onBack,
          ),
        ),
        SliverList.list(
          children: <Widget>[
            _Facts(event: event, padded: padded),
            section<String>(
              event.about,
              'About the event',
              (String v) => Text(v, style: text.bodyMedium),
            ),
            section<List<String>>(
              event.highlights,
              'Event highlights',
              (List<String> v) => Column(
                children: <Widget>[for (final String h in v) _Check(h)],
              ),
            ),
            section<List<(String, String)>>(
              event.performers,
              'Guest Performers',
              (List<(String, String)> v) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  for (final (String name, String role) in v)
                    Padding(
                      padding: const EdgeInsets.only(bottom: SvSpace.s8),
                      child: MergeSemantics(
                        child: Row(
                          children: <Widget>[
                            // Figma portrait (draft section, review only).
                            for (final DraftGuru g in FigmaDrafts.faculty)
                              if (g.name.endsWith(name)) ...<Widget>[
                                DraftAvatar(g.photo, size: 44),
                                const SizedBox(width: SvSpace.s12),
                              ],
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(name, style: text.titleMedium),
                                  Text(
                                    role,
                                    style: text.bodySmall?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (branch != null) ...<Widget>[
              const SizedBox(height: SvSpace.s24),
              padded(const SectionHeader(title: 'Hosting branch')),
              const SizedBox(height: SvSpace.s12),
              padded(
                BranchList(
                  branches: <Branch>[branch],
                  onBranchSelected: onBranchSelected,
                ),
              ),
            ],
            const SizedBox(height: SvSpace.s24),
            padded(const SectionHeader(title: 'Explore our courses')),
            const SizedBox(height: SvSpace.s16),
            CourseCarousel(
              courses: CourseCatalog.courses,
              onCourseSelected: onCourseSelected,
            ),
            const SizedBox(height: SvSpace.s24),
          ],
        ),
      ],
    );
  }
}

/// Figma icon rows: date, venue, time (only those that may show).
class _Facts extends StatelessWidget {
  const _Facts({required this.event, required this.padded});

  final AcademyEvent event;
  final Widget Function(Widget) padded;

  @override
  Widget build(BuildContext context) {
    final List<Widget> rows = <Widget>[
      if (showField(context, event.date))
        DraftContent(
          verified: event.date!.verified,
          child: _Fact(Icons.calendar_today_outlined, longDate(event.day!)),
        ),
      if (showField(context, event.venue))
        DraftContent(
          verified: event.venue!.verified,
          child: _Fact(Icons.place_outlined, event.venue!.value),
        ),
      if (showField(context, event.time))
        DraftContent(
          verified: event.time!.verified,
          child: _Fact(Icons.schedule_outlined, event.time!.value),
        ),
    ];
    if (rows.isEmpty) return const SizedBox.shrink();
    return padded(
      Padding(
        padding: const EdgeInsets.only(top: SvSpace.s20),
        child: Column(
          children: <Widget>[
            for (final Widget r in rows)
              Padding(
                padding: const EdgeInsets.only(bottom: SvSpace.s8),
                child: r,
              ),
          ],
        ),
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.icon, this.label);

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Row(
      children: <Widget>[
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: scheme.surfaceContainer,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 18, color: scheme.primary),
        ),
        const SizedBox(width: SvSpace.s12),
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ),
      ],
    );
  }
}

/// Maroon check bullet (course-outcome pattern).
class _Check extends StatelessWidget {
  const _Check(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: SvSpace.s12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              color: scheme.primary,
              borderRadius: BorderRadius.circular(SvRadius.md),
            ),
            child: Icon(
              Icons.check,
              size: 12,
              color: SvColors.of(context).background,
            ),
          ),
          const SizedBox(width: SvSpace.s12),
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.bodySmall),
          ),
        ],
      ),
    );
  }
}
