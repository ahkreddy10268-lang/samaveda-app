import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';

import '../../core/theme/guest_theme.dart';

import '../../core/theme/app_tokens.dart';
import '../../core/widgets/detail_scaffold.dart';
import '../booking/presentation/open_demo_booking.dart';
import '../about/presentation/about_screen.dart';
import '../branches/domain/branch.dart';
import '../branches/presentation/branch_detail_screen.dart';
import '../branches/presentation/branches_screen.dart';
import '../community/presentation/community_screen.dart';
import '../courses/data/course_catalog.dart';
import '../courses/domain/course.dart';
import '../courses/presentation/course_detail_screen.dart';
import '../courses/presentation/courses_screen.dart';
import '../faculty/presentation/faculty_screen.dart';
import '../events/domain/academy_event.dart';
import '../events/presentation/event_detail_screen.dart';
import '../events/presentation/events_screen.dart';

/// Public academy content for signed-in roles (design decision D7): the
/// same screens guests see, pushed as routes over a role shell.
abstract final class DiscoverRoutes {
  static void _push(BuildContext context, WidgetBuilder page) =>
      Navigator.of(context).push(
        guestRoute<void>(
          builder: (BuildContext ctx) => Scaffold(
            body: SafeArea(child: Builder(builder: page)),
          ),
        ),
      );

  static void _book(
    BuildContext context, {
    String? courseId,
    String? branchId,
  }) => openDemoBooking(
    Navigator.of(context),
    courseId: courseId,
    branchId: branchId,
  );

  static VoidCallback _back(BuildContext context) =>
      () => Navigator.of(context).maybePop();

  static void course(BuildContext context, Course c) => _push(
    context,
    (BuildContext ctx) => CourseDetailScreen(
      course: c,
      onBack: _back(ctx),
      onBookDemo: () => _book(ctx, courseId: c.id),
      onCourseSelected: (Course o) => course(ctx, o),
      onBranchSelected: (Branch b) => branch(ctx, b),
    ),
  );

  static void branch(BuildContext context, Branch b) => _push(
    context,
    (BuildContext ctx) => BranchDetailScreen(
      branch: b,
      onBack: _back(ctx),
      onBookDemo: () => _book(ctx, branchId: b.id),
      onCourseSelected: (Course c) => course(ctx, c),
      onBranchSelected: (Branch o) => branch(ctx, o),
    ),
  );

  static void branches(BuildContext context) => _push(
    context,
    (BuildContext ctx) => BranchesScreen(
      onBack: _back(ctx),
      onBranchSelected: (Branch b) => branch(ctx, b),
    ),
  );

  static void event(BuildContext context, AcademyEvent e) => _push(
    context,
    (BuildContext ctx) => EventDetailScreen(
      event: e,
      onBack: _back(ctx),
      onBookDemo: () => _book(ctx, branchId: e.branchId),
      onCourseSelected: (Course c) => course(ctx, c),
      onBranchSelected: (Branch b) => branch(ctx, b),
    ),
  );

  static void faculty(BuildContext context) => _push(
    context,
    (BuildContext ctx) => FacultyScreen(
      onBack: _back(ctx),
      onCourseSelected: (String id) {
        if (CourseCatalog.byId(id) case final Course c) course(ctx, c);
      },
      onBookDemo: () => _book(ctx),
      onExploreCourses: () => courses(ctx),
    ),
  );

  static void about(BuildContext context) => _push(
    context,
    (BuildContext ctx) => AboutScreen(
      onBack: _back(ctx),
      onOpenFaculty: () => faculty(ctx),
      onOpenEvents: () => events(ctx),
      onBookDemo: () => _book(ctx),
      onCourseSelected: (Course c) => course(ctx, c),
      onBranchSelected: (Branch b) => branch(ctx, b),
    ),
  );

  static void courses(BuildContext context) => _push(
    context,
    (BuildContext ctx) => _WithBack(
      child: CoursesScreen(
        onCourseSelected: (Course c) => course(ctx, c),
        onBranchesSelected: () => branches(ctx),
      ),
    ),
  );

  static void events(BuildContext context) => _push(
    context,
    (BuildContext ctx) => _WithBack(
      child: EventsScreen(
        onBookDemo: () => _book(ctx),
        onViewBranches: () => branches(ctx),
        onCourseSelected: (String id) {
          if (CourseCatalog.byId(id) case final Course c) course(ctx, c);
        },
      ),
    ),
  );

  static void community(BuildContext context) => _push(
    context,
    (BuildContext ctx) => _WithBack(
      child: CommunityScreen(
        onBookDemo: () => _book(ctx),
        onViewEvents: () => events(ctx),
        onGurus: () => faculty(ctx),
        onCourses: () => courses(ctx),
      ),
    ),
  );
}

/// A guest tab root (which has no back button) shown as a pushed page.
class _WithBack extends StatelessWidget {
  const _WithBack({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.s,
            AppSpace.s,
            SvSpace.s0,
            SvSpace.s0,
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: BackSquareButton(
              tooltip: 'Back',
              onPressed: () => Navigator.of(context).maybePop(),
              background: scheme.surfaceContainer,
              iconColor: scheme.primary,
            ),
          ),
        ),
        Expanded(child: child),
      ],
    );
  }
}
