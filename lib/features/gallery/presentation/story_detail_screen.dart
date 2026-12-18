import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';
import '../../branches/presentation/branches_screen.dart';
import '../../courses/data/course_catalog.dart';
import '../../courses/domain/course.dart';
import '../data/story_stitch.dart';

/// Gallery Story — Google Stitch G29: photo, category, title, lead, the
/// story, its related courses, Explore More Stories and the free demo.
class StoryDetailScreen extends StatelessWidget {
  const StoryDetailScreen({
    super.key,
    required this.story,
    required this.onBack,
    required this.onCourseSelected,
    required this.onAllCourses,
    required this.onBookDemo,
  });

  final StoryStitch story;
  final VoidCallback onBack;
  final ValueChanged<String> onCourseSelected;
  final VoidCallback onAllCourses;
  final VoidCallback onBookDemo;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final List<Course> related = <Course>[
      for (final String id in story.courseIds) ?CourseCatalog.byId(id),
    ];
    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            SvSpace.screen,
            SvSpace.s8,
            SvSpace.screen,
            SvSpace.s32,
          ),
          children: <Widget>[
            BackLogoBar(onBack: onBack),
            const SizedBox(height: SvSpace.s12),
            ClipRRect(
              borderRadius: BorderRadius.circular(SvRadius.x2l),
              child: AspectRatio(
                aspectRatio: 1.6,
                child: Image.asset(
                  story.image,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                ),
              ),
            ),
            const SizedBox(height: SvSpace.s16),
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: SvSpace.s12,
                  vertical: SvSpace.s4,
                ),
                decoration: ShapeDecoration(
                  color: c.iconTile,
                  shape: const StadiumBorder(),
                ),
                child: Text(
                  story.category.toUpperCase(),
                  style: SvType.overline.copyWith(color: c.textPrimary),
                ),
              ),
            ),
            const SizedBox(height: SvSpace.s8),
            Semantics(
              header: true,
              child: Text(
                story.title,
                style: SvType.h1.copyWith(color: c.primary),
              ),
            ),
            const SizedBox(height: SvSpace.s8),
            Text(
              story.intro,
              style: SvType.body.copyWith(color: c.textPrimary),
            ),
            Divider(height: SvSpace.s32, color: c.divider),
            Container(
              padding: const EdgeInsets.all(SvSpace.s16),
              decoration: BoxDecoration(
                color: c.white,
                borderRadius: BorderRadius.circular(SvRadius.x2l),
                border: Border.all(color: c.divider),
              ),
              child: Text(
                story.body,
                style: SvType.body.copyWith(color: c.textSecondaryAa),
              ),
            ),
            const SizedBox(height: SvSpace.s16),
            Container(
              padding: const EdgeInsets.all(SvSpace.s16),
              decoration: BoxDecoration(
                color: c.white,
                borderRadius: BorderRadius.circular(SvRadius.x2l),
                border: Border.all(color: c.divider),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Semantics(
                    header: true,
                    child: Text(
                      'Related Musical Offerings',
                      style: SvType.h2.copyWith(color: c.primary),
                    ),
                  ),
                  const SizedBox(height: SvSpace.s12),
                  if (related.isEmpty)
                    _Offer(
                      title: 'Explore Courses',
                      subtitle: 'Browse all academy offerings',
                      onTap: onAllCourses,
                    )
                  else
                    for (final Course course in related)
                      Padding(
                        padding: const EdgeInsets.only(bottom: SvSpace.s8),
                        child: _Offer(
                          title: course.name,
                          subtitle: 'View ${course.name} course details',
                          onTap: () => onCourseSelected(course.id),
                        ),
                      ),
                ],
              ),
            ),
            const SizedBox(height: SvSpace.s24),
            SvPill(
              label: 'Explore More Stories',
              trailingIcon: Icons.arrow_forward_rounded,
              onPressed: onBack,
            ),
            const SizedBox(height: SvSpace.s8),
            SvPill(
              label: 'Request a Free Demo',
              style: SvPillStyle.gold,
              onPressed: onBookDemo,
            ),
            const SizedBox(height: SvSpace.s12),
            Text(
              'Submitting a request does not confirm a visit. The academy will '
              'review your request and respond.',
              textAlign: TextAlign.center,
              style: SvType.caption.copyWith(color: c.textSecondaryAa),
            ),
          ],
        ),
      ),
    );
  }
}

class _Offer extends StatelessWidget {
  const _Offer({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Semantics(
      button: true,
      label: '$title. $subtitle',
      excludeSemantics: true,
      child: SvPressScale(
        enabled: true,
        child: Material(
          color: c.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(SvRadius.lg),
            side: BorderSide(color: c.divider),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              SvHaptics.select();
              onTap();
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: SvSpace.s16,
                vertical: SvSpace.s12,
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          title,
                          style: SvType.title.copyWith(color: c.textPrimary),
                        ),
                        Text(
                          subtitle,
                          style: SvType.caption.copyWith(
                            color: c.textSecondaryAa,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.arrow_forward_rounded, size: 18, color: c.primary),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
