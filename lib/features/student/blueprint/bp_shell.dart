import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/detail_page.dart' show confirm;
import 'bp_attendance.dart';
import 'bp_home.dart';
import 'bp_kit.dart';
import 'bp_notifications.dart';
import 'bp_profile.dart';
import 'student_data.dart';

/// Data and actions for every Student blueprint screen.
class StudentScope extends InheritedWidget {
  const StudentScope({
    super.key,
    required this.data,
    required this.onSignOut,
    required this.selectTab,
    required super.child,
  });

  final StudentData data;
  final VoidCallback onSignOut;
  final ValueChanged<int> selectTab;

  /// The signed-in student's scope. Pages pushed on the app navigator sit
  /// above the shell, so they fall back to the shell's registered scope.
  // ponytail: one Student shell at a time; use a nested navigator if that changes.
  static StudentScope? active;

  static StudentScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<StudentScope>() ?? active!;

  @override
  bool updateShouldNotify(StudentScope old) => data != old.data;
}

/// Pushes a blueprint page.
void bpOpen(BuildContext context, Widget page) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

/// Runs a blueprint action that needs a backend (pay, submit, enable …).
/// Preview builds walk the Figma flow with synthetic results ([simulate]);
/// real builds never fake success and say the action is not available yet
/// (owner decision 2026-11-27, D65).
Future<void> bpAct(
  BuildContext context, {
  required String action,
  required VoidCallback simulate,
}) async {
  if (StudentScope.of(context).data.synthetic) return simulate();
  await showBpDialog(
    context,
    icon: LucideIcons.info,
    title: 'Not available yet',
    message:
        '$action is not available in the app yet. Please contact your '
        'branch for help.',
    confirm: 'OK',
  );
}

/// Asks before signing out (blueprint "Log Out" / "Confirm Logout").
Future<void> bpSignOut(BuildContext context) async {
  final StudentScope scope = StudentScope.of(context);
  final bool ok = await confirm(
    context,
    title: 'Log out?',
    message:
        'You will return to the public app. Sign in again to see '
        'your classes.',
    action: 'Log Out',
  );
  if (ok) scope.onSignOut();
}

/// The Student app: blueprint bottom nav Home · Progress · Schedule ·
/// Messages · Profile (D64). Tab roots: Dashboard / Home, Attendance /
/// Overview, Attendance / Week View, Notifications / Center, Profile /
/// Personal Info. Android Back on another tab returns to Home.
class StudentShell extends StatefulWidget {
  const StudentShell({super.key, required this.data, required this.onSignOut});

  final StudentData data;
  final VoidCallback onSignOut;

  static const int home = 0;
  static const int progress = 1;
  static const int schedule = 2;
  static const int messages = 3;
  static const int profile = 4;

  @override
  State<StudentShell> createState() => _StudentShellState();
}

class _StudentShellState extends State<StudentShell> {
  int _index = 0;

  void _select(int i) => setState(() => _index = i);

  @override
  void dispose() {
    StudentScope.active = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => StudentScope.active = StudentScope(
    data: widget.data,
    onSignOut: widget.onSignOut,
    selectTab: _select,
    child: PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (bool didPop, _) {
        if (!didPop) _select(0);
      },
      child: Scaffold(
        backgroundColor: Bp.canvas,
        body: IndexedStack(
          index: _index,
          children: const <Widget>[
            DashboardHome(),
            AttendanceOverview(tabRoot: true),
            AttendanceWeekView(tabRoot: true),
            NotificationsCenter(tabRoot: true),
            PersonalInfo(tabRoot: true),
          ],
        ),
        bottomNavigationBar: BpNavBar(index: _index, onSelected: _select),
      ),
    ),
  );
}
