import 'package:material_ui/material_ui.dart';

import '../../core/theme/guest_theme.dart';

import '../../app/guest_shell.dart';
import '../../app/samaveda_app.dart';
import '../booking/presentation/booking_result_screen.dart';
import '../booking/presentation/open_demo_booking.dart';
import '../faculty/presentation/faculty_screen.dart';
import '../guest_home/data/guest_home_content_source.dart';
import '../courses/data/course_catalog.dart';
import '../courses/domain/course.dart';
import '../courses/presentation/course_detail_screen.dart';
import '../courses/presentation/courses_screen.dart';
import '../branches/domain/branch.dart';
import '../branches/presentation/branch_detail_screen.dart';
import '../branches/presentation/branches_screen.dart';
import '../guest_home/presentation/guest_home_screen.dart';
import 'screens/music_finder_screen.dart';
import 'screens/riyaaz_screen.dart';
import 'screens/swara_taster_screen.dart';
import 'screens/contact_screen.dart';
import 'screens/faq_screen.dart';
import 'screens/first_visit_screen.dart';
import 'screens/watch_practise_screen.dart';
import '../gallery/presentation/gallery_screen.dart';
import '../community/presentation/community_screen.dart';
import '../events/presentation/events_screen.dart';
import '../about/presentation/about_screen.dart';
import '../identity/presentation/session_gate.dart';
import '../identity/presentation/sign_in_screens.dart';
import '../identity/presentation/privacy_terms_screen.dart';
import 'screens/guest_info_screens.dart';
import 'screens/course_questions_screen.dart';
import 'screens/my_journey_screen.dart';
import '../journey/presentation/journey_screens.dart';
import '../../design_system/design_system.dart';

/// Guest tab state: owns the selected tab and routes Guest Home actions.
class GuestTabs extends StatefulWidget {
  const GuestTabs({super.key});

  @override
  State<GuestTabs> createState() => _GuestTabsState();
}

/// A page pushed above a tab's root screen (Courses or Events tab).
sealed class _TabPage {
  const _TabPage();
}

/// An original info frame (FAQ, Contact, Testimonials, Legal, Moments)
/// shown above a tab so the bottom navigation stays, as in Figma.
class _InfoPage extends _TabPage {
  const _InfoPage(this.builder);
  final Widget Function() builder;
}

class _BranchesPage extends _TabPage {
  const _BranchesPage();
}

class _AboutPage extends _TabPage {
  const _AboutPage();
}

class _FacultyPage extends _TabPage {
  const _FacultyPage();
}

class _GuestTabsState extends State<GuestTabs> {
  static const int _homeTab = 0;
  static const int _coursesTab = 1;
  static const int _eventsTab = 2;
  static const int _communityTab = 3;
  static const int _journeyTab = 4;
  int _selectedIndex = _homeTab;

  void _goHome() => _select(_homeTab);
  void _viewJourney() => _select(_journeyTab);

  @override
  void initState() {
    super.initState();
    BookingResultScreen.goHome = _goHome;
    BookingResultScreen.viewJourney = _viewJourney;
  }

  @override
  void dispose() {
    if (BookingResultScreen.goHome == _goHome) {
      BookingResultScreen.goHome = null;
      BookingResultScreen.viewJourney = null;
    }
    super.dispose();
  }

  /// Pages open above each tab's root, and the tab Back returns to once a
  /// tab's pages are all closed (e.g. Community after an event opened there).
  final Map<int, List<_TabPage>> _stacks = <int, List<_TabPage>>{
    _homeTab: <_TabPage>[],
    _coursesTab: <_TabPage>[],
    _eventsTab: <_TabPage>[],
    _communityTab: <_TabPage>[],
    _journeyTab: <_TabPage>[],
  };
  final Map<int, int> _returnTab = <int, int>{};

  List<_TabPage> get _current => _stacks[_selectedIndex] ?? const <_TabPage>[];

  void _select(int index) => setState(() {
    _selectedIndex = index;
    for (final List<_TabPage> s in _stacks.values) {
      s.clear();
    }
  });

