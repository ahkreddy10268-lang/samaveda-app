import 'package:flutter/foundation.dart';

import '../../identity/data/preview_identity_service.dart';
import '../../identity/domain/session.dart';
import '../../family/family_repository.dart' show Fee;
import 'academy_records.dart';
import 'academy_repository.dart';

/// Read-only synthetic records for local preview mode. Never touches
/// Firestore or Cloud Functions; every write is refused, so nothing in
/// preview can look like it succeeded.
class PreviewAcademyRepository implements AcademyRepository {
  const PreviewAcademyRepository();

  /// Preview data never comes from a server, so it is never "saved data".
  @override
  ValueListenable<bool> get showingSavedData => _never;
  static final ValueNotifier<bool> _never = ValueNotifier<bool>(false);

  static const AcademyFailure readOnly = AcademyFailure(
    'Preview mode: changes are not saved.',
    code: 'preview-read-only',
  );

  static const String _g = PreviewIdentityService.guardianId;

  static const List<StudentRecord> _students = <StudentRecord>[
    StudentRecord(
      id: 'pv-testchild1',
      firstName: 'Testchild One',
      lastName: '',
      branchId: 'gachibowli',
      courseIds: <String>['vocal'],
      guardianIds: <String>[_g],
      synthetic: true,
    ),
    StudentRecord(
      id: 'pv-testchild2',
      firstName: 'Testchild Two',
      lastName: '',
      branchId: 'kondapur',
      courseIds: <String>['violin', 'keyboard'],
      guardianIds: <String>[_g],
      synthetic: true,
    ),
    StudentRecord(
      id: 'pv-testchild3',
      firstName: 'Testchild Three',
      lastName: '',
      branchId: 'miyapur',
      courseIds: <String>['keyboard'],
      synthetic: true,
    ),
  ];

  static List<T> _scoped<T>(
    ActiveSession s,
    List<T> all,
    String Function(T) branch,
  ) => s.role == AppRole.admin
      // A modifiable copy: screens sort what they receive, like Firestore's.
      ? List<T>.of(all)
      : all.where((T r) => s.branches.contains(branch(r))).toList();

  @override
  Stream<List<StudentRecord>> students(ActiveSession s) =>
      Stream.value(_scoped(s, _students, (StudentRecord r) => r.branchId));

  @override
  Stream<List<StudentRecord>> childrenOf(String guardianId) => Stream.value(
    _students
        .where((StudentRecord r) => r.guardianIds.contains(guardianId))
        .toList(),
  );

  @override
  Stream<List<GuardianRecord>> guardians(ActiveSession s) =>
      Stream.value(<GuardianRecord>[
        GuardianRecord(
          id: _g,
          displayName: 'Preview Testparent',
          phone: '+919800000104',
          status: 'active',
          studentIds: <String>['pv-testchild1', 'pv-testchild2'],
          synthetic: true,
        ),
      ]);

  @override
  Stream<List<GuardianLink>> linksForStudent(ActiveSession s, String id) =>
      linksOfGuardian(_g).map(
        (List<GuardianLink> l) =>
            l.where((GuardianLink x) => x.studentId == id).toList(),
      );

  @override
  Stream<List<GuardianLink>> linksOfGuardian(String guardianId) => Stream.value(
    guardianId != _g
        ? const <GuardianLink>[]
        : const <GuardianLink>[
            GuardianLink(
              studentId: 'pv-testchild1',
              guardianId: _g,
              relationship: 'mother',
            ),
            GuardianLink(
              studentId: 'pv-testchild2',
              guardianId: _g,
              relationship: 'mother',
            ),
          ],
  );

  @override
  Stream<List<AdmissionRecord>> admissions(ActiveSession s) =>
      Stream.value(const <AdmissionRecord>[]);

