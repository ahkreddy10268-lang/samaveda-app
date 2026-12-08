import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/widgets.dart';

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

/// Reads a parent or student may make about one child. Security rules allow
/// only the child's own family, the child, their teachers and staff.
abstract interface class FamilyRepository {
  Stream<List<Enrolment>> enrolments(String studentId);

  /// Newest first, latest [limit].
  Stream<List<AttendanceEntry>> attendance(String studentId, {int limit = 60});
}

class FirestoreFamilyRepository implements FamilyRepository {
  FirestoreFamilyRepository({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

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