  void _push(_TabPage page, {required int tab, required int from}) =>
      setState(() {
        final List<_TabPage> stack = _stacks[tab]!;
        if (stack.isEmpty) _returnTab[tab] = from;
        stack.add(page);
        _selectedIndex = tab;
      });

  /// Stitch G23 is full screen (no bottom navigation).
  void _openCourse(String id) {
    final Course? course = CourseCatalog.byId(id);
    if (course != null) {
      Navigator.of(context).push(
        guestRoute<void>(
          builder: (BuildContext ctx) => _courseDetail(ctx, course),
        ),
      );
    }
  }

  Widget _courseDetail(BuildContext ctx, Course course) => CourseDetailScreen(
    course: course,
    onBack: () => Navigator.of(ctx).maybePop(),
    onBookDemo: () => _bookDemo(courseId: course.id),
    onCourseSelected: (Course o) => Navigator.of(ctx).pushReplacement(
      guestRoute<void>(builder: (BuildContext c2) => _courseDetail(c2, o)),
    ),
    onQuestions: () {
      Navigator.of(ctx).popUntil((Route<dynamic> r) => r.isFirst);
      _homePage(() => _courseQuestions(course.id));
    },
    onAllCourses: () {
      Navigator.of(ctx).popUntil((Route<dynamic> r) => r.isFirst);
      _select(_coursesTab);
    },
  );

  /// Stitch G25 is full screen (no bottom navigation).
  void _openBranch(Branch b) => Navigator.of(context).push(
    guestRoute<void>(builder: (BuildContext ctx) => _branchDetail(ctx, b)),
  );

  Widget _branchDetail(BuildContext ctx, Branch branch) => BranchDetailScreen(
    branch: branch,
    onBack: () => Navigator.of(ctx).maybePop(),
    onBookDemo: () => _bookDemo(branchId: branch.id),
    onCourseSelected: (Course c) => _openCourse(c.id),
    onBranchSelected: (Branch o) => Navigator.of(ctx).pushReplacement(
      guestRoute<void>(builder: (BuildContext c2) => _branchDetail(c2, o)),
    ),
    onAllBranches: () => Navigator.of(ctx).maybePop(),
  );

  /// Music Finder (Stitch G15–G18), full screen above the tabs.
  void _openFinder() => Navigator.of(context).push(
    guestRoute<void>(
      builder: (BuildContext routeContext) => MusicFinderScreen(
        onExploreCourses: () {
          Navigator.of(routeContext).pop();
          _select(_coursesTab);
        },
        onBookDemo: () {
          Navigator.of(routeContext).pop();
          _bookDemo();
        },
      ),
    ),
  );

  /// Swara taster: full screen, like the finder.
  void _openSwaras() => Navigator.of(context).push(
    guestRoute<void>(
      builder: (BuildContext routeContext) => SwaraTasterScreen(
        onExploreCourses: () {
          Navigator.of(routeContext).pop();
          _select(_coursesTab);
        },
        onBookDemo: () {
          Navigator.of(routeContext).pop();
          _bookDemo();
        },
      ),
    ),
  );

  /// Stitch G19–G21: full screen, like the finder.
  void _openRiyaaz() => Navigator.of(context).push(
    guestRoute<void>(
      builder: (BuildContext routeContext) => RiyaazScreen(
        onExploreCourses: () {
          Navigator.of(routeContext).pop();
          _select(_coursesTab);
        },
        onGuestHome: () => Navigator.of(routeContext).pop(),
      ),
    ),
  );

  /// Stitch G28 Moments in Music; stories open full screen (G29).
  Widget _gallery() => GalleryScreen(
    onBack: _pop,
    onCourseSelected: _openCourse,
    onAllCourses: () => _select(_coursesTab),
    onBranches: () =>
        _push(const _BranchesPage(), tab: _coursesTab, from: _selectedIndex),
    onBookDemo: () => _bookDemo(),
  );

  /// Stitch GU02 with the owner's confirmed channels.
  Widget _contact() => ContactAcademyScreen(
    onBack: _pop,
    onBranchSelected: _openBranch,
    onBookDemo: () => _bookDemo(),
    onWatchPractise: () => _homePage(_watch),
  );

