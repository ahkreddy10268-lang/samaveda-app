import 'package:material_ui/material_ui.dart';

import '../../../core/preview/preview_mode.dart';
import '../../identity/data/preview_identity_service.dart';
import '../../identity/domain/session.dart';
import '../blueprint/bp_shell.dart';
import '../blueprint/student_data.dart';

/// Signed-in student: the Figma "AcademyOS — Student Experience v1.0 •
/// Product Blueprint" implemented faithfully (D64). Debug preview builds
/// show the blueprint's sample data as synthetic data; real builds show
/// only the account's own records and the blueprint's empty states (D65).
class StudentHome extends StatelessWidget {
  const StudentHome({
    super.key,
    required this.session,
    required this.onSignOut,
    this.data,
  });

  final ActiveSession session;
  final VoidCallback onSignOut;

  /// Overrides the data source (tests).
  final StudentData? data;

  /// Which data a session sees: in debug preview, the Fresh or Established
  /// synthetic student chosen by the preview account (D71); otherwise only
  /// the account's own data.
  static StudentData dataFor(
    ActiveSession session, {
    bool preview = PreviewMode.enabled,
  }) => preview
      ? (session.studentId == PreviewIdentityService.freshStudentId
            ? StudentData.fresh
            : StudentData.established)
      : StudentData.forAccount(session.label);

  @override
  Widget build(BuildContext context) => StudentShell(
    data: data ?? dataFor(session),
    onSignOut: onSignOut,
    accountId: session.uid,
    studentId: session.studentId,
  );
}
