import 'package:material_ui/material_ui.dart';

import '../../../core/theme/guest_theme.dart';

import '../../../core/backend/backend.dart';
import '../data/demo_request_repository.dart';
import '../data/functions_demo_request_repository.dart';
import 'book_demo_screen.dart';

/// Opens Book Your Demo, pre-selecting a course or branch when known.
void openDemoBooking(
  NavigatorState nav, {
  String? courseId,
  String? branchId,
}) => nav.push(
  guestRoute<void>(
    builder: (_) => DemoRequestScreen(
      courseId: courseId,
      branchId: branchId,
      repository: Backend.enabled
          ? const FunctionsDemoRequestRepository()
          : const UnconnectedDemoRequestRepository(),
    ),
  ),
);