  /// Stitch GU04, opened on [courseId]'s tab.
  Widget _courseQuestions([String courseId = 'vocal']) => CourseQuestionsScreen(
    courseId: courseId,
    onBack: _pop,
    onBookDemo: (String id) => _bookDemo(courseId: id),
    onContact: () => _homePage(_contact),
  );

  /// Stitch G33 FAQ, with the owner's channel answers.
  Widget _faq() => FaqScreen(
    onBack: _pop,
    onBookDemo: () => _bookDemo(),
    onContact: () => _homePage(_contact),
    onBranches: () =>
        _push(const _BranchesPage(), tab: _coursesTab, from: _selectedIndex),
    onWatchPractise: () => _homePage(_watch),
  );

  /// Stitch G34 Prepare for Your First Visit.
  Widget _firstVisit() => FirstVisitScreen(
    onBack: _pop,
    onCourses: () => _select(_coursesTab),
    onBranches: () =>
        _push(const _BranchesPage(), tab: _coursesTab, from: _selectedIndex),
    onBookDemo: () => _bookDemo(),
  );

  /// Watch & Practise: YouTube channel, practice sheets, social channels.
  Widget _watch() => WatchPractiseScreen(onBack: _pop);

  /// An info page above Home, keeping the bottom navigation.
  void _homePage(Widget Function() builder) =>
      _push(_InfoPage(builder), tab: _homeTab, from: _homeTab);

  void _pop() => setState(() {
    final List<_TabPage> stack = _stacks[_selectedIndex]!;
    stack.removeLast();
    if (stack.isEmpty) {
      _selectedIndex = _returnTab[_selectedIndex] ?? _selectedIndex;
    }
  });

  void _bookDemo({String? courseId, String? branchId}) => openDemoBooking(
    Navigator.of(context),
    courseId: courseId,
    branchId: branchId,
  );

  Widget _page(_TabPage page) => switch (page) {
    _InfoPage(:final Widget Function() builder) => builder(),
    _BranchesPage() => BranchesScreen(
      onBack: _pop,
      onBranchSelected: _openBranch,
      detailBuilder: _branchDetail,
    ),
    _FacultyPage() => FacultyScreen(
      onBack: _pop,
      onCourseSelected: _openCourse,
      onBookDemo: () => _bookDemo(),
      onExploreCourses: () => _select(_coursesTab),
      onFindBranch: () =>
          _push(const _BranchesPage(), tab: _coursesTab, from: _selectedIndex),
    ),
    _AboutPage() => AboutScreen(
      onBack: _pop,
      onOpenFaculty: () => _push(
        const _FacultyPage(),
        tab: _selectedIndex,
        from: _selectedIndex,
      ),
      onOpenEvents: () => _select(_eventsTab),
      onOpenCommunity: () => _select(_communityTab),
      onTestimonials: () => _push(
        _InfoPage(() => const TestimonialsScreen()),
        tab: _selectedIndex,
        from: _selectedIndex,
      ),
      onContact: () =>
          _push(_InfoPage(_contact), tab: _selectedIndex, from: _selectedIndex),
      onLegal: () => _push(
        _InfoPage(() => const PrivacyTermsScreen()),
        tab: _selectedIndex,
        from: _selectedIndex,
      ),
      onBookDemo: () => _bookDemo(),
      onCourseSelected: (c) => _openCourse(c.id),
      onBranchSelected: (b) => _openBranch(b),
    ),
  };

  /// A tab's root with its pushed pages; all stay mounted so scroll
  /// positions and search text survive Back.
  Widget _tab(int tab, Widget root) {
    final List<_TabPage> stack = _stacks[tab]!;
    return IndexedStack(
      index: stack.length,
      children: <Widget>[
        root,
        for (final _TabPage p in stack)
          KeyedSubtree(key: ObjectKey(p), child: _page(p)),
      ],
    );
  }

