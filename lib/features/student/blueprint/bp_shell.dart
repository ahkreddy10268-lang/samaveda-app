import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/sound/sound_port.dart';

import '../../../core/widgets/detail_page.dart' show confirm;
import 'bp_home.dart';
import 'bp_kit.dart';
import 'bp_tabs.dart';
import 'student_stitch_tabs.dart';
import 'student_data.dart';
import '../../../design_system/design_system.dart';

/// Data and actions for every Student blueprint screen.
class StudentScope extends InheritedWidget {
  const StudentScope({
    super.key,
    required this.data,
    required this.onSignOut,
    required this.selectTab,
    required super.child,
    this.accountId = 'preview',
    this.studentId,
  });

  final StudentData data;

  /// The academy's student record id (real accounts only).
  final String? studentId;

  /// Keys what this phone stores for the student (the practice log).
  final String accountId;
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

/// Asks before signing out.
Future<void> bpSignOut(BuildContext context) async {
  final StudentScope scope = StudentScope.of(context);
  final bool ok = await confirm(
    context,
    title: 'Sign Out of SaMaVeDa?',
    message:
        'You’ll need your registered mobile number and a one-time code to '
        'sign in again on this phone.',
    action: 'Sign out',
  );
  if (ok) scope.onSignOut();
}

/// The Student app: canonical tabs Home · Learning · Practice · Growth · Me
/// (D87, Figma section 04). Schedule, attendance and notifications are
/// pages reached from Home and Me. Android Back on another tab returns Home.
class StudentShell extends StatefulWidget {
  const StudentShell({
    super.key,
    required this.data,
    required this.onSignOut,
    this.accountId = 'preview',
    this.studentId,
  });

  final StudentData data;
  final VoidCallback onSignOut;
  final String accountId;
  final String? studentId;

  static const int home = 0;
  static const int learning = 1;
  static const int practice = 2;
  static const int growth = 3;
  static const int me = 4;

  @override
  State<StudentShell> createState() => _StudentShellState();
}

class _StudentShellState extends State<StudentShell> {
  int _index = 0;

  void _select(int i) {
    if (_index == StudentShell.practice && i != _index) Sound.stopDrone();
    setState(() => _index = i);
  }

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
    accountId: widget.accountId,
    studentId: widget.studentId,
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
            DashboardHome(),
            LearningTab(),
            PracticeTab(),
            GrowthTab(),
            MeTab(),
          ],
        ),
        bottomNavigationBar: BpNavBar(index: _index, onSelected: _select),
      ),
    ),
  );
}
