import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// Typed views of the academy's Firestore records (shared by all roles).

typedef Json = Map<String, dynamic>;

List<String> _strings(Object? v) => List<String>.from(v as List? ?? const []);

@immutable
class StudentRecord {
  const StudentRecord({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.branchId,
    this.courseIds = const <String>[],
    this.guardianIds = const <String>[],
    this.synthetic = false,
  });

  factory StudentRecord.fromJson(String id, Json d) => StudentRecord(
    id: id,
    firstName: d['firstName'] as String? ?? '',
    lastName: d['lastName'] as String? ?? '',
    branchId: d['branchId'] as String? ?? '',
    courseIds: _strings(d['courseIds']),
    guardianIds: _strings(d['guardianIds']),
    synthetic: d['synthetic'] == true,
  );

  final String id;
  final String firstName;
  final String lastName;
  final String branchId;
  final List<String> courseIds;
  final List<String> guardianIds;
  final bool synthetic;

  String get fullName => '$firstName $lastName'.trim();
}

@immutable
class GuardianRecord {
  const GuardianRecord({
    required this.id,
    required this.displayName,
    required this.phone,
    required this.status,
    this.email,
    this.studentIds = const <String>[],
    this.synthetic = false,
    this.learner = false,
  });

  factory GuardianRecord.fromJson(String id, Json d) => GuardianRecord(
    id: id,
    displayName: d['displayName'] as String? ?? '',
    phone: d['phone'] as String? ?? '',
    email: d['email'] as String?,
    status: d['status'] as String? ?? 'invited',
    studentIds: _strings(d['studentIds']),
    synthetic: d['synthetic'] == true,
    learner: d['learner'] == true,
  );

  final String id;
  final String displayName;
  final String phone;
  final String? email;

  /// invited (not yet signed in) · active · disabled.
  final String status;
  final List<String> studentIds;
  final bool synthetic;

  /// The parent also learns at the academy (parent-learner, set by admin).
  final bool learner;
}

@immutable
class GuardianLink {
  const GuardianLink({
    required this.studentId,
    required this.guardianId,
    required this.relationship,
    this.consentVersion,
  });

  factory GuardianLink.fromJson(Json d) => GuardianLink(
    studentId: d['studentId'] as String? ?? '',
    guardianId: d['guardianId'] as String? ?? '',
    relationship: d['relationship'] as String? ?? '',
    consentVersion: (d['consent'] as Map?)?['version'] as String?,
  );

  final String studentId;
  final String guardianId;
  final String relationship;

  /// Approved consent version the guardian accepted; null = not given.
  final String? consentVersion;
}

/// Admission statuses and their allowed next steps (mirrors the server).
enum AdmissionStatus {
  enquiry('Enquiry'),
  demoScheduled('Demo scheduled'),
  applied('Applied'),
  followUp('Follow-up'),
  admitted('Admitted'),
  closed('Closed');

  const AdmissionStatus(this.label);
  final String label;

  String get wire => switch (this) {
    demoScheduled => 'demo_scheduled',
    followUp => 'follow_up',
    _ => name,
  };

  static AdmissionStatus parse(String? v) => values.firstWhere(
    (AdmissionStatus s) => s.wire == v,
    orElse: () => enquiry,
  );

  List<AdmissionStatus> get next => switch (this) {
    enquiry => const <AdmissionStatus>[demoScheduled, applied, closed],
    demoScheduled => const <AdmissionStatus>[applied, closed],
    applied => const <AdmissionStatus>[admitted, followUp, closed],
    followUp => const <AdmissionStatus>[applied, admitted, closed],
    admitted => const <AdmissionStatus>[],
    closed => const <AdmissionStatus>[enquiry],
  };
}

@immutable
class AdmissionRecord {
  const AdmissionRecord({
    required this.id,
    required this.courseId,
    required this.branchId,
    required this.status,
    this.label,
    this.studentId,
    this.demoRequestId,
    this.reference,
    this.request,
    this.history = const <(String, String?, String)>[],
  });

  factory AdmissionRecord.fromJson(String id, Json d) => AdmissionRecord(
    id: id,
    courseId: d['courseId'] as String? ?? '',
    branchId: d['branchId'] as String? ?? '',
    status: AdmissionStatus.parse(d['status'] as String?),
    label: d['label'] as String?,
    studentId: d['studentId'] as String?,
    demoRequestId: d['demoRequestId'] as String?,
    reference: d['reference'] as String?,
    request: (d['request'] as Map?)?.cast<String, Object?>(),
    history: <(String, String?, String)>[
      for (final Object? h in d['history'] as List? ?? const [])
        if (h is Map)
          (
            h['status'] as String? ?? '',
            h['note'] as String?,
            h['at'] as String? ?? '',
          ),
    ],
  );

