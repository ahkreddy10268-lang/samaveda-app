import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';
import '../../branches/domain/branch.dart';
import '../data/course_catalog.dart';
import '../data/course_stitch.dart';
import '../domain/course.dart';
import 'courses_screen.dart';

/// Course Details — Google Stitch G23: photo hero, About, What You Can
/// Explore, Branch Availability, the free-demo card, the other courses
/// and links to questions and the full directory.
class CourseDetailScreen extends StatelessWidget {
  const CourseDetailScreen({
    super.key,
    required this.course,
    required this.onBack,
    required this.onBookDemo,
    this.onCourseSelected,
    this.onBranchSelected,
    this.onQuestions,
    this.onAllCourses,
  });

  static const String bookDemoLabel = 'Request a Free Demo';

  final Course course;
  final VoidCallback onBack;
  final VoidCallback onBookDemo;
  final ValueChanged<Course>? onCourseSelected;

  /// Kept for callers that link branches; Stitch G23 lists them as text.
  final ValueChanged<Branch>? onBranchSelected;
  final VoidCallback? onQuestions;
  final VoidCallback? onAllCourses;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final CourseStitch? s = CourseStitchContent.of(course.id);
    final ValueChanged<Course>? open = onCourseSelected;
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
            Row(
              children: <Widget>[
                IconButton(
                  tooltip: 'Back',
                  onPressed: onBack,
                  style: IconButton.styleFrom(
                    minimumSize: const Size.square(SvTarget.min),
                    backgroundColor: c.white,
                    side: BorderSide(color: c.divider),
                  ),
                  icon: Icon(
                    Icons.arrow_back_rounded,
                    size: 18,
                    color: c.primary,
                  ),
                ),
                const SizedBox(width: SvSpace.s8),
                const SvLogo(),
              ],
            ),
            const SizedBox(height: SvSpace.s12),
            if (s != null)
              SvEntrance(
                index: 0,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(SvRadius.x2l),
                  child: AspectRatio(
                    aspectRatio: 1.8,
                    child: Stack(
                      fit: StackFit.expand,
                      children: <Widget>[
                        Image.asset(
                          s.image,
                          fit: BoxFit.cover,
                          excludeFromSemantics: true,
                        ),
                        Positioned(
                          left: SvSpace.s16,
                          bottom: SvSpace.s16,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: SvSpace.s12,
                              vertical: SvSpace.s4,
                            ),
                            decoration: ShapeDecoration(
                              color: c.white,
                              shape: const StadiumBorder(),
                            ),
                            child: Text(
                              course.name.toUpperCase(),
                              style: SvType.overline.copyWith(color: c.primary),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: SvSpace.s20),
            Semantics(
              header: true,
              child: Text(
                course.name,
                style: SvType.h1.copyWith(color: c.textPrimary),
              ),
            ),
            if (s != null) ...<Widget>[
              const SizedBox(height: SvSpace.s8),
              Text(
                s.intro,
                style: SvType.body.copyWith(color: c.textSecondaryAa),
              ),
              const SizedBox(height: SvSpace.s20),
              _Section(
                title: 'About This Course',
                children: <Widget>[
                  Text(
                    s.about,
                    style: SvType.caption.copyWith(color: c.textSecondaryAa),
                  ),
                ],
              ),
              const SizedBox(height: SvSpace.s16),
              _Section(
                title: 'What You Can Explore',
                children: <Widget>[
                  for (final String e in s.explore)
                    Container(
                      margin: const EdgeInsets.only(bottom: SvSpace.s8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: SvSpace.s12,
                        vertical: SvSpace.s8,
                      ),
                      decoration: ShapeDecoration(
                        color: c.surface,
                        shape: const StadiumBorder(),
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
              const SizedBox(height: SvSpace.s16),
              _Section(
                title: 'Branch Availability',
                icon: Icons.location_on_outlined,
                children: <Widget>[
                  for (int i = 0; i < s.branches.length; i++) ...<Widget>[
                    if (i > 0) Divider(height: SvSpace.s16, color: c.divider),
                    Text(
                      s.branches[i].$1,
                      style: SvType.label.copyWith(color: c.primary),
                    ),
                    Text(
                      s.branches[i].$2,
                      style: SvType.caption.copyWith(color: c.textSecondaryAa),
                    ),
                  ],
                ],
              ),
            ],
            const SizedBox(height: SvSpace.s16),
            BeginJourneyCard(
              label: bookDemoLabel,
              body:
                  'Interested in exploring this course? Request a free demo '
                  'to start a conversation with the academy.',
              note: 'Submitting a request does not confirm a visit.',
              onRequest: onBookDemo,
            ),
            if (open != null) ...<Widget>[
              const SizedBox(height: SvSpace.s24),
              Semantics(
                header: true,
                child: Text(
                  'Explore Other Courses',
                  style: SvType.h2.copyWith(color: c.textPrimary),
                ),
              ),
              const SizedBox(height: SvSpace.s12),
              for (final Course o in CourseCatalog.courses)
                if (o.id != course.id)
                  Padding(
                    padding: const EdgeInsets.only(bottom: SvSpace.s12),
                    child: SvNavRow(
                      title: o.name,
                      subtitle: CourseStitchContent.of(o.id)?.category,
                      iconData: Icons.music_note_outlined,
                      onTap: () => open(o),
                    ),
                  ),
            ],
            if (onQuestions case final VoidCallback q) ...<Widget>[
              const SizedBox(height: SvSpace.s8),
              SvPill(
                label: 'Common Questions',
                style: SvPillStyle.outlined,
                onPressed: q,
              ),
            ],
            if (onAllCourses case final VoidCallback all) ...<Widget>[
              const SizedBox(height: SvSpace.s8),
              SvTextAction(label: 'Explore All Courses', onPressed: all),
            ],
          ],
        ),
      ),
    );
  }
}

/// White bordered section card with a serif title.
class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children, this.icon});

  final String title;
  final IconData? icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final IconData? i = icon;
    return Container(
      padding: const EdgeInsets.all(SvSpace.s16),
      decoration: BoxDecoration(
        color: c.white,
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
          const SizedBox(height: SvSpace.s12),
          ...children,
        ],
      ),
    );
  }
}
