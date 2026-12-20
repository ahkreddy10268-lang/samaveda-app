import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';
import '../../branches/presentation/branches_screen.dart';
import '../../courses/data/course_catalog.dart';
import '../../courses/data/course_stitch.dart';
import '../../courses/domain/course.dart';
import '../data/event_stitch.dart';

/// Event Details — Google Stitch G31 for one event concept: photo, about,
/// what visitors can explore, "date and venue to be announced", related
/// courses, an enquiry call, branches and the other events.
class EventConceptScreen extends StatelessWidget {
  const EventConceptScreen({
    super.key,
    required this.event,
    required this.onBack,
    this.onCourseSelected,
    this.onViewBranches,
  });

  final EventStitch event;
  final VoidCallback onBack;
  final ValueChanged<String>? onCourseSelected;
  final VoidCallback? onViewBranches;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final ValueChanged<String>? open = onCourseSelected;
    final VoidCallback? branches = onViewBranches;
    final List<Course> related = <Course>[
      for (final String id in event.courseIds) ?CourseCatalog.byId(id),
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
                aspectRatio: 1.8,
                child: Image.asset(
                  event.image,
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
                  event.category.toUpperCase(),
                  style: SvType.overline.copyWith(color: c.textPrimary),
                ),
              ),
            ),
            const SizedBox(height: SvSpace.s8),
            Semantics(
              header: true,
              child: Text(
                event.title,
                style: SvType.h1.copyWith(color: c.primary),
              ),
            ),
            const SizedBox(height: SvSpace.s8),
            Text(
              event.description,
              style: SvType.body.copyWith(color: c.textPrimary),
            ),
            const SizedBox(height: SvSpace.s16),
            _Card(
              title: 'About This Experience',
              child: Text(
                event.about,
                style: SvType.caption.copyWith(color: c.textSecondaryAa),
              ),
            ),
            const SizedBox(height: SvSpace.s12),
            _Card(
              title: 'What Visitors Can Explore',
              child: Column(
                children: <Widget>[
                  for (final String e in event.explore)
                    Container(
                      margin: const EdgeInsets.only(bottom: SvSpace.s4),
                      padding: const EdgeInsets.symmetric(
                        horizontal: SvSpace.s12,
                        vertical: SvSpace.s4,
                      ),
                      decoration: BoxDecoration(
                        color: c.surface,
                        borderRadius: BorderRadius.circular(SvRadius.md),
                      ),
                      child: Row(
                        children: <Widget>[
                          Icon(
                            Icons.music_note_outlined,
                            size: 16,
                            color: c.accent,
                          ),
                          const SizedBox(width: SvSpace.s8),
                          Expanded(
                            child: Text(
                              e,
                              style: SvType.caption.copyWith(
                                color: c.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: SvSpace.s12),
            _Card(
              title: 'Event Information',
              icon: Icons.info_outline,
              muted: true,
              child: Text(
                'Event date and venue to be announced.',
                style: SvType.caption.copyWith(color: c.textSecondaryAa),
              ),
            ),
            if (related.isNotEmpty) ...<Widget>[
              const SizedBox(height: SvSpace.s12),
              _Card(
                title: 'Related Offerings',
                child: Column(
                  children: <Widget>[
                    for (final Course course in related)
                      Padding(
                        padding: const EdgeInsets.only(bottom: SvSpace.s8),
                        child: SvNavRow(
                          title: course.name,
                          subtitle: CourseStitchContent.of(course.id)?.category,
                          iconData: Icons.music_note_outlined,
                          onTap: open == null ? null : () => open(course.id),
                        ),
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: SvSpace.s24),
            SvPill(
              label: 'Enquire About This Experience',
              icon: Icons.call_outlined,
              onPressed: () => callAcademy(context),
            ),
            const SizedBox(height: SvSpace.s8),
            Text(
              'Academy Contact: 9866513521',
              textAlign: TextAlign.center,
              style: SvType.caption.copyWith(color: c.textPrimary),
            ),
            const SizedBox(height: SvSpace.s12),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: SvSpace.s8,
              runSpacing: SvSpace.s8,
              children: <Widget>[
                if (branches != null)
                  SvPill(
                    label: 'Explore Branches',
                    style: SvPillStyle.outlined,
                    onPressed: branches,
                  ),
                SvPill(
                  label: 'Explore Other Events',
                  style: SvPillStyle.outlined,
                  onPressed: onBack,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.title,
    required this.child,
    this.icon,
    this.muted = false,
  });

  final String title;
  final Widget child;
  final IconData? icon;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final IconData? i = icon;
    return Container(
      padding: const EdgeInsets.all(SvSpace.s16),
      decoration: BoxDecoration(
        color: muted ? c.surface : c.white,
        borderRadius: BorderRadius.circular(SvRadius.x2l),
        border: Border.all(color: c.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              if (i != null) ...<Widget>[
                Icon(i, size: 18, color: c.accent),
                const SizedBox(width: SvSpace.s8),
              ],
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: SvType.h2.copyWith(color: c.primary),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: SvSpace.s8),
          child,
        ],
      ),
    );
  }
}
