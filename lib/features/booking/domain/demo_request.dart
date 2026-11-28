import 'package:flutter/foundation.dart';

/// Who the free demo class is for. A parent or guardian can book for a
/// child; the child's details are limited to a first name.
enum BookingFor { myself, myChild }

/// A preferred part of the day. Not a slot: the academy confirms the time.
enum PreferredTime {
  morning('Morning'),
  afternoon('Afternoon'),
  evening('Evening');

  const PreferredTime(this.label);
  final String label;
}

/// A guest's free demo class request. Holds only what the academy needs to
/// call back: course, branch, a contact name, a mobile number, an optional
/// preferred day and part of the day and, when booking for a child, the
/// child's first name. The preference is not availability; nothing is
/// scheduled until the academy confirms.
@immutable
class DemoRequest {
  const DemoRequest({
    required this.courseId,
    required this.branchId,
    required this.bookingFor,
    required this.contactName,
    required this.mobile,
    this.learnerFirstName,
    this.preferredDate,
    this.preferredTime,
  });

  final String courseId;
  final String branchId;
  final BookingFor bookingFor;

  /// The guest's own name (the parent/guardian when booking for a child).
  final String contactName;

  /// Normalised 10-digit Indian mobile number.
  final String mobile;
  final String? learnerFirstName;
  final DateTime? preferredDate;
  final PreferredTime? preferredTime;

  DemoRequest copyWith({
    String? courseId,
    String? branchId,
    DateTime? preferredDate,
    PreferredTime? preferredTime,
  }) => DemoRequest(
    courseId: courseId ?? this.courseId,
    branchId: branchId ?? this.branchId,
    bookingFor: bookingFor,
    contactName: contactName,
    mobile: mobile,
    learnerFirstName: learnerFirstName,
    preferredDate: preferredDate ?? this.preferredDate,
    preferredTime: preferredTime ?? this.preferredTime,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'courseId': courseId,
    'branchId': branchId,
    'bookingFor': bookingFor.name,
    'contactName': contactName,
    'mobile': mobile,
    'learnerFirstName': learnerFirstName,
    if (preferredDate case final DateTime d) 'preferredDate': isoDay(d),
    if (preferredTime case final PreferredTime t) 'preferredTime': t.name,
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

/// `YYYY-MM-DD` for a calendar day (the server's format).
String isoDay(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';