  @override
  Stream<List<EnquiryRecord>> enquiries(ActiveSession s) => Stream.value(
    _scoped(s, const <EnquiryRecord>[
      EnquiryRecord(
        id: 'pv-enquiry',
        contactName: 'Preview Sample',
        mobile: '0000000000',
        courseId: 'violin',
        branchId: 'gachibowli',
        status: 'new',
        learnerFirstName: 'Testchild Four',
        reference: 'SMV-PREVW1',
      ),
    ], (EnquiryRecord r) => r.branchId),
  );

  @override
  Stream<List<StaffRecord>> staff() => Stream.value(<StaffRecord>[
    StaffRecord(
      uid: 'preview-admin',
      displayName: 'Preview Owner',
      email: 'owner@preview.test',
      role: 'admin',
      status: 'active',
    ),
    StaffRecord(
      uid: 'preview-teacher',
      displayName: 'Vocal teacher 1 (VT-01)',
      email: 'teacher@preview.test',
      role: 'teacher',
      status: 'invited',
      branches: <String>['kondapur'],
    ),
  ]);

  @override
  Stream<List<AuditEntry>> audit() => Stream.value(const <AuditEntry>[]);

  @override
  Stream<List<Fee>> fees(ActiveSession s) => Stream.value(const <Fee>[]);

  @override
  Future<void> createInvoice({
    required String studentId,
    required String period,
    required int amountPaise,
    required String dueDate,
    String? label,
  }) => Future<void>.error(readOnly);

  @override
  Future<void> recordDeskPayment(
    String invoiceId, {
    required String method,
    String? paidBy,
    String? upiRef,
  }) => Future<void>.error(readOnly);

  @override
  Future<void> undoPayment(String paymentId) => Future<void>.error(readOnly);

  @override
  Future<void> scheduleDemoVisit(
    String demoRequestId, {
    required String branchId,
    required String date,
    required String time,
  }) => Future<void>.error(readOnly);

  @override
  Stream<bool> guardianIsLearner(String guardianId) => Stream.value(false);

  @override
  Future<void> setGuardianLearner(String guardianId, {required bool learner}) =>
      Future<void>.error(readOnly);

  @override
  Future<void> setDemoVisitStatus(String demoRequestId, String status) =>
      Future<void>.error(readOnly);

  @override
  Future<void> decidePaymentClaim(
    String invoiceId, {
    required bool accept,
    String? reason,
  }) => Future<void>.error(readOnly);

  @override
  Stream<List<MakeupRequest>> makeupRequests(ActiveSession s) =>
      Stream.value(const <MakeupRequest>[]);

  @override
  Future<void> decideMakeup(
    String requestId, {
    required bool confirm,
    String? note,
  }) => Future<void>.error(readOnly);

  // ------------------------------------------------- writes: always refused

  @override
  Future<String> createStudent({
    required String firstName,
    required String lastName,
    required String branchId,
    required List<String> courseIds,
  }) => Future<String>.error(readOnly);

  @override
  Future<String> createGuardian({
    required String displayName,
    required String phoneE164,
    String? email,
  }) => Future<String>.error(readOnly);

  @override
  Future<void> linkGuardian(String s, String g, String r) =>
      Future<void>.error(readOnly);

  @override
  Future<void> unlinkGuardian(String s, String g) =>
      Future<void>.error(readOnly);

  @override
  Future<String> createAdmission({
    required String courseId,
    required String branchId,
    String? studentId,
    String? demoRequestId,
  }) => Future<String>.error(readOnly);

  @override
  Future<void> moveAdmission(
    String id,
    AdmissionStatus status, {
    String? note,
    String? studentId,
  }) => Future<void>.error(readOnly);

  @override
  Future<String?> inviteStaff({
    required String email,
    required String displayName,
    required String role,
    required List<String> branchIds,
  }) => Future<String?>.error(readOnly);

  @override
  Future<void> setDisabled(String uid, {required bool disabled}) =>
      Future<void>.error(readOnly);
}
