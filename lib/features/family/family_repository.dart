import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/widgets.dart';

import '../../core/backend/backend.dart';
import '../../core/backend/offline.dart';
import '../admin/data/academy_repository.dart' show AcademyFailure;

typedef Json = Map<String, dynamic>;

/// A child's place in a recurring class (`students/{id}/enrolments`, D90).
@immutable
class Enrolment {
  const Enrolment({
    required this.batchId,
    required this.name,
    required this.branchId,
    required this.courseId,
    required this.days,
    required this.startTime,
    required this.durationMin,
  });

  factory Enrolment.fromJson(String id, Json d) => Enrolment(
    batchId: id,
    name: d['name'] as String? ?? 'Class',
    branchId: d['branchId'] as String? ?? '',
    courseId: d['courseId'] as String? ?? '',
    days: <String>[
      for (final Object? x in (d['days'] as List<Object?>? ?? <Object?>[]))
        if (x is String) x,
    ],
    startTime: d['startTime'] as String? ?? '',
    durationMin: (d['durationMin'] as num?)?.toInt() ?? 45,
  );

  final String batchId;
  final String name;
  final String branchId;
  final String courseId;

  /// mon..sun.
  final List<String> days;

  /// HH:MM, 24-hour.
  final String startTime;
  final int durationMin;
}

/// One marked class for a child (`students/{id}/attendance`).
@immutable
class AttendanceEntry {
  const AttendanceEntry({
    required this.sessionId,
    required this.name,
    required this.date,
    required this.status,
  });

  factory AttendanceEntry.fromJson(String id, Json d) => AttendanceEntry(
    sessionId: id,
    name: d['name'] as String? ?? 'Class',
    date: d['date'] as String? ?? '',
    status: d['status'] as String? ?? 'present',
  );

  final String sessionId;
  final String name;

  /// YYYY-MM-DD.
  final String date;

  /// present · late · absent.
  final String status;
}

List<String> _strings(Object? v) => <String>[
  for (final Object? x in (v as List<Object?>? ?? <Object?>[]))
    if (x is String) x,
];

/// The six areas a teacher observes (TE12). Words, never marks.
enum GrowthArea {
  shruti('Shruti', 'Staying in tune with the drone'),
  laya('Laya', 'Keeping time'),
  technique('Technique', 'How the instrument or voice is used'),
  expression('Expression', 'Feeling and phrasing'),
  confidence('Confidence', 'Playing or singing without hesitation'),
  overall('Overall growth', 'The whole picture');

  const GrowthArea(this.label, this.hint);
  final String label;
  final String hint;

  static GrowthArea? parse(Object? v) {
    for (final GrowthArea a in values) {
      if (a.name == v) return a;
    }
    return null;
  }
}

/// Practice set by the teacher (`students/{id}/practice`, TE11/SE05).
@immutable
class PracticeTask {
  const PracticeTask({
    required this.id,
    required this.title,
    required this.instructions,
    required this.steps,
    required this.className,
    this.due,
    this.askRecording = false,
  });

  factory PracticeTask.fromJson(String id, Json d) => PracticeTask(
    id: id,
    title: d['title'] as String? ?? 'Practice',
    instructions: d['instructions'] as String? ?? '',
    steps: _strings(d['steps']),
    className: d['className'] as String? ?? '',
    due: d['due'] as String?,
    askRecording: d['askRecording'] == true,
  );

  final String id;
  final String title;
  final String instructions;
  final List<String> steps;
  final String className;

  /// YYYY-MM-DD or null.
  final String? due;
  final bool askRecording;
}

/// A practice session the student logged (`students/{id}/practiceLogs`).
@immutable
class PracticeLog {
  const PracticeLog({
    required this.id,
    required this.date,
    required this.minutes,
    this.whatPractised,
    this.howItWent,
  });

  factory PracticeLog.fromJson(String id, Json d) => PracticeLog(
    id: id,
    date: d['date'] as String? ?? '',
    minutes: (d['minutes'] as num?)?.toInt() ?? 0,
    whatPractised: d['whatPractised'] as String?,
    howItWent: d['howItWent'] as String?,
  );

  final String id;
  final String date;
  final int minutes;
  final String? whatPractised;
  final String? howItWent;
}

/// A teacher's observation (`students/{id}/observations`).
@immutable
class Observation {
  const Observation({
    required this.area,
    required this.text,
    required this.date,
  });

  factory Observation.fromJson(String id, Json d) => Observation(
    area: GrowthArea.parse(d['area']) ?? GrowthArea.overall,
    text: d['text'] as String? ?? '',
    date: d['date'] as String? ?? '',
  );

  final GrowthArea area;
  final String text;
  final String date;
}

/// Why a child will miss a class (PE03).
enum AbsenceReason {
  unwell('Unwell'),
  travelling('Travelling'),
  exams('Exams'),
  other('Other');

  const AbsenceReason(this.label);
  final String label;
}

/// An absence the family reported (`students/{id}/absences/{sessionId}`).
@immutable
class AbsenceNote {
  const AbsenceNote({required this.sessionId, required this.wantsMakeup});

