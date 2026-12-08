import 'package:material_ui/material_ui.dart';

import '../../../core/preview/preview_mode.dart';
import '../../identity/domain/session.dart';
import '../blueprint/teacher_data.dart';
import '../blueprint/tp_shell.dart';
import '../data/class_repository.dart';

/// Signed-in teacher: the Figma page "Teacher Experience" (`12252:6970`)
/// implemented frame for frame (owner request 2026-11-28, D79; supersedes
/// the Blueprint v2 teacher tabs of D78). Debug preview builds show the
/// frames' sample as synthetic data; real accounts show only their own
/// data and the frames' empty states until the academy assigns teaching
/// (decision 5).
class TeacherHome extends StatelessWidget {
  const TeacherHome({
    super.key,
    required this.session,
    required this.onSignOut,
    this.data,
    this.classes,
  });

  final ActiveSession session;
  final VoidCallback onSignOut;

  /// Overrides the data source (tests).
  final TeacherData? data;

  /// Real class records (D90); null in preview builds.
  final ClassRepository? classes;

  static TeacherData dataFor(
    ActiveSession session, {
    bool preview = PreviewMode.enabled,
  }) => preview ? TeacherData.preview : TeacherData.forAccount(session.label);

  @override
  Widget build(BuildContext context) => TeacherShell(
    data: data ?? dataFor(session),
    onSignOut: onSignOut,
    classes: classes,
    uid: session.uid,
    branches: session.branches,
  );
}
