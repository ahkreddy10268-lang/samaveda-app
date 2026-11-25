import 'package:flutter/foundation.dart';

/// Who the free demo class is for. A parent or guardian can book for a
/// child; the child's details are limited to a first name.
enum BookingFor { myself, myChild }

/// A guest's free demo class request. Holds only what the academy needs to
/// call back: course, branch, a contact name, a mobile number and, when
/// booking for a child, the child's first name. No dates or times: real
/// availability is not connected yet.
@immutable
class DemoRequest {
  const DemoRequest({
    required this.courseId,
    required this.branchId,
    required this.bookingFor,
    required this.contactName,
    required this.mobile,
    this.learnerFirstName,
  });

  final String courseId;
  final String branchId;
  final BookingFor bookingFor;

  /// The guest's own name (the parent/guardian when booking for a child).
  final String contactName;

  /// Normalised 10-digit Indian mobile number.
  final String mobile;
  final String? learnerFirstName;

  Map<String, Object?> toJson() => <String, Object?>{
    'courseId': courseId,
    'branchId': branchId,
    'bookingFor': bookingFor.name,
    'contactName': contactName,
    'mobile': mobile,
    'learnerFirstName': learnerFirstName,
  };
}

/// Outcome of sending a [DemoRequest]. Only [DemoRequestSubmitted] may be
/// shown to the guest as "sent".
sealed class SubmissionResult {
  const SubmissionResult();
}

/// The backend durably stored the request and returned its reference.
class DemoRequestSubmitted extends SubmissionResult {
  const DemoRequestSubmitted(this.reference);
  final String reference;
}

/// No backend is connected: nothing was sent or stored.
class DemoRequestNotConnected extends SubmissionResult {
  const DemoRequestNotConnected();
}

/// The backend was reached but the request was not stored.
class DemoRequestFailed extends SubmissionResult {
  const DemoRequestFailed();
}
