import 'package:material_ui/material_ui.dart';

import '../../app/guest_shell.dart';
import '../../app/samaveda_app.dart';
import '../guest_home/data/guest_home_content_source.dart';
import '../courses/data/course_catalog.dart';
import '../courses/domain/course.dart';
import '../courses/presentation/course_detail_screen.dart';
import '../courses/presentation/courses_screen.dart';
import '../branches/domain/branch.dart';
import '../branches/presentation/branch_detail_screen.dart';
import '../branches/presentation/branches_screen.dart';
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

/// One page pushed above the Course Directory inside the Courses tab.
sealed class _CoursesPage {
  const _CoursesPage();
}

class _CoursePage extends _CoursesPage {
  const _CoursePage(this.course);
  final Course course;
}

class _BranchesPage extends _CoursesPage {
  const _BranchesPage();
}

class _BranchPage extends _CoursesPage {
  const _BranchPage(this.branch);
  final Branch branch;
}

class _GuestTabsState extends State<GuestTabs> {
  static const int _homeTab = 0;
  static const int _coursesTab = 1;
  int _selectedIndex = _homeTab;

  /// Pages open above the Course Directory, and the tab Back returns to
  /// once they are all closed (Home when a course was opened from Home).
  final List<_CoursesPage> _stack = <_CoursesPage>[];
  int _returnTab = _coursesTab;

  void _select(int index) => setState(() {
    _selectedIndex = index;
    _stack.clear();
  });

  void _push(_CoursesPage page, {required int from}) => setState(() {
    if (_stack.isEmpty) _returnTab = from;
    _stack.add(page);
    _selectedIndex = _coursesTab;
  });

  void _openCourse(String id, {required int from}) {
    final Course? course = CourseCatalog.byId(id);
    if (course != null) _push(_CoursePage(course), from: from);
  }

  void _pop() => setState(() {
    _stack.removeLast();
    if (_stack.isEmpty) _selectedIndex = _returnTab;
  });

  void _bookDemo({String? courseId, String? branchId}) => openDemoBooking(
    Navigator.of(context),
    courseId: courseId,
    branchId: branchId,
  );

  Widget _page(_CoursesPage page) => switch (page) {
    _CoursePage(:final Course course) => CourseDetailScreen(
      course: course,
      onBack: _pop,
      onBookDemo: () => _bookDemo(courseId: course.id),
      onCourseSelected: (c) => _openCourse(c.id, from: _coursesTab),
      onBranchSelected: (b) => _push(_BranchPage(b), from: _coursesTab),
    ),
    _BranchesPage() => BranchesScreen(
      onBack: _pop,
      onBranchSelected: (b) => _push(_BranchPage(b), from: _coursesTab),
    ),
    _BranchPage(:final Branch branch) => BranchDetailScreen(
      branch: branch,
      onBack: _pop,
      onBookDemo: () => _bookDemo(branchId: branch.id),
      onCourseSelected: (c) => _openCourse(c.id, from: _coursesTab),
      onBranchSelected: (b) => _push(_BranchPage(b), from: _coursesTab),
    ),
  };

  @override
  // Android Back: pops the Courses tab stack (to where it was opened from);
  // other tabs → Home; Home exits the app.
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _selectedIndex == _homeTab && _stack.isEmpty,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _stack.isNotEmpty ? _pop() : _select(_homeTab);
      },
      child: GuestShell(
        selectedIndex: _selectedIndex,
        onTabSelected: _select,
        body: IndexedStack(
          index: _selectedIndex,
          children: <Widget>[
            GuestHomeScreen(
              content: GuestHomeContentSource.approved,
              onBookDemo: () => _bookDemo(),
              onViewAllCourses: () => _select(_coursesTab),
              onCourseSelected: (c) => _openCourse(c.id, from: _homeTab),
            ),
            // Every page in the stack stays mounted, so search text and
            // scroll positions survive Back.
            IndexedStack(
              index: _stack.length,
              children: <Widget>[
                CoursesScreen(
                  onCourseSelected: (c) => _openCourse(c.id, from: _coursesTab),
                  onBranchesSelected: () =>
                      _push(const _BranchesPage(), from: _coursesTab),
                ),
                for (int i = 0; i < _stack.length; i++)
                  KeyedSubtree(
                    key: ObjectKey(_stack[i]),
                    child: _page(_stack[i]),
                  ),
              ],
            ),
            EventsScreen(onBookDemo: () => _bookDemo()),
            CommunityScreen(onBookDemo: () => _bookDemo()),
            MyJourneyScreen(
              onBookDemo: () => _bookDemo(),
              onViewIntroduction: () => replayOnboarding(context),
            ),
          ],
        ),
      ),
    );
  }
}
