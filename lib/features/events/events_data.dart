import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/foundation.dart';

import '../../core/backend/backend.dart';
import '../../core/backend/offline.dart';
import '../admin/data/academy_repository.dart' show AcademyFailure;

// D90 step 7: events and recitals (AX01–AX03, PX01, TX04, SX01), the
// waitlist (AX04/AX05, PX02/PX03) and leave with cover (TX01/TX02, AX06/AX07).

typedef Json = Map<String, dynamic>;

/// How long a waiting-list offer is held. Open owner decision
/// (docs/academy-decisions.md §6); must equal `WAITLIST_HOLD_HOURS` in
/// functions/index.js, which a test checks.
const int waitlistHoldHours = 48;

List<String> _strings(Object? v) => <String>[
  for (final Object? x in (v as List<Object?>? ?? <Object?>[]))
    if (x is String) x,
];

const Map<String, String> eventTypes = <String, String>{
  'recital': 'Recital',
  'openPractice': 'Open practice',
  'workshop': 'Workshop',
  'holidayNotice': 'Holiday notice',
};

@immutable
class AcademyEvent {
  const AcademyEvent({
    required this.id,
    required this.name,
    required this.type,
    required this.date,
    required this.time,
    required this.branchIds,
    this.venue,
    this.childrenPerform = false,
    this.studentIds = const <String>[],
    this.families = 0,
  });

  factory AcademyEvent.fromJson(String id, Json d) => AcademyEvent(
    id: id,
    name: d['name'] as String? ?? 'Event',
    type: d['type'] as String? ?? 'recital',
    date: d['date'] as String? ?? '',
    time: d['time'] as String? ?? '',
    venue: d['venue'] as String?,
    branchIds: _strings(d['branchIds']),
    childrenPerform: d['childrenPerform'] == true,
    studentIds: _strings(d['studentIds']),
    families: _strings(d['guardianIds']).length,
  );

  final String id;
  final String name;
  final String type;
  final String date;
  final String time;
  final String? venue;
  final List<String> branchIds;
  final bool childrenPerform;
  final List<String> studentIds;
  final int families;
}

@immutable
class Performer {
  const Performer({
    required this.studentId,
    required this.studentName,
    required this.piece,
    required this.mode,
    required this.confirmed,
  });

  factory Performer.fromJson(String id, Json d) => Performer(
    studentId: id,
    studentName: d['studentName'] as String? ?? '',
    piece: d['piece'] as String? ?? '',
    mode: d['mode'] as String? ?? 'group',
    confirmed: d['status'] == 'confirmed',
  );

  final String studentId;
  final String studentName;
  final String piece;
  final String mode;
  final bool confirmed;
}

@immutable
class Rsvp {
  const Rsvp({required this.studentIds, required this.guestCount});

  factory Rsvp.fromJson(String id, Json d) => Rsvp(
    studentIds: _strings(d['studentIds']),
    guestCount: (d['guestCount'] as num?)?.toInt() ?? 0,
  );

  final List<String> studentIds;
  final int guestCount;
}

/// A waitlist entry. [position] only comes from the family's own view.
@immutable
class WaitlistEntry {
  const WaitlistEntry({
    required this.id,
    required this.childFirstName,
    required this.className,
    required this.status,
    this.position,
    this.startDate,
    this.expiresAt,
    this.joinedAt = 0,
  });

  factory WaitlistEntry.fromJson(String id, Map<Object?, Object?> d) =>
      WaitlistEntry(
        id: id,
        childFirstName: d['childFirstName'] as String? ?? '',
        className: d['className'] as String? ?? '',
        status: d['status'] as String? ?? 'waiting',
        position: (d['position'] as num?)?.toInt(),
        startDate: d['startDate'] as String?,
        expiresAt: (d['expiresAt'] as num?)?.toInt(),
        joinedAt: (d['joinedAt'] as num?)?.toInt() ?? 0,
      );

  final String id;
  final String childFirstName;
  final String className;

  /// waiting · offered · accepted · declined · expired.
  final String status;
  final int? position;
  final String? startDate;
  final int? expiresAt;
  final int joinedAt;

  bool offerOpen(int nowMs) => status == 'offered' && (expiresAt ?? 0) > nowMs;
}

@immutable
class LeaveRequest {
  const LeaveRequest({
    required this.id,
    required this.date,
    required this.branchId,
    required this.status,
    required this.classNames,
    this.notesForCover,
  });

  factory LeaveRequest.fromJson(String id, Json d) => LeaveRequest(
    id: id,
    date: d['date'] as String? ?? '',
    branchId: d['branchId'] as String? ?? '',
    status: d['status'] as String? ?? 'requested',
    classNames: _strings(d['classNames']),
    notesForCover: d['notesForCover'] as String?,
  );

