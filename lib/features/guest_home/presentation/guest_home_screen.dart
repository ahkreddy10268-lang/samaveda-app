import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/brand_button.dart';
import '../../../core/widgets/section_header.dart';
import '../domain/guest_home_content.dart';
import 'widgets/course_card.dart';
import 'widgets/faculty_avatar.dart';
import 'widgets/hero_banner.dart';
import 'widgets/highlight_row.dart';

/// Guest Home (Figma `screen-guest-home`, node 12652:20730).
///
/// Pure presentation: content and navigation arrive from outside, so the
/// screen works with whichever router and state approach the app uses, and
/// is testable with plain data. Sections with no verified content are not
/// rendered at all.
class GuestHomeScreen extends StatelessWidget {
  const GuestHomeScreen({
    super.key,
    required this.content,
    required this.onBookDemo,
    required this.onViewAllCourses,
    required this.onCourseSelected,
  });

  final GuestHomeContent content;
  final VoidCallback onBookDemo;
  final VoidCallback onViewAllCourses;
  final ValueChanged<CourseSummary> onCourseSelected;

  @override
  Widget build(BuildContext context) {
    final String brand = content.brandName;
    final List<_Section> sections = <_Section>[
      if (content.featuredCourses.isNotEmpty)
        _Section(
          key: const ValueKey<String>('section-featured-courses'),
          header: SectionHeader(
            title: 'Featured Courses',
            action: SectionAction(
              label: 'View all',
              semanticLabel: 'View all courses',
              onPressed: onViewAllCourses,
            ),
          ),
          gap: AppSpace.l,
          child: _Carousel(
            gap: AppSpace.m,
            children: <Widget>[
              for (final CourseSummary course in content.featuredCourses)
                CourseCard(
                  course: course,
                  onTap: () => onCourseSelected(course),
                ),
            ],
          ),
        ),
      if (content.highlights.isNotEmpty)
        _Section(
          key: const ValueKey<String>('section-highlights'),
          header: SectionHeader(title: 'Why Choose $brand'),
          gap: AppSpace.xl,
          child: _Padded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (int i = 0; i < content.highlights.length; i++) ...<Widget>[
                  if (i > 0) const SizedBox(height: AppSpace.l),
                  HighlightRow(highlight: content.highlights[i]),
                ],
              ],
            ),
          ),
        ),
      if (content.faculty.isNotEmpty)
        _Section(
          key: const ValueKey<String>('section-faculty'),
          header: const SectionHeader(title: 'Meet Our Faculty'),
          gap: AppSpace.l,
          child: _Carousel(
            gap: AppSpace.m,
            children: <Widget>[
              for (final FacultyMember member in content.faculty)
                FacultyAvatar(member: member),
            ],
          ),
        ),
    ];

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          HeroBanner(
            brandName: brand,
            logo: content.logo,
            hero: content.hero,
            onBookDemo: onBookDemo,
          ),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSize.contentMaxWidth,
              ),
              child: Padding(
                padding: EdgeInsets.only(
                  top:
                      AppSpace.x3l -
                      (sections.isEmpty ? 0 : sections.first.headerInset),
                  bottom: AppSpace.x4l,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    for (int i = 0; i < sections.length; i++) ...<Widget>[
                      if (i > 0)
                        SizedBox(
                          height: AppSpace.x3l - sections[i].headerInset,
                        ),
                      sections[i],
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    super.key,
    required this.header,
    required this.gap,
    required this.child,
  });

  final SectionHeader header;
  final double gap;
  final Widget child;

  /// Space the header's enlarged touch target adds above and below the
  /// title; taken back out of the surrounding gaps so the visible layout
  /// matches Figma while the target stays 48 dp.
  double get headerInset =>
      header.action == null ? 0 : SectionHeader.actionTargetInset;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _Padded(child: header),
        SizedBox(height: gap - headerInset),
        child,
      ],
    );
  }
}

class _Padded extends StatelessWidget {
  const _Padded({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppSpace.screenMargin),
    child: child,
  );
}

/// Horizontal list that starts on the 16 pt margin and scrolls edge to edge.
/// Items share the tallest item's height, so cards line up at any text size.
class _Carousel extends StatelessWidget {
  const _Carousel({required this.gap, required this.children});

  final double gap;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.screenMargin),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (int i = 0; i < children.length; i++) ...<Widget>[
              if (i > 0) SizedBox(width: gap),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}
