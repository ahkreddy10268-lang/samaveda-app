import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';

import 'package:flutter/foundation.dart';

import '../../../core/backend/backend.dart';
import '../../../core/backend/offline.dart';
import '../../identity/domain/session.dart';
import '../../family/family_repository.dart' show Fee;
import 'academy_records.dart';

/// A refused or failed backend action, with a message safe to show.
class AcademyFailure implements Exception {
  const AcademyFailure(this.message, {this.code});
  final String message;
  final String? code;

  /// The server wants a fresh sign-in before this privileged action.
  bool get needsReauth => message == 'reauth-required';

  @override
  String toString() => message;
}

/// Academy records for administrative and family screens.
///
/// Reads are Firestore queries the security rules allow for the session's
/// role; every write is a Cloud Function that re-checks the caller.
class AcademyRepository {
  AcademyRepository({
    FirebaseFirestore? firestore,
    FirebaseFunctions? functions,
  }) : _db = firestore ?? FirebaseFirestore.instance,
       _fn = functions ?? Backend.functions;

  final FirebaseFirestore _db;
  final FirebaseFunctions _fn;

  /// Admins see everything; branch staff only their branches.
  Query<Json> _scoped(
    String collection,
    ActiveSession s, {
    String field = 'branchId',
  }) {
    final Query<Json> q = _db.collection(collection);
    return s.role == AppRole.admin ? q : q.where(field, whereIn: s.branches);
  }

  final SavedDataTracker _saved = SavedDataTracker();

  /// True while the lists on screen come from the phone's saved copy because
  /// the server can't be reached (M06). Read-only (D89).
  ValueListenable<bool> get showingSavedData => _saved.showing;

  Stream<List<T>> _list<T>(Query<Json> q, T Function(String, Json) map) =>
      _saved
          .track(
            q.snapshots(includeMetadataChanges: true),
            (QuerySnapshot<Json> s) => s.metadata.isFromCache,
          )
          .map(
            (QuerySnapshot<Json> s) => <T>[
              for (final QueryDocumentSnapshot<Json> d in s.docs)
                map(d.id, d.data()),
            ],
          );

  // ------------------------------------------------------------------ reads

  Stream<List<StudentRecord>> students(ActiveSession s) =>
      _list(_scoped('students', s), StudentRecord.fromJson);

  Stream<List<GuardianRecord>> guardians(ActiveSession s) => _list(
    s.role == AppRole.admin
        ? _db.collection('guardians')
        : _db
              .collection('guardians')
              .where('branchIds', arrayContainsAny: s.branches),
    GuardianRecord.fromJson,
  );

  Stream<List<GuardianLink>> linksForStudent(
    ActiveSession s,
    String studentId,
  ) => _list(
    _scoped('guardianLinks', s).where('studentId', isEqualTo: studentId),
    (_, Json d) => GuardianLink.fromJson(d),
  );

  Stream<List<AdmissionRecord>> admissions(ActiveSession s) =>
      _list(_scoped('admissions', s), AdmissionRecord.fromJson);

  Stream<List<EnquiryRecord>> enquiries(ActiveSession s) => _list(
    _scoped('demoRequests', s).where('status', isEqualTo: 'new'),
    EnquiryRecord.fromJson,
  );

  Stream<List<StaffRecord>> staff() => _list(
    _db
        .collection('users')
        .where('role', whereIn: <String>['admin', 'staff', 'teacher']),
    StaffRecord.fromJson,
  );

  Stream<List<AuditEntry>> audit() => _list(
    _db.collection('auditLogs').orderBy('at', descending: true).limit(50),
    (_, Json d) => AuditEntry.fromJson(d),
  );

  /// A guardian's linked children (rules allow only these).
  Stream<List<StudentRecord>> childrenOf(String guardianId) => _list(
    _db.collection('students').where('guardianIds', arrayContains: guardianId),
    StudentRecord.fromJson,
  );

  /// Whether the signed-in parent is also a learner (their own record).
  Stream<bool> guardianIsLearner(String guardianId) => _db
      .doc('guardians/$guardianId')
      .snapshots()
      .map((DocumentSnapshot<Json> d) => d.data()?['learner'] == true);

  /// A guardian's own links (relationship and consent per child). Filtered
  /// by guardianId so the query matches the rules.
  Stream<List<GuardianLink>> linksOfGuardian(String guardianId) => _list(
    _db.collection('guardianLinks').where('guardianId', isEqualTo: guardianId),
    (_, Json d) => GuardianLink.fromJson(d),
  );

  /// Make-up requests waiting for a decision, soonest class first.
  Stream<List<MakeupRequest>> makeupRequests(ActiveSession s) => _list(
    _scoped('makeupRequests', s).where('status', isEqualTo: 'requested'),
    MakeupRequest.fromJson,
  ).map((List<MakeupRequest> l) => l..sort((a, b) => a.date.compareTo(b.date)));

  /// Fees at the caller's branches (AE06).
  Stream<List<Fee>> fees(ActiveSession s) =>
      _list(_scoped('invoices', s).limit(300), Fee.fromJson);

  // ----------------------------------------------------------------- writes