  final String id;
  final String courseId;
  final String branchId;
  final AdmissionStatus status;

  /// Enquiry name when no student record exists yet.
  final String? label;

  /// Booking reference of the demo request it came from.
  final String? reference;

  /// What the family asked for (Stitch C01–C07), when they sent it.
  final Map<String, Object?>? request;
  final String? studentId;
  final String? demoRequestId;

  /// (status, note, ISO time) entries, oldest first.
  final List<(String, String?, String)> history;
}

@immutable
class EnquiryRecord {
  const EnquiryRecord({
    required this.id,
    required this.contactName,
    required this.mobile,
    required this.courseId,
    required this.branchId,
    required this.status,
    this.learnerFirstName,
    this.reference,
    this.visitStatus,
    this.visitDate,
    this.visitTime,
    this.visitBranchId,
    this.change,
  });

  factory EnquiryRecord.fromJson(String id, Json d) => EnquiryRecord(
    id: id,
    contactName: d['contactName'] as String? ?? '',
    mobile: d['mobile'] as String? ?? '',
    courseId: d['courseId'] as String? ?? '',
    branchId: d['branchId'] as String? ?? '',
    status: d['status'] as String? ?? 'new',
    learnerFirstName: d['learnerFirstName'] as String?,
    reference: d['reference'] as String?,
    visitStatus: (d['visit'] as Map?)?['status'] as String?,
    visitDate: (d['visit'] as Map?)?['date'] as String?,
    visitTime: (d['visit'] as Map?)?['time'] as String?,
    visitBranchId: (d['visit'] as Map?)?['branchId'] as String?,
    change: (d['changeRequest'] as Map?)?['kind'] as String?,
  );

  final String id;
  final String contactName;
  final String mobile;
  final String courseId;
  final String branchId;
  final String status;
  final String? learnerFirstName;

  /// The demo visit the branch confirmed (A02b): confirmed, completed or
  /// cancelled; date is YYYY-MM-DD.
  final String? visitStatus;
  final String? visitDate;
  final String? visitTime;
  final String? visitBranchId;

  /// The family's pending ask: reschedule or cancel.
  final String? change;

  /// Friendly booking reference made by the server (e.g. SMV-7KQ2MX).
  final String? reference;
}

@immutable
class StaffRecord {
  const StaffRecord({
    required this.uid,
    required this.displayName,
    required this.email,
    required this.role,
    required this.status,
    this.branches = const <String>[],
  });

  factory StaffRecord.fromJson(String uid, Json d) => StaffRecord(
    uid: uid,
    displayName: d['displayName'] as String? ?? '',
    email: d['email'] as String? ?? '',
    role: d['role'] as String? ?? '',
    status: d['status'] as String? ?? 'invited',
    branches: _strings(d['branches']),
  );

  final String uid;
  final String displayName;
  final String email;
  final String role;
  final String status;
  final List<String> branches;
}

@immutable
class AuditEntry {
  const AuditEntry({
    required this.action,
    required this.actorRole,
    required this.targetType,
    required this.targetId,
    this.at,
  });

  factory AuditEntry.fromJson(Json d) => AuditEntry(
    action: d['action'] as String? ?? '',
    actorRole: d['actorRole'] as String? ?? '',
    targetType: d['targetType'] as String? ?? '',
    targetId: d['targetId'] as String? ?? '',
    at: (d['at'] as Timestamp?)?.toDate(),
  );

  final String action;
  final String actorRole;
  final String targetType;
  final String targetId;
  final DateTime? at;
}

/// A family's make-up class request waiting for the branch (AE04/AE05).
@immutable
class MakeupRequest {
  const MakeupRequest({
    required this.id,
    required this.studentName,
    required this.branchId,
    required this.className,
    required this.date,
    required this.startTime,
    required this.missedDate,
  });

  factory MakeupRequest.fromJson(String id, Json d) => MakeupRequest(
    id: id,
    studentName: d['studentName'] as String? ?? 'Student',
    branchId: d['branchId'] as String? ?? '',
    className: d['className'] as String? ?? 'Class',
    date: d['date'] as String? ?? '',
    startTime: d['startTime'] as String? ?? '',
    missedDate: d['missedDate'] as String? ?? '',
  );

  final String id;
  final String studentName;
  final String branchId;
  final String className;

  /// The make-up class, YYYY-MM-DD and HH:MM.
  final String date;
  final String startTime;

  /// The class the student missed.
  final String missedDate;
}