  @override
  // Android Back: pops the current tab's pages (returning to the tab they
  // were opened from); other tabs → Home; Home exits the app.
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _selectedIndex == _homeTab && _current.isEmpty,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _current.isNotEmpty ? _pop() : _select(_homeTab);
      },
      child: GuestTheme(
        child: GuestShell(
          selectedIndex: _selectedIndex,
          onTabSelected: _select,
          body: SvTabStack(
            index: _selectedIndex,
            children: <Widget>[
              _tab(
                _homeTab,
                GuestHomeScreen(
                  content: GuestHomeContentSource.approved,
                  onBookDemo: () => _bookDemo(),
                  onViewAllCourses: () => _select(_coursesTab),
                  onCourseSelected: (c) => _openCourse(c.id),
                  onOpenFaculty: () => _push(
                    const _FacultyPage(),
                    tab: _homeTab,
                    from: _homeTab,
                  ),
                  onSignIn: () => Navigator.of(context).push(
                    guestRoute<void>(
                      builder: (_) =>
                          SignInScreen(service: IdentityScope.of(context)),
                    ),
                  ),
                  onBranchSelected: (b) => _openBranch(b),
                  onOpenEvents: () => _select(_eventsTab),
                  onFinder: _openFinder,
                  onRiyaaz: _openRiyaaz,
                  onSwaraTaster: _openSwaras,
                  onGallery: () => _homePage(_gallery),
                  onFindBranch: () => _push(
                    const _BranchesPage(),
                    tab: _coursesTab,
                    from: _homeTab,
                  ),
                  onCommunity: () => _select(_communityTab),
                  onFaq: () => _homePage(_faq),
                  onCourseQuestions: () => _homePage(_courseQuestions),
                  onPrepareVisit: () => _homePage(_firstVisit),
                  onContact: () => _homePage(_contact),
                  onJourney: () => _select(_journeyTab),
                  onWatchPractise: () => _homePage(_watch),
                ),
              ),
              _tab(
                _coursesTab,
                CoursesScreen(
                  onBookDemo: () => _bookDemo(),
                  onCourseSelected: (c) => _openCourse(c.id),
                  detailBuilder: _courseDetail,
                  onBranchesSelected: () => _push(
                    const _BranchesPage(),
                    tab: _coursesTab,
                    from: _coursesTab,
                  ),
                ),
              ),
              // Canonical Figma "Guest · Events" (12723:1673) is the tab root (D98).
              _tab(
                _eventsTab,
                EventsScreen(
                  onBookDemo: () => _bookDemo(),
                  onCourseSelected: _openCourse,
                  onViewBranches: () => _push(
                    const _BranchesPage(),
                    tab: _coursesTab,
                    from: _eventsTab,
                  ),
                ),
              ),
              _tab(
                _communityTab,
                CommunityScreen(
                  onBookDemo: () => _bookDemo(),
                  onViewEvents: () => _select(_eventsTab),
                  onOpenMoments: () => _push(
                    _InfoPage(_gallery),
                    tab: _communityTab,
                    from: _communityTab,
                  ),
                  onGurus: () => _push(
                    const _FacultyPage(),
                    tab: _communityTab,
                    from: _communityTab,
                  ),
                  onCourses: () => _select(_coursesTab),
                  onWatchPractise: () => _push(
                    _InfoPage(_watch),
                    tab: _communityTab,
                    from: _communityTab,
                  ),
                ),
              ),
              _tab(
                _journeyTab,
                MyJourneyScreen(
                  onBookDemo: () => _bookDemo(),
                  onViewIntroduction: () => replayOnboarding(context),
                  links: JourneyLinks(
                    bookDemo: () => _bookDemo(),
                    home: () => _select(_homeTab),
                    courses: () => _select(_coursesTab),
                    events: () => _select(_eventsTab),
                    branches: () => _push(
                      const _BranchesPage(),
                      tab: _coursesTab,
                      from: _journeyTab,
                    ),
                    gurus: () => _push(
                      const _FacultyPage(),
                      tab: _journeyTab,
                      from: _journeyTab,
                    ),
                    moments: () => _push(
                      _InfoPage(_gallery),
                      tab: _journeyTab,
                      from: _journeyTab,
                    ),
                    faq: () => _push(
                      _InfoPage(_faq),
                      tab: _journeyTab,
                      from: _journeyTab,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
