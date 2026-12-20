import 'package:flutter/foundation.dart';

import '../../booking/data/last_request_store.dart';
import '../../booking/domain/demo_request.dart';

/// A demo visit the academy confirmed (Stitch G47).
@immutable
class ConfirmedVisit {
  const ConfirmedVisit({
    required this.date,
    required this.time,
    required this.branchId,
    required this.status,
  });

  static ConfirmedVisit? fromJson(Object? j) => j is Map
      ? ConfirmedVisit(
          date: DateTime.parse('${j['date']}'),
          time: '${j['time']}',
          branchId: '${j['branchId']}',
          status: '${j['status']}',
        )
      : null;

  final DateTime date;
  final String time;
  final String branchId;

  /// confirmed, completed or cancelled.
  final String status;
}

/// A guest's pending ask to move or cancel a visit (Stitch G48/G48b).
@immutable
class VisitChange {
  const VisitChange({
    required this.kind,
    this.branchId,
    this.day,
    this.time,
    this.reason,
  });

  static VisitChange? fromJson(Object? j) => j is Map
      ? VisitChange(
          kind: '${j['kind']}',
          branchId: j['branchId'] as String?,
          day: j['day'] as String?,
          time: j['time'] as String?,
          reason: j['reason'] as String?,
        )
      : null;

  /// reschedule or cancel.
  final String kind;
  final String? branchId;
  final String? day;
  final String? time;
  final String? reason;

  bool get isCancel => kind == 'cancel';
}

/// The journey stages shown on the status timeline (Stitch G46).
const List<String> journeyStages = <String>[
  'Demo Requested',
  'Demo Scheduled',
  'Demo Completed',
  'Admission Review',
  'Admission Approved',
  'First Payment Pending',
  'Payment Awaiting Verification',
  'Payment Confirmed',
  'Activation Pending',
  'Account Active',
  'Classes Underway',
];

/// A demo request as the guest may see it: from the academy after mobile
/// verification ([verified]), or the reference and choices kept on this
/// device ([GuestRequest.local]), which holds no name or number.
@immutable
class GuestRequest {
  const GuestRequest({
    required this.reference,
    required this.courseId,
    required this.verified,
    this.createdAt,
    this.mode = LearningMode.inPerson,
    this.branchId,
    this.bookingFor,
    this.contactName,
    this.learnerName,
    this.learnerAge,
    this.email,
    this.message,
    this.mobile,
    this.preference,
    this.preferredDays = const <String>[],
    this.preferredSlot,
    this.visit,
    this.change,
    this.admissionStatus,
    this.admissionNote,
  });

  factory GuestRequest.local(SentRequest r) => GuestRequest(
    reference: r.reference,
    courseId: r.courseId,
    verified: false,
    createdAt: r.sentAt,
    mode: r.branchId == null ? LearningMode.online : LearningMode.inPerson,
    branchId: r.branchId,
    preference: r.preference,
  );

  factory GuestRequest.fromJson(Map<String, Object?> j) {
    final BookingFor? who = BookingFor.values
        .where((BookingFor b) => b.name == j['bookingFor'])
        .firstOrNull;
    final List<String> days = <String>[
      for (final Object? d in j['preferredDays'] as List? ?? const <Object?>[])
        '$d',
    ];
    final PreferredTime? part = PreferredTime.values
        .where((PreferredTime t) => t.name == j['preferredTime'])
        .firstOrNull;
    final String? branch = j['branchId'] as String?;
    final DemoRequest asRequest = DemoRequest(
      courseId: '${j['courseId']}',
      mode: branch == null ? LearningMode.online : LearningMode.inPerson,
      bookingFor: who ?? BookingFor.myself,
      contactName: '',
      mobile: '',
      preferredDays: days,
      preferredSlot: j['preferredSlot'] as String?,
      preferredTime: part,
    );
    final String mobile = '${j['mobile'] ?? ''}';
    return GuestRequest(
      reference: '${j['reference']}',
      courseId: '${j['courseId']}',
      verified: true,
      createdAt: DateTime.tryParse('${j['createdAt']}'),
      mode: asRequest.mode,
      branchId: branch,
      bookingFor: who,
      contactName: j['contactName'] as String?,
      learnerName: who == BookingFor.myself
          ? j['contactName'] as String?
          : j['learnerFirstName'] as String?,
      learnerAge: (j['learnerAge'] as num?)?.toInt(),
      email: j['email'] as String?,
      message: j['message'] as String?,
      mobile: mobile.isEmpty
          ? null
          : mobile.startsWith('+')
          ? mobile
          : '+91 ${mobile.substring(0, 5)} ${mobile.substring(5)}',
      preference: preferenceLine(asRequest),
      preferredDays: days,
      preferredSlot: asRequest.preferredSlot,
      visit: ConfirmedVisit.fromJson(j['visit']),
      change: VisitChange.fromJson(j['changeRequest']),
      admissionStatus: j['admissionStatus'] as String?,
      admissionNote: j['admissionNote'] as String?,
    );
  }

  final String reference;
  final String courseId;
  final bool verified;
  final DateTime? createdAt;
  final LearningMode mode;
  final String? branchId;
  final BookingFor? bookingFor;
  final String? contactName;
  final String? learnerName;
  final int? learnerAge;
  final String? email;
  final String? message;
  final String? mobile;

  /// "Saturday · 3:00 PM" or "Sat, Sun · Evening".
  final String? preference;
  final List<String> preferredDays;
  final String? preferredSlot;
  final ConfirmedVisit? visit;
  final VisitChange? change;
  final String? admissionStatus;

  /// The academy's latest note: what it needs (follow-up) or why it closed.
  final String? admissionNote;

  /// Index into [journeyStages] of the current stage.
  int get stage {
    switch (admissionStatus) {
      case 'admitted':
        return 4;
      case 'applied' || 'follow_up':
        return 3;
    }
    return switch (visit?.status) {
      'completed' => 2,
      'confirmed' => 1,
      _ => 0,
    };
  }

  /// One line for the current status.
  String get statusLabel {
    if (admissionStatus == 'closed') return 'Request Closed by the Academy';
    if (admissionStatus == 'follow_up') return 'Academy Follow-up Required';
    if (change case final VisitChange c) {
      return c.isCancel
          ? 'Cancellation Requested — Awaiting Academy'
          : 'Reschedule Requested — Awaiting Academy';
    }
    if (visit?.status == 'cancelled') return 'Demo Visit Cancelled';
    return switch (stage) {
      4 => 'Admission Approved',
      3 => 'Admission Under Review',
      2 => 'Demo Visit Completed',
      1 => 'Demo Visit Confirmed',
      _ => 'Request Received — Awaiting Academy Review',
    };
  }
}
