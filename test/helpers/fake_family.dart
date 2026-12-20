import 'package:hemanthreddy/features/admin/data/academy_repository.dart';
import 'package:hemanthreddy/features/family/family_repository.dart';

/// In-memory family records for widget tests.
class FakeFamily implements FamilyRepository {
  FakeFamily({
    this.classes = const <Enrolment>[],
    this.marks = const <AttendanceEntry>[],
    this.tasks = const <PracticeTask>[],
    this.logs = const <PracticeLog>[],
    this.notes = const <Observation>[],
    this.slots = const <MakeupSlot>[],
    this.feeList = const <Fee>[],
    this.receiptList = const <Receipt>[],
    List<AbsenceNote>? absent,
    List<Makeup>? makeupList,
    this.fail = false,
  }) : absent = absent ?? <AbsenceNote>[],
       makeupList = makeupList ?? <Makeup>[];

  final List<Enrolment> classes;
  final List<AttendanceEntry> marks;
  final List<PracticeTask> tasks;
  final List<PracticeLog> logs;
  final List<Observation> notes;
  final List<MakeupSlot> slots;
  final List<Fee> feeList;
  final List<Receipt> receiptList;
  final List<AbsenceNote> absent;
  final List<Makeup> makeupList;

  /// Calls to the write functions, e.g. `reportAbsence s1 unwell true`.
  final List<String> calls = <String>[];
  final bool fail;

  /// Student ids asked about, in order.
  final List<String> asked = <String>[];

  /// logPractice calls: (start, minutes).
  final List<(DateTime, int)> sent = <(DateTime, int)>[];
  bool offline = false;

  Stream<List<T>> _v<T>(List<T> v) =>
      fail ? Stream<List<T>>.error(Exception('x')) : Stream<List<T>>.value(v);

  @override
  Stream<List<Enrolment>> enrolments(String id) {
    asked.add(id);
    return _v(classes);
  }

  @override
  Stream<List<AttendanceEntry>> attendance(String id, {int limit = 60}) =>
      _v(marks);

  @override
  Stream<List<PracticeTask>> practice(String id) => _v(tasks);

  @override
  Stream<List<PracticeLog>> practiceLogs(String id) => _v(logs);

  @override
  Stream<List<Observation>> observations(String id) => _v(notes);

  @override
  Future<void> logPractice({
    required DateTime start,
    required int minutes,
    String source = 'timer',
  }) async {
    if (offline) throw const AcademyFailure('offline', code: 'unavailable');
    sent.add((start, minutes));
  }

  @override
  Stream<List<AbsenceNote>> absences(String id) => _v(absent);

  @override
  Stream<List<Makeup>> makeups(String id) => _v(makeupList);

  @override
  Future<void> reportAbsence({
    required String studentId,
    required String sessionId,
    AbsenceReason? reason,
    bool wantsMakeup = false,
  }) async {
    if (offline) throw const AcademyFailure('offline', code: 'unavailable');
    calls.add('reportAbsence $sessionId ${reason?.name} $wantsMakeup');
  }

  @override
  Future<void> undoAbsence(String studentId, String sessionId) async =>
      calls.add('undoAbsence $sessionId');

  @override
  Future<void> reportLate(String studentId, String sessionId, int m) async =>
      calls.add('reportLate $sessionId $m');

  @override
  Future<List<MakeupSlot>> makeupSlots(String s, String missed) async => slots;

  @override
  Future<void> requestMakeup(String s, String missed, String session) async =>
      calls.add('requestMakeup $missed $session');

  @override
  Stream<List<Fee>> fees(String guardianId) => _v(feeList);

  @override
  Stream<List<Receipt>> receipts(String guardianId) => _v(receiptList);

  @override
  Future<void> submitPaymentClaim(
    String invoiceId, {
    required String method,
    required String reference,
    required String paidOn,
  }) async {
    calls.add('submitPaymentClaim $invoiceId $method $reference $paidOn');
    if (fail) throw const AcademyFailure('Something went wrong.');
  }
}