  final String id;
  final String date;
  final String branchId;

  /// requested · covered · declined.
  final String status;
  final List<String> classNames;
  final String? notesForCover;
}

/// A class the desk can put a waitlist entry against.
@immutable
class BatchOption {
  const BatchOption(this.id, this.name, this.branchId);
  final String id;
  final String name;
  final String branchId;
}

abstract interface class EventsRepository {
  /// Families' and students' invitations; staff and teachers by branch.
  Stream<List<AcademyEvent>> familyEvents(String guardianId);
  Stream<List<AcademyEvent>> studentEvents(String studentId);
  Stream<List<AcademyEvent>> branchEvents(List<String> branches);
  Stream<List<Performer>> performers(String eventId);
  Stream<Performer?> performer(String eventId, String studentId);
  Stream<Rsvp?> myRsvp(String eventId, String guardianId);
  Stream<List<Rsvp>> rsvps(String eventId);

  Future<int> createEvent({
    required String name,
    required String type,
    required String date,
    required String time,
    required List<String> branchIds,
    required bool childrenPerform,
    String? venue,
  });
  Future<void> rsvp(String eventId, List<String> studentIds, int guestCount);
  Future<void> proposePerformer(
    String eventId,
    String studentId,
    String piece,
    String mode,
  );
  Future<void> confirmPerformer(String eventId, String studentId);

  Stream<List<WaitlistEntry>> branchWaitlist(List<String>? branches);
  Stream<List<BatchOption>> batches(List<String>? branches);
  Future<List<WaitlistEntry>> myWaitlist();
  Future<void> addToWaitlist(String batchId, String childFirstName);
  Future<void> offerPlace(String waitlistId, String startDate);
  Future<void> answerOffer(String waitlistId, {required bool accept});

  Stream<List<LeaveRequest>> myLeave(String uid);
  Stream<List<LeaveRequest>> branchLeave(List<String>? branches);
  Future<int> requestLeave(String date, String reason, String? notes);
  Future<List<(String, String)>> branchTeachers(String branchId);
  Future<void> decideLeave(String leaveId, {String? coverUid});
}

