import 'dart:async';

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/detail_page.dart' show confirm;
import '../../student/blueprint/bp_kit.dart';
import '../data/class_repository.dart';
import 'teacher_data.dart';
import 'tp_more.dart';
import 'tp_screens.dart';
import '../../../design_system/design_system.dart';

/// Data and actions for every Teacher Experience screen.
class TeacherScope extends InheritedWidget {
  const TeacherScope({
    super.key,
    required this.data,
    required this.onSignOut,
    required this.selectTab,
    required super.child,
    this.classes,
    this.uid = '',
    this.roster,
    this.branches = const <String>[],
  });

  final TeacherData data;
  final VoidCallback onSignOut;
  final ValueChanged<int> selectTab;

  /// Real class records (D90); null in preview builds and without a backend.
  final ClassRepository? classes;
  final String uid;

  /// Students assigned to this teacher, by id (null until loaded).
  final Map<String, RosterStudent>? roster;

  /// Branch ids from the teacher's account claims.
  final List<String> branches;

  /// Pages pushed on the app navigator sit above the shell, so they fall
  /// back to the shell's registered scope.
  // ponytail: one Teacher shell at a time; use a nested navigator if that changes.
  static TeacherScope? active;

  static TeacherScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TeacherScope>() ?? active!;

  @override
  bool updateShouldNotify(TeacherScope old) =>
      data != old.data || roster != old.roster || classes != old.classes;
}

/// Pushes a Teacher page.
void tpOpen(BuildContext context, Widget page) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

/// Runs an action that needs teaching data or a backend. Preview builds
/// walk the Figma flow ([simulate]); real accounts never fake success and
/// are told why the action is unavailable (same rule as Student, D65).
Future<void> tpAct(
  BuildContext context, {
  required String action,
  required VoidCallback simulate,
  String reason =
      'It opens once the academy assigns your classes and students.',
}) async {
  if (TeacherScope.of(context).data.synthetic) return simulate();
  await showBpDialog(
    context,
    icon: LucideIcons.info,
    title: 'Not available yet',
    message: '$action is not available yet. $reason',
    confirm: 'OK',
  );
}

/// Asks before signing out.
Future<void> tpSignOut(BuildContext context) async {
  final TeacherScope scope = TeacherScope.of(context);
  final bool ok = await confirm(
    context,
    title: 'Sign Out of SaMaVeDa?',
    message:
        'You will return to the public app. Sign in again with your work '
        'email to open your teaching workspace.',
    action: 'Sign out',
  );
  if (ok) scope.onSignOut();
}

/// The Teacher app (Figma page "Teacher Experience", D79): bottom
/// navigation Dashboard · Students · Schedule · Messages · Profile
/// (component `BottomNavigation` `12459:392`). Android Back on another tab
/// returns to the Dashboard.
class TeacherShell extends StatefulWidget {
  const TeacherShell({
    super.key,
    required this.data,
    required this.onSignOut,
    this.classes,
    this.uid = '',
    this.branches = const <String>[],
  });

  final TeacherData data;
  final VoidCallback onSignOut;
  final ClassRepository? classes;
  final String uid;
  final List<String> branches;

  // Canonical T01–T12 (D86); the archived names point at the same tabs.
  static const int today = 0;
  static const int calendar = 1;
  static const int students = 2;
  static const int families = 3;
  static const int more = 4;
  static const int dashboard = today;
  static const int schedule = calendar;
  static const int messages = families;

  static const List<(IconData, String)> tabs = <(IconData, String)>[
    (LucideIcons.sun, 'Today'),
    (LucideIcons.calendar, 'Calendar'),
    (LucideIcons.users, 'Students'),
    (LucideIcons.messagesSquare, 'Families'),
    (LucideIcons.ellipsis, 'More'),
  ];

  @override
  State<TeacherShell> createState() => _TeacherShellState();
}

class _TeacherShellState extends State<TeacherShell> {
  int _index = 0;
  Map<String, RosterStudent>? _roster;
  StreamSubscription<Map<String, RosterStudent>>? _rosterSub;

  void _select(int i) => setState(() => _index = i);

  @override
  void initState() {
    super.initState();
    _rosterSub = widget.classes
        ?.roster(widget.uid)
        .listen(
          (Map<String, RosterStudent> r) => setState(() => _roster = r),
          onError: (Object _) {}, // Names fall back to "Student".
        );
  }

  @override
  void dispose() {
    _rosterSub?.cancel();
    TeacherScope.active = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TeacherScope.active = TeacherScope(
    data: widget.data,
    onSignOut: widget.onSignOut,
    classes: widget.classes,
    uid: widget.uid,
    roster: _roster,
    branches: widget.branches,
    // From a pushed page (e.g. Teacher Workspace) return to the tabs first.
    selectTab: (int i) {
      Navigator.of(context).popUntil((Route<dynamic> r) => r.isFirst);
      _select(i);
    },
    child: PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (bool didPop, _) {
        if (!didPop) _select(0);
      },
      child: Scaffold(
        backgroundColor: Bp.canvas,
        body: SvTabStack(
          index: _index,
          children: const <Widget>[
            TeacherDashboard(),
            TodaySchedule(),
            MyStudents(),
            AllConversations(),
            TeacherMore(),
          ],
        ),
        bottomNavigationBar: BpNavBar(
          index: _index,
          onSelected: _select,
          entries: TeacherShell.tabs,
        ),
      ),
    ),
  );
}
