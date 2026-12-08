import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/foundation.dart';

import '../../../core/backend/backend.dart';
import '../../../core/backend/offline.dart';
import '../../admin/data/academy_repository.dart' show AcademyFailure;

typedef Json = Map<String, dynamic>;

/// Attendance marks (T04/TE04). Everyone starts present.
enum Mark {
  present('Present'),
  late('Late'),
  absent('Absent');

  const Mark(this.label);
  final String label;

  static Mark parse(Object? v) =>
      Mark.values.firstWhere((Mark m) => m.name == v, orElse: () => present);
}

/// One dated class meeting (`sessions/{batchId_date}`, D90).
@immutable
class ClassSession {
  const ClassSession({
    required this.id,
    this.batchId = '',
    required this.name,
    required this.date,
    required this.startTime,
    required this.durationMin,
    required this.branchId,
    required this.studentIds,
    this.done = false,
  });

  factory ClassSession.fromJson(String id, Json d) => ClassSession(
    id: id,
    batchId: d['batchId'] as String? ?? '',
    name: d['name'] as String? ?? 'Class',
    date: d['date'] as String? ?? '',
    startTime: d['startTime'] as String? ?? '',
    durationMin: (d['durationMin'] as num?)?.toInt() ?? 45,
    branchId: d['branchId'] as String? ?? '',
    studentIds: <String>[
      for (final Object? s
          in (d['studentIds'] as List<Object?>? ?? <Object?>[]))
        if (s is String) s,
    ],
    done: d['status'] == 'done',
  );

  final String id;
  final String batchId;
  final String name;

  /// YYYY-MM-DD, India time.
  final String date;

  /// HH:MM, 24-hour.
  final String startTime;
  final int durationMin;
  final String branchId;
  final List<String> studentIds;

  /// Attendance has been marked.
  final bool done;

  /// The class has started or is in the past (attendance can be marked).
  bool hasStarted(DateTime now) {
    final DateTime start = DateTime.parse('${date}T$startTime:00');
    return !now.isBefore(start.subtract(const Duration(minutes: 15)));
  }
}

/// A student on a class roster.
@immutable
class RosterStudent {
  const RosterStudent(this.id, this.name);
  final String id;
  final String name;
}

/// Teacher class records: reads the rules allow for the teacher, and the
/// `markAttendance` function for the only write.
abstract interface class ClassRepository {
  /// The teacher's sessions from [from] to [to] (YYYY-MM-DD, inclusive).
  Stream<List<ClassSession>> sessions(
    String teacherUid,
    String from,
    String to,
  );

  /// Students assigned to the teacher, by id.
  Stream<Map<String, RosterStudent>> roster(String teacherUid);

  /// Marks saved earlier for [session] (empty when not marked yet).
  Future<Map<String, Mark>> marks(ClassSession session);

  /// Saves attendance; students not listed are present.
  Future<void> markAttendance(String sessionId, Map<String, Mark> marks);

  /// TE11: practice for the whole class (empty [studentIds]) or some students.
  Future<void> setPractice({
    required String batchId,
    required String title,
    required String instructions,
    required List<String> steps,
    String? due,
    List<String> studentIds = const <String>[],
    bool askRecording = false,
  });

  /// TE12: an observation in words. [area] is a `GrowthArea` name.
  Future<void> addObservation(String studentId, String area, String text);
}

class FirestoreClassRepository implements ClassRepository {
  FirestoreClassRepository({
    FirebaseFirestore? firestore,
    FirebaseFunctions? functions,
  }) : _db = firestore ?? FirebaseFirestore.instance,
       _fn = functions ?? Backend.functions;

  final FirebaseFirestore _db;
  final FirebaseFunctions _fn;

  @override
  Stream<List<ClassSession>> sessions(
    String teacherUid,
    String from,
    String to,
  ) => _db
      .collection('sessions')
      .where('teacherUid', isEqualTo: teacherUid)
      .where('date', isGreaterThanOrEqualTo: from)
      .where('date', isLessThanOrEqualTo: to)
      .orderBy('date')
      .snapshots()
      .map(
        (QuerySnapshot<Json> s) =>
            <ClassSession>[
              for (final QueryDocumentSnapshot<Json> d in s.docs)
                ClassSession.fromJson(d.id, d.data()),
            ]..sort(
              (ClassSession a, ClassSession b) => '${a.date}${a.startTime}'
                  .compareTo('${b.date}${b.startTime}'),
            ),
      );

  @override
  Stream<Map<String, RosterStudent>> roster(String teacherUid) => _db
      .collection('students')
      .where('teacherUids', arrayContains: teacherUid)
      .snapshots()
      .map(
        (QuerySnapshot<Json> s) => <String, RosterStudent>{
          for (final QueryDocumentSnapshot<Json> d in s.docs)
            d.id: RosterStudent(
              d.id,
              '${d.data()['firstName'] ?? ''} ${d.data()['lastName'] ?? ''}'
                  .trim(),
            ),
        },
      );

  @override
  Future<Map<String, Mark>> marks(ClassSession session) async {
    if (!session.done) return <String, Mark>{};
    final List<DocumentSnapshot<Json>> docs = await Future.wait(
      <Future<DocumentSnapshot<Json>>>[
        for (final String id in session.studentIds)
          _db.doc('students/$id/attendance/${session.id}').get(),
      ],
    );
    return <String, Mark>{
      for (final DocumentSnapshot<Json> d in docs)
        if (d.exists)
          d.reference.parent.parent!.id: Mark.parse(d.data()?['status']),
    };
  }

  @override
  Future<void> markAttendance(String sessionId, Map<String, Mark> marks) =>
      _call('markAttendance', <String, dynamic>{
        'sessionId': sessionId,
        'marks': <String, String>{
          for (final MapEntry<String, Mark> e in marks.entries)
            if (e.value != Mark.present) e.key: e.value.name,
        },
      });

  @override
  Future<void> setPractice({
    required String batchId,
    required String title,
    required String instructions,
    required List<String> steps,
    String? due,
    List<String> studentIds = const <String>[],
    bool askRecording = false,
  }) => _call('setPractice', <String, dynamic>{
    'batchId': batchId,
    'title': title,
    'instructions': instructions,
    'steps': steps,
    'due': due,
    'studentIds': studentIds,
    'askRecording': askRecording,
  });

  @override
  Future<void> addObservation(String studentId, String area, String text) =>
      _call('addObservation', <String, dynamic>{
        'studentId': studentId,
        'area': area,
        'text': text,
      });

  Future<void> _call(String name, Map<String, dynamic> data) async {
    try {
      await _fn.httpsCallable(name).call(data);
    } on FirebaseFunctionsException catch (e) {
      throw AcademyFailure(e.message ?? 'Something went wrong.', code: e.code);
    } catch (e) {
      throw AcademyFailure(
        "Couldn't reach the academy server. Try again.",
        code: isOfflineError(e) ? 'unavailable' : null,
      );
    }
  }
}