class FirestoreEventsRepository implements EventsRepository {
  FirestoreEventsRepository({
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

  static List<AcademyEvent> _soonest(List<AcademyEvent> l) =>
      l..sort((AcademyEvent a, AcademyEvent b) => a.date.compareTo(b.date));

  CollectionReference<Json> get _events => _db.collection('events');

  @override
  Stream<List<AcademyEvent>> familyEvents(String guardianId) => _list(
    _events.where('guardianIds', arrayContains: guardianId).limit(30),
    AcademyEvent.fromJson,
  ).map(_soonest);

  @override
  Stream<List<AcademyEvent>> studentEvents(String studentId) => _list(
    _events.where('studentIds', arrayContains: studentId).limit(30),
    AcademyEvent.fromJson,
  ).map(_soonest);

  @override
  Stream<List<AcademyEvent>> branchEvents(List<String> branches) => _list(
    _events.where('branchIds', arrayContainsAny: branches).limit(50),
    AcademyEvent.fromJson,
  ).map(_soonest);

  @override
  Stream<List<Performer>> performers(String eventId) =>
      _list(_events.doc(eventId).collection('performers'), Performer.fromJson);

  @override
  Stream<Performer?> performer(String eventId, String studentId) => _events
      .doc(eventId)
      .collection('performers')
      .doc(studentId)
      .snapshots()
      .map(
        (DocumentSnapshot<Json> d) =>
            d.exists ? Performer.fromJson(d.id, d.data()!) : null,
      );

  @override
  Stream<Rsvp?> myRsvp(String eventId, String guardianId) => _events
      .doc(eventId)
      .collection('rsvps')
      .doc(guardianId)
      .snapshots()
      .map(
        (DocumentSnapshot<Json> d) =>
            d.exists ? Rsvp.fromJson(d.id, d.data()!) : null,
      );

  @override
  Stream<List<Rsvp>> rsvps(String eventId) =>
      _list(_events.doc(eventId).collection('rsvps'), Rsvp.fromJson);

  @override
  Stream<List<WaitlistEntry>> branchWaitlist(List<String>? branches) {
    Query<Json> q = _db.collection('waitlist');
    if (branches != null) q = q.where('branchId', whereIn: branches);
    return _list(q.limit(200), WaitlistEntry.fromJson).map(
      (List<WaitlistEntry> l) => l
        ..sort(
          (WaitlistEntry a, WaitlistEntry b) =>
              a.joinedAt.compareTo(b.joinedAt),
        ),
    );
  }

  @override
  Stream<List<BatchOption>> batches(List<String>? branches) {
    Query<Json> q = _db.collection('batches');
    if (branches != null) q = q.where('branchId', whereIn: branches);
    return _list(
      q,
      (String id, Json d) => BatchOption(
        id,
        d['name'] as String? ?? 'Class',
        d['branchId'] as String? ?? '',
      ),
    );
  }

  @override
  Stream<List<LeaveRequest>> myLeave(String uid) => _list(
    _db.collection('leaveRequests').where('staffUid', isEqualTo: uid),
    LeaveRequest.fromJson,
  ).map(_byDate);

  @override
  Stream<List<LeaveRequest>> branchLeave(List<String>? branches) {
    Query<Json> q = _db.collection('leaveRequests');
    if (branches != null) q = q.where('branchId', whereIn: branches);
    return _list(q.limit(100), LeaveRequest.fromJson).map(_byDate);
  }

  static List<LeaveRequest> _byDate(List<LeaveRequest> l) =>
      l..sort((LeaveRequest a, LeaveRequest b) => a.date.compareTo(b.date));

  Future<Object?> _call(String name, Json data) async {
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

  static int _n(Object? r, String key) =>
      r is Map ? (r[key] as num?)?.toInt() ?? 0 : 0;

  @override
  Future<int> createEvent({
    required String name,
    required String type,
    required String date,
    required String time,
    required List<String> branchIds,
    required bool childrenPerform,
    String? venue,
  }) async => _n(
    await _call('createEvent', <String, dynamic>{
      'name': name,
      'type': type,
      'date': date,
      'time': time,
      'branchIds': branchIds,
      'childrenPerform': childrenPerform,
      'venue': venue,
    }),
    'families',
  );

  @override
  Future<void> rsvp(String eventId, List<String> studentIds, int guestCount) =>
      _call('rsvpEvent', <String, dynamic>{
        'eventId': eventId,
        'studentIds': studentIds,
        'guestCount': guestCount,
      });

  @override
  Future<void> proposePerformer(
    String eventId,
    String studentId,
    String piece,
    String mode,
  ) => _call('proposePerformer', <String, dynamic>{
    'eventId': eventId,
    'studentId': studentId,
    'piece': piece,
    'mode': mode,
  });

  @override
  Future<void> confirmPerformer(String eventId, String studentId) => _call(
    'confirmPerformer',
    <String, dynamic>{'eventId': eventId, 'studentId': studentId},
  );

  @override
  Future<List<WaitlistEntry>> myWaitlist() async {
    final Object? r = await _call('myWaitlist', <String, dynamic>{});
    final Object? list = r is Map ? r['entries'] : null;
    return <WaitlistEntry>[
      for (final Object? x in (list as List<Object?>? ?? <Object?>[]))
        if (x is Map) WaitlistEntry.fromJson(x['waitlistId'] as String, x),
    ];
  }

  @override
  Future<void> addToWaitlist(String batchId, String childFirstName) => _call(
    'addToWaitlist',
    <String, dynamic>{'batchId': batchId, 'childFirstName': childFirstName},
  );

  @override
  Future<void> offerPlace(String waitlistId, String startDate) => _call(
    'offerPlace',
    <String, dynamic>{'waitlistId': waitlistId, 'startDate': startDate},
  );

  @override
  Future<void> answerOffer(String waitlistId, {required bool accept}) => _call(
    'answerOffer',
    <String, dynamic>{'waitlistId': waitlistId, 'accept': accept},
  );

  @override
  Future<int> requestLeave(String date, String reason, String? notes) async =>
      _n(
        await _call('requestLeave', <String, dynamic>{
          'date': date,
          'reason': reason,
          'notesForCover': notes,
        }),
        'classes',
      );

  @override
  Future<List<(String, String)>> branchTeachers(String branchId) async {
    final Object? r = await _call('listBranchTeachers', <String, dynamic>{
      'branchId': branchId,
    });
    final Object? list = r is Map ? r['teachers'] : null;
    return <(String, String)>[
      for (final Object? x in (list as List<Object?>? ?? <Object?>[]))
        if (x is Map) (x['uid'] as String, x['label'] as String? ?? 'Teacher'),
    ];
  }

  @override
  Future<void> decideLeave(String leaveId, {String? coverUid}) =>
      _call('decideLeave', <String, dynamic>{
        'leaveId': leaveId,
        'cover': coverUid != null,
        'coverUid': coverUid,
      });
}

/// The signed-in account's events repository; null in preview builds and
/// tests that don't set it.
// ponytail: one signed-in account at a time, like the other role scopes.
abstract final class EventsScope {
  static EventsRepository? active;
}