  factory AbsenceNote.fromJson(String id, Json d) =>
      AbsenceNote(sessionId: id, wantsMakeup: d['wantsMakeup'] == true);

  final String sessionId;
  final bool wantsMakeup;
}

/// A make-up class request (`students/{id}/makeups/{missedSessionId}`).
@immutable
class Makeup {
  const Makeup({
    required this.missedSessionId,
    required this.missedDate,
    required this.date,
    required this.startTime,
    required this.className,
    required this.status,
    this.note,
  });

  factory Makeup.fromJson(String id, Json d) => Makeup(
    missedSessionId: id,
    missedDate: d['missedDate'] as String? ?? '',
    date: d['date'] as String? ?? '',
    startTime: d['startTime'] as String? ?? '',
    className: d['className'] as String? ?? 'Class',
    status: d['status'] as String? ?? 'requested',
    note: d['note'] as String?,
  );

  final String missedSessionId;
  final String missedDate;
  final String date;
  final String startTime;
  final String className;

  /// requested · confirmed · declined.
  final String status;
  final String? note;
}

/// An open place in another class of the same course (PE07).
@immutable
class MakeupSlot {
  const MakeupSlot({
    required this.sessionId,
    required this.date,
    required this.startTime,
    required this.name,
    required this.placesLeft,
  });

  factory MakeupSlot.fromJson(Map<Object?, Object?> d) => MakeupSlot(
    sessionId: d['sessionId'] as String? ?? '',
    date: d['date'] as String? ?? '',
    startTime: d['startTime'] as String? ?? '',
    name: d['name'] as String? ?? 'Class',
    placesLeft: (d['placesLeft'] as num?)?.toInt() ?? 0,
  );

  final String sessionId;
  final String date;
  final String startTime;
  final String name;
  final int placesLeft;
}

/// Reads a parent or student may make about one child. Security rules allow
/// only the child's own family, the child, their teachers and staff.
abstract interface class FamilyRepository {
  Stream<List<Enrolment>> enrolments(String studentId);

  /// Newest first, latest [limit].
  Stream<List<AttendanceEntry>> attendance(String studentId, {int limit = 60});

  /// Active practice set by the teacher, newest first.
  Stream<List<PracticeTask>> practice(String studentId);

  /// The last 30 logged sessions, newest first.
  Stream<List<PracticeLog>> practiceLogs(String studentId);

  /// Newest first.
  Stream<List<Observation>> observations(String studentId);

  /// The signed-in student logs a session (one log per start time).
  Future<void> logPractice({
    required DateTime start,
    required int minutes,
    String source = 'timer',
  });

  /// Absences reported for upcoming classes.
  Stream<List<AbsenceNote>> absences(String studentId);

  /// Make-up requests, newest first.
  Stream<List<Makeup>> makeups(String studentId);

  /// PE03. [sessionId] is `${batchId}_${date}`.
  Future<void> reportAbsence({
    required String studentId,
    required String sessionId,
    AbsenceReason? reason,
    bool wantsMakeup = false,
  });

  /// PE05: within 10 seconds of reporting.
  Future<void> undoAbsence(String studentId, String sessionId);

  /// PE04: today's class only; [minutes] is 5, 10, 15 or 20.
  Future<void> reportLate(String studentId, String sessionId, int minutes);

  /// PE07: open places for a make-up of [missedSessionId].
  Future<List<MakeupSlot>> makeupSlots(
    String studentId,
    String missedSessionId,
  );

  /// PE08: asks the branch for [sessionId] in place of [missedSessionId].
  Future<void> requestMakeup(
    String studentId,
    String missedSessionId,
    String sessionId,
  );
}

class FirestoreFamilyRepository implements FamilyRepository {
  FirestoreFamilyRepository({
    FirebaseFirestore? firestore,
    FirebaseFunctions? functions,
  }) : _db = firestore ?? FirebaseFirestore.instance,
       _fn = functions;

  final FirebaseFirestore _db;
  final FirebaseFunctions? _fn;

  Stream<List<T>> _list<T>(Query<Json> q, T Function(String, Json) map) =>
      q.snapshots().map(
        (QuerySnapshot<Json> s) => <T>[
          for (final QueryDocumentSnapshot<Json> d in s.docs)
            map(d.id, d.data()),
        ],
      );

  @override
  Stream<List<PracticeTask>> practice(String studentId) => _list(
    _db
        .collection('students/$studentId/practice')
        .where('status', isEqualTo: 'active')
        .orderBy('createdAt', descending: true)
        .limit(20),
    PracticeTask.fromJson,
  );

  @override
  Stream<List<PracticeLog>> practiceLogs(String studentId) => _list(
    _db
        .collection('students/$studentId/practiceLogs')
        .orderBy('startMs', descending: true)
        .limit(30),
    PracticeLog.fromJson,
  );

  @override
  Stream<List<Observation>> observations(String studentId) => _list(
    _db
        .collection('students/$studentId/observations')
        .orderBy('createdAt', descending: true)
        .limit(60),
    Observation.fromJson,
  );

