import 'package:material_ui/material_ui.dart';

import '../../app/guest_shell.dart';
import '../../app/samaveda_app.dart';
import '../guest_home/data/guest_home_content_source.dart';
import '../courses/data/course_catalog.dart';
import '../courses/domain/course.dart';
import '../courses/presentation/course_detail_screen.dart';
import '../courses/presentation/courses_screen.dart';
import '../guest_home/presentation/guest_home_screen.dart';
import 'screens/community_screen.dart';
import 'screens/events_screen.dart';
import 'screens/my_journey_screen.dart';

/// Guest tab state: owns the selected tab and routes Guest Home actions.
class GuestTabs extends StatefulWidget {
  const GuestTabs({super.key});

  @override
  State<GuestTabs> createState() => _GuestTabsState();
}

class _GuestTabsState extends State<GuestTabs> {
  static const int _homeTab = 0;
  static const int _coursesTab = 1;
  int _selectedIndex = _homeTab;

  /// Course detail open inside the Courses tab, and the tab Back returns to.
  Course? _course;
  int _courseReturnTab = _coursesTab;

  void _select(int index) => setState(() {
    _selectedIndex = index;
    _course = null;
  });

  void _openCourse(String id, {required int from}) => setState(() {
    _course = CourseCatalog.byId(id);
    _courseReturnTab = from;
    _selectedIndex = _coursesTab;
  });

  void _closeCourse() => setState(() {
    _course = null;
    _selectedIndex = _courseReturnTab;
  });

  @override
  // Android Back: course detail → where it was opened from; other tabs →
  // Home; Home exits the app.
  Widget build(BuildContext context) {
    final Course? course = _course;
    return PopScope(
      canPop: _selectedIndex == _homeTab && course == null,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        course != null ? _closeCourse() : _select(_homeTab);
      },
      child: GuestShell(
        selectedIndex: _selectedIndex,
        onTabSelected: _select,
        body: IndexedStack(
          index: _selectedIndex,
          children: <Widget>[
            GuestHomeScreen(
              content: GuestHomeContentSource.approved,
              onBookDemo: () => openDemoBooking(Navigator.of(context)),
              onViewAllCourses: () => _select(_coursesTab),
              onCourseSelected: (c) => _openCourse(c.id, from: _homeTab),
            ),
            // The listing stays mounted under the detail so its search and
            // scroll position survive Back.
            IndexedStack(
              index: course == null ? 0 : 1,
              children: <Widget>[
                CoursesScreen(
                  onCourseSelected: (c) => _openCourse(c.id, from: _coursesTab),
                ),
                if (course != null)
                  CourseDetailScreen(
                    key: ValueKey<String>(course.id),
                    course: course,
                    onBack: _closeCourse,
                    onBookDemo: () => openDemoBooking(Navigator.of(context)),
                  ),
              ],
            ),
            const EventsScreen(),
            const CommunityScreen(),
            MyJourneyScreen(
              onViewIntroduction: () => replayOnboarding(context),
            ),
          ],
        ),
      ),
    );
  }
}