  Future<Json> _call(String name, Json data) async {
    try {
      final HttpsCallableResult<dynamic> r = await _fn
          .httpsCallable(name)
          .call(data);
      return Map<String, dynamic>.from(
        r.data as Map? ?? const <String, dynamic>{},
      );
    } on FirebaseFunctionsException catch (e) {
      debugPrint('[$name] ${e.code}: ${e.message}');
      throw AcademyFailure(e.message ?? 'Something went wrong.', code: e.code);
    } catch (e) {
      debugPrint('[$name] $e');
      throw AcademyFailure(
        "Couldn't reach the academy server. Try again.",
        code: isOfflineError(e) ? 'unavailable' : null,
      );
    }
  }

  /// Until approved consent exists the server accepts synthetic records
  /// only; the app says so on every form.
  static const bool syntheticOnly = true;

  Future<String> createStudent({
    required String firstName,
    required String lastName,
    required String branchId,
    required List<String> courseIds,
  }) async =>
      (await _call('createStudent', <String, dynamic>{
            'firstName': firstName,
            'lastName': lastName,
            'branchId': branchId,
            'courseIds': courseIds,
            'synthetic': syntheticOnly,
          }))['studentId']
          as String;

  Future<String> createGuardian({
    required String displayName,
    required String phoneE164,
    String? email,
  }) async =>
      (await _call('createGuardian', <String, dynamic>{
            'displayName': displayName,
            'phone': phoneE164,
            'email': ?email,
            'synthetic': syntheticOnly,
          }))['guardianId']
          as String;

  Future<void> linkGuardian(
    String studentId,
    String guardianId,
    String relationship,
  ) => _call('linkGuardian', <String, dynamic>{
    'studentId': studentId,
    'guardianId': guardianId,
    'relationship': relationship,
  });

  Future<void> unlinkGuardian(String studentId, String guardianId) => _call(
    'unlinkGuardian',
    <String, dynamic>{'studentId': studentId, 'guardianId': guardianId},
  );

  Future<String> createAdmission({
    required String courseId,
    required String branchId,
    String? studentId,
    String? demoRequestId,
  }) async =>
      (await _call('createAdmission', <String, dynamic>{
            'courseId': courseId,
            'branchId': branchId,
            'studentId': ?studentId,
            'demoRequestId': ?demoRequestId,
          }))['admissionId']
          as String;

  Future<void> moveAdmission(
    String admissionId,
    AdmissionStatus status, {
    String? note,
    String? studentId,
  }) => _call('updateAdmissionStatus', <String, dynamic>{
    'admissionId': admissionId,
    'status': status.wire,
    'note': ?note,
    'studentId': ?studentId,
  });

  /// Returns the set-password link (emulator only; production emails it).
  Future<String?> inviteStaff({
    required String email,
    required String displayName,
    required String role,
    required List<String> branchIds,
  }) async =>
      (await _call('inviteStaff', <String, dynamic>{
            'email': email,
            'displayName': displayName,
            'role': role,
            'branchIds': branchIds,
          }))['link']
          as String?;

  /// AE05: confirm or decline a make-up, with an optional note to the family.
  Future<void> decideMakeup(
    String requestId, {
    required bool confirm,
    String? note,
  }) => _call('decideMakeup', <String, dynamic>{
    'requestId': requestId,
    'action': confirm ? 'confirm' : 'decline',
    'note': note,
  });

  /// One month's fee for a student; amounts in paise.
  Future<void> createInvoice({
    required String studentId,
    required String period,
    required int amountPaise,
    required String dueDate,
    String? label,
  }) => _call('createInvoice', <String, dynamic>{
    'studentId': studentId,
    'period': period,
    'amountPaise': amountPaise,
    'dueDate': dueDate,
    'label': label,
  });

  /// AE07: a payment taken at the desk. [method] is cash, card or upiAtDesk.
  Future<void> recordDeskPayment(
    String invoiceId, {
    required String method,
    String? paidBy,
    String? upiRef,
  }) => _call('recordDeskPayment', <String, dynamic>{
    'invoiceId': invoiceId,
    'method': method,
    'paidBy': paidBy,
    'upiRef': upiRef,
  });

  /// P10/P12, admins only: accept a family's payment claim (issues the
  /// receipt) or reject it with a [reason] the family sees.
  Future<void> decidePaymentClaim(
    String invoiceId, {
    required bool accept,
    String? reason,
  }) => _call('decidePaymentClaim', <String, dynamic>{
    'invoiceId': invoiceId,
    'accept': accept,
    'reason': reason,
  });

  /// Admin only: marks a parent as also a learner.
  Future<void> setGuardianLearner(String guardianId, {required bool learner}) =>
      _call('setGuardianLearner', <String, dynamic>{
        'guardianId': guardianId,
        'learner': learner,
      });

  /// A02b: confirms the demo visit the family sees (G47).
  Future<void> scheduleDemoVisit(
    String demoRequestId, {
    required String branchId,
    required String date,
    required String time,
  }) => _call('scheduleDemoVisit', <String, dynamic>{
    'demoRequestId': demoRequestId,
    'branchId': branchId,
    'date': date,
    'time': time,
  });

  /// After the visit: completed (opens admission for the family) or
  /// cancelled.
  Future<void> setDemoVisitStatus(String demoRequestId, String status) => _call(
    'setDemoVisitStatus',
    <String, dynamic>{'demoRequestId': demoRequestId, 'status': status},
  );

  /// Within 24 hours; the receipt is voided.
  Future<void> undoPayment(String paymentId) =>
      _call('undoPayment', <String, dynamic>{'paymentId': paymentId});

  Future<void> setDisabled(String uid, {required bool disabled}) => _call(
    'setAccountDisabled',
    <String, dynamic>{'uid': uid, 'disabled': disabled},
  );
}