  @override
  Future<void> logPractice({
    required DateTime start,
    required int minutes,
    String source = 'timer',
  }) => _call('logPractice', <String, dynamic>{
    'startMs': start.millisecondsSinceEpoch,
    'minutes': minutes,
    'source': source,
  });

  @override
  Stream<List<AbsenceNote>> absences(String studentId) => _list(
    _db.collection('students/$studentId/absences'),
    AbsenceNote.fromJson,
  );

  @override
  Stream<List<Makeup>> makeups(String studentId) => _list(
    _db
        .collection('students/$studentId/makeups')
        .orderBy('createdAt', descending: true)
        .limit(20),
    Makeup.fromJson,
  );

  @override
  Future<void> reportAbsence({
    required String studentId,
    required String sessionId,
    AbsenceReason? reason,
    bool wantsMakeup = false,
  }) => _call('reportAbsence', <String, dynamic>{
    'studentId': studentId,
    'sessionId': sessionId,
    'reason': reason?.name,
    'wantsMakeup': wantsMakeup,
  });

  @override
  Future<void> undoAbsence(String studentId, String sessionId) => _call(
    'undoAbsence',
    <String, dynamic>{'studentId': studentId, 'sessionId': sessionId},
  );

  @override
  Future<void> reportLate(String studentId, String sessionId, int minutes) =>
      _call('reportLate', <String, dynamic>{
        'studentId': studentId,
        'sessionId': sessionId,
        'minutes': minutes,
      });

  @override
  Future<List<MakeupSlot>> makeupSlots(
    String studentId,
    String missedSessionId,
  ) async {
    final Object? r = await _call('listMakeupSlots', <String, dynamic>{
      'studentId': studentId,
      'missedSessionId': missedSessionId,
    });
    final Object? slots = r is Map ? r['slots'] : null;
    return <MakeupSlot>[
      for (final Object? x in (slots as List<Object?>? ?? <Object?>[]))
        if (x is Map) MakeupSlot.fromJson(x),
    ];
  }

  @override
  Future<void> requestMakeup(
    String studentId,
    String missedSessionId,
    String sessionId,
  ) => _call('requestMakeup', <String, dynamic>{
    'studentId': studentId,
    'missedSessionId': missedSessionId,
    'sessionId': sessionId,
  });

  Future<Object?> _call(String name, Map<String, dynamic> data) async {
    try {
      final HttpsCallableResult<Object?> r = await (_fn ?? Backend.functions)
          .httpsCallable(name)
          .call<Object?>(data);
      return r.data;
    } on FirebaseFunctionsException catch (e) {
      throw AcademyFailure(e.message ?? 'Something went wrong.', code: e.code);
    } catch (e) {
      throw AcademyFailure(
        "Couldn't reach the academy server. Try again.",
        code: isOfflineError(e) ? 'unavailable' : null,
      );
    }
  }

  @override
  Stream<List<Enrolment>> enrolments(String studentId) => _db
      .collection('students/$studentId/enrolments')
      .where('status', isEqualTo: 'active')
      .snapshots()
      .map(
        (QuerySnapshot<Json> s) => <Enrolment>[
          for (final QueryDocumentSnapshot<Json> d in s.docs)
            Enrolment.fromJson(d.id, d.data()),
        ],
      );

  @override
  Stream<List<AttendanceEntry>> attendance(
    String studentId, {
    int limit = 60,
  }) => _db
      .collection('students/$studentId/attendance')
      .orderBy('date', descending: true)
      .limit(limit)
      .snapshots()
      .map(
        (QuerySnapshot<Json> s) => <AttendanceEntry>[
          for (final QueryDocumentSnapshot<Json> d in s.docs)
            AttendanceEntry.fromJson(d.id, d.data()),
        ],
      );
}

/// Makes the family repository reachable from role pages, including pages
/// pushed above the role shell.
class FamilyScope extends InheritedWidget {
  const FamilyScope({
    super.key,
    required this.repository,
    required super.child,
  });

  final FamilyRepository repository;

  // ponytail: one signed-in family at a time; pushed pages fall back to it.
  static FamilyScope? active;

  /// Null in preview builds and without a backend.
  static FamilyRepository? of(BuildContext context) =>
      (context.dependOnInheritedWidgetOfExactType<FamilyScope>() ?? active)
          ?.repository;

  @override
  bool updateShouldNotify(FamilyScope old) => repository != old.repository;
}

/// Provides [FamilyScope] for a signed-in parent or student and clears the
/// pushed-page fallback when they leave.
class FamilyHost extends StatefulWidget {
  const FamilyHost({super.key, required this.repository, required this.child});

  final FamilyRepository repository;
  final Widget child;

  @override
  State<FamilyHost> createState() => _FamilyHostState();
}

class _FamilyHostState extends State<FamilyHost> {
  @override
  void dispose() {
    FamilyScope.active = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FamilyScope.active = FamilyScope(
    repository: widget.repository,
    child: widget.child,
  );
}
