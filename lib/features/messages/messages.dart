import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';

import '../../core/backend/backend.dart';
import '../../core/backend/offline.dart';
import '../admin/data/academy_repository.dart' show AcademyFailure;
import '../admin/presentation/admin_common.dart' show failureMessage;
import '../student/blueprint/bp_kit.dart';
import '../teacher/blueprint/tp_classes.dart' show dayKey, dayLabel;
import '../teacher/blueprint/tp_kit.dart';

// D90 step 6: student questions (SE16/TE16), parent ↔ teacher and parent ↔
// branch messages (PH01/PH02/TE13), and announcements (TE15/AE13).

typedef Json = Map<String, dynamic>;

/// A conversation (`threads/{id}`).
@immutable
class Thread {
  const Thread({
    required this.id,
    required this.kind,
    required this.studentName,
    required this.branchId,
    this.studentFirstName = '',
    required this.lastAt,
    required this.lastFrom,
    required this.deliverAt,
    this.studentId = '',
    this.waiting = false,
  });

  factory Thread.fromJson(String id, Json d) => Thread(
    id: id,
    kind: d['kind'] as String? ?? 'teacher',
    studentName: d['studentName'] as String? ?? '',
    studentFirstName: d['studentFirstName'] as String? ?? '',
    studentId: d['studentId'] as String? ?? '',
    branchId: d['branchId'] as String? ?? '',
    lastAt: (d['lastAt'] as num?)?.toInt() ?? 0,
    lastFrom: d['lastFrom'] as String? ?? '',
    deliverAt: (d['deliverAt'] as num?)?.toInt() ?? 0,
    waiting: d['waiting'] == true,
  );

  final String id;

  /// question · teacher · branch.
  final String kind;
  final String studentName;

  /// Empty on threads made before it was stored; [firstName] falls back.
  final String studentFirstName;

  String get firstName => studentFirstName.isNotEmpty
      ? studentFirstName
      : studentName.split(' ').first;
  final String studentId;
  final String branchId;

  /// Milliseconds since epoch.
  final int lastAt;

  /// student · guardian · teacher · staff.
  final String lastFrom;
  final int deliverAt;

  /// The family or student is waiting for a reply.
  final bool waiting;
}

/// One message in a thread.
@immutable
class ThreadMessage {
  const ThreadMessage({
    required this.from,
    required this.text,
    required this.sentAt,
    required this.deliverAt,
  });

  factory ThreadMessage.fromJson(String id, Json d) => ThreadMessage(
    from: d['from'] as String? ?? '',
    text: d['text'] as String? ?? '',
    sentAt: (d['sentAt'] as num?)?.toInt() ?? 0,
    deliverAt: (d['deliverAt'] as num?)?.toInt() ?? 0,
  );

  final String from;
  final String text;
  final int sentAt;
  final int deliverAt;
}

/// A notice to families (`announcements/{id}`).
@immutable
class Announcement {
  const Announcement({
    required this.id,
    required this.title,
    required this.body,
    required this.from,
    required this.sentAt,
    this.readCount = 0,
    this.families = 0,
  });

  factory Announcement.fromJson(String id, Json d) => Announcement(
    id: id,
    title: d['title'] as String? ?? '',
    body: d['body'] as String? ?? '',
    from: d['from'] as String? ?? 'SaMaVeDa Music Academy',
    sentAt: (d['sentAt'] as num?)?.toInt() ?? 0,
    readCount: (d['readCount'] as num?)?.toInt() ?? 0,
    families: (d['guardianIds'] as List<Object?>?)?.length ?? 0,
  );

  final String id;
  final String title;
  final String body;
  final String from;
  final int sentAt;
  final int readCount;
  final int families;
}

/// Reads the security rules allow for the signed-in role, and the functions
/// for every write.
abstract interface class MessagesRepository {
  Stream<List<Thread>> familyThreads(String guardianId);
  Stream<List<Thread>> teacherThreads(String uid);
  Stream<List<Thread>> studentThreads(String studentId);

  /// Branch desk threads; null [branches] means all (admins).
  Stream<List<Thread>> branchThreads(List<String>? branches);
  Stream<List<ThreadMessage>> messages(String threadId);
  Stream<List<Announcement>> familyAnnouncements(String guardianId);
  Stream<List<Announcement>> sentAnnouncements(String uid);

  Future<String> askQuestion(String teacherUid, String text);

  /// A reply in [threadId], or a parent's first message `to` teacher/branch.
  Future<String> sendMessage({
    String? threadId,
    String? to,
    String? studentId,
    required String text,
  });

  /// Teachers pass [batchId]; staff and admins pass [branchId]. Returns the
  /// number of families.
  Future<int> sendAnnouncement({
    String? batchId,
    String? branchId,
    required String title,
    required String body,
  });

  Future<void> markAnnouncementRead(String id);
}

class FirestoreMessagesRepository implements MessagesRepository {
  FirestoreMessagesRepository({
    FirebaseFirestore? firestore,
    FirebaseFunctions? functions,
  }) : _db = firestore ?? FirebaseFirestore.instance,
       _fn = functions;

  final FirebaseFirestore _db;
  final FirebaseFunctions? _fn;

  CollectionReference<Json> get _threads => _db.collection('threads');

  Stream<List<T>> _list<T>(
    Query<Json> q,
    T Function(String, Json) map,
    int Function(T, T) order,
  ) => q.snapshots().map(
    (QuerySnapshot<Json> s) => <T>[
      for (final QueryDocumentSnapshot<Json> d in s.docs) map(d.id, d.data()),
    ]..sort(order),
  );

  static int _newest(Thread a, Thread b) => b.lastAt.compareTo(a.lastAt);
  static int _latest(Announcement a, Announcement b) =>
      b.sentAt.compareTo(a.sentAt);

  @override
  Stream<List<Thread>> familyThreads(String guardianId) => _list(
    _threads.where('guardianIds', arrayContains: guardianId).limit(50),
    Thread.fromJson,
    _newest,
  );

  @override
  Stream<List<Thread>> teacherThreads(String uid) => _list(
    _threads.where('staffUid', isEqualTo: uid).limit(100),
    Thread.fromJson,
    _newest,
  );

  @override
  Stream<List<Thread>> studentThreads(String studentId) => _list(
    _threads
        .where('kind', isEqualTo: 'question')
        .where('studentId', isEqualTo: studentId),
    Thread.fromJson,
    _newest,
  );

  @override
  Stream<List<Thread>> branchThreads(List<String>? branches) {
    Query<Json> q = _threads.where('kind', isEqualTo: 'branch');
    if (branches != null) q = q.where('branchId', whereIn: branches);
    return _list(q.limit(100), Thread.fromJson, _newest);
  }

  @override
  Stream<List<ThreadMessage>> messages(String threadId) => _list(
    _threads.doc(threadId).collection('messages').limit(200),
    ThreadMessage.fromJson,
    (ThreadMessage a, ThreadMessage b) => a.sentAt.compareTo(b.sentAt),
  );

  @override
  Stream<List<Announcement>> familyAnnouncements(String guardianId) => _list(
    _db
        .collection('announcements')
        .where('guardianIds', arrayContains: guardianId)
        .limit(30),
    Announcement.fromJson,
    _latest,
  );

  @override
  Stream<List<Announcement>> sentAnnouncements(String uid) => _list(
    _db.collection('announcements').where('sentBy', isEqualTo: uid).limit(30),
    Announcement.fromJson,
    _latest,
  );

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

  String _id(Object? r) => r is Map ? (r['threadId'] as String? ?? '') : '';

  @override
  Future<String> askQuestion(String teacherUid, String text) async => _id(
    await _call('askQuestion', <String, dynamic>{
      'teacherUid': teacherUid,
      'text': text,
    }),
  );

  @override
  Future<String> sendMessage({
    String? threadId,
    String? to,
    String? studentId,
    required String text,
  }) async => _id(
    await _call('sendMessage', <String, dynamic>{
      'threadId': ?threadId,
      'to': ?to,
      'studentId': ?studentId,
      'text': text,
    }),
  );

  @override
  Future<int> sendAnnouncement({
    String? batchId,
    String? branchId,
    required String title,
    required String body,
  }) async {
    final Object? r = await _call('sendAnnouncement', <String, dynamic>{
      'batchId': ?batchId,
      'branchId': ?branchId,
      'title': title,
      'body': body,
    });
    return r is Map ? (r['families'] as num?)?.toInt() ?? 0 : 0;
  }

  @override
  Future<void> markAnnouncementRead(String id) =>
      _call('markAnnouncementRead', <String, dynamic>{'announcementId': id});
}

/// Makes the messages repository reachable from role pages, including pages
/// pushed above the role shell. Null in preview builds and tests without it.
class MessagesScope extends InheritedWidget {
  const MessagesScope({
    super.key,
    required this.repository,
    required super.child,
  });

  final MessagesRepository repository;

  // ponytail: one signed-in account at a time; pushed pages fall back to it.
  static MessagesScope? active;

  static MessagesRepository? of(BuildContext context) =>
      (context.dependOnInheritedWidgetOfExactType<MessagesScope>() ?? active)
          ?.repository;

  @override
  bool updateShouldNotify(MessagesScope old) => repository != old.repository;
}

class MessagesHost extends StatefulWidget {
  const MessagesHost({
    super.key,
    required this.repository,
    required this.child,
  });

  final MessagesRepository repository;
  final Widget child;

  @override
  State<MessagesHost> createState() => _MessagesHostState();
}

class _MessagesHostState extends State<MessagesHost> {
  @override
  void dispose() {
    MessagesScope.active = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MessagesScope.active = MessagesScope(
    repository: widget.repository,
    child: widget.child,
  );
}

// ------------------------------------------------------------------ labels

/// "Thu 10 Dec, 5:30 pm" or "5:30 pm" today.
String whenLabel(int ms, {DateTime? now}) {
  final DateTime t = DateTime.fromMillisecondsSinceEpoch(ms);
  final int h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final String time =
      '$h:${t.minute.toString().padLeft(2, '0')} ${t.hour >= 12 ? 'pm' : 'am'}';
  final String day = dayKey(t);
  return day == dayKey(now ?? DateTime.now())
      ? time
      : '${dayLabel(day)}, $time';
}

/// What a family member sees as the thread's name. No faculty names.
String familyThreadTitle(Thread t) => switch (t.kind) {
  'question' => '${t.firstName}’s questions',
  'branch' => 'Branch desk',
  _ => '${t.firstName}’s teacher',
};

/// What a teacher or the desk sees as the thread's name.
String staffThreadTitle(Thread t) => switch (t.kind) {
  'question' => t.studentName,
  _ => '${t.studentName}’s family',
};

const Map<String, String> _who = <String, String>{
  'student': 'Student',
  'guardian': 'Parent',
  'teacher': 'Teacher',
  'staff': 'Branch desk',
};

// ----------------------------------------------------------------- screens

/// One conversation with a reply box. [mine] are the senders shown on the
/// right. Staff viewers ([holdUntilDelivered]) don't see a question before
/// its 7:00 delivery time; the sender sees "Delivered at 7:00 am".
class ThreadPage extends StatefulWidget {
  const ThreadPage({
    super.key,
    required this.title,
    required this.repository,
    required this.mine,
    this.threadId,
    this.firstMessage,
    this.canWrite = true,
    this.holdUntilDelivered = false,
    this.readOnlyNote,
    this.note,
    this.now,
  });

  final String title;
  final MessagesRepository repository;
  final Set<String> mine;

  /// Null until the first message creates the thread.
  final String? threadId;

  /// Sends the first message and returns the new thread id.
  final Future<String> Function(String text)? firstMessage;
  final bool canWrite;
  final bool holdUntilDelivered;
  final String? readOnlyNote;

  /// House rules shown above the box ("Text only…").
  final String? note;
  final DateTime? now;

  @override
  State<ThreadPage> createState() => _ThreadPageState();
}

class _ThreadPageState extends State<ThreadPage> {
  late String? _id = widget.threadId;
  late Stream<List<ThreadMessage>>? _stream = _id == null
      ? null
      : widget.repository.messages(_id!);
  final TextEditingController _text = TextEditingController();
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final String text = _text.text.trim();
    if (text.isEmpty) return setState(() => _error = 'Write a message.');
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final String? id = _id;
      if (id == null) {
        final String created = await widget.firstMessage!(text);
        setState(() {
          _id = created;
          _stream = widget.repository.messages(created);
        });
      } else {
        await widget.repository.sendMessage(threadId: id, text: text);
      }
      _text.clear();
    } on AcademyFailure catch (f) {
      if (mounted) {
        setState(
          () => _error = f.message == 'no-teacher-yet'
              ? 'A teacher is assigned when your child joins a class. '
                    'Message the branch desk until then.'
              : failureMessage(f),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final int now = (widget.now ?? DateTime.now()).millisecondsSinceEpoch;
    final Stream<List<ThreadMessage>>? stream = _stream;
    return TpPage(
      back: true,
      bottom: widget.canWrite
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (_error case final String e)
                  Padding(
                    padding: const EdgeInsets.only(bottom: SvSpace.s8),
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        e,
                        style: Bp.sans(14, weight: Bp.semi, color: Bp.danger),
                      ),
                    ),
                  ),
                TextField(
                  controller: _text,
                  enabled: !_sending,
                  minLines: 1,
                  maxLines: 4,
                  maxLength: 1000,
                  decoration: const InputDecoration(labelText: 'Message'),
                ),
                BpButton(
                  _sending ? 'Sending…' : 'Send',
                  onPressed: _sending ? null : _send,
                ),
              ],
            )
          : null,
      children: <Widget>[
        TpHeader(title: widget.title, size: 28),
        if (widget.note case final String n) ...<Widget>[
          const SizedBox(height: SvSpace.s8),
          Text(n, style: Bp.sans(13, color: Bp.muted)),
        ],
        const SizedBox(height: SvSpace.s16),
        if (stream == null)
          _Note('No messages yet.')
        else
          StreamBuilder<List<ThreadMessage>>(
            stream: stream,
            builder:
                (BuildContext context, AsyncSnapshot<List<ThreadMessage>> s) {
                  if (s.hasError) {
                    return _Note(
                      "Messages couldn't be loaded. Check your connection.",
                    );
                  }
                  if (!s.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final List<ThreadMessage> shown = <ThreadMessage>[
                    for (final ThreadMessage m in s.data!)
                      if (!widget.holdUntilDelivered ||
                          widget.mine.contains(m.from) ||
                          m.deliverAt <= now)
                        m,
                  ];
                  if (shown.isEmpty) return _Note('No messages yet.');
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      for (final ThreadMessage m in shown)
                        _Bubble(
                          message: m,
                          mine: widget.mine.contains(m.from),
                          held: m.deliverAt > now,
                        ),
                    ],
                  );
                },
          ),
        if (widget.readOnlyNote case final String n) ...<Widget>[
          const SizedBox(height: SvSpace.s12),
          Text(n, style: Bp.sans(13, color: Bp.muted)),
        ],
      ],
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => BpCard(
    sand: true,
    child: Text(text, style: Bp.sans(14, color: Bp.muted)),
  );
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.message,
    required this.mine,
    required this.held,
  });
  final ThreadMessage message;
  final bool mine;
  final bool held;

  @override
  Widget build(BuildContext context) => Align(
    alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
    child: Container(
      constraints: const BoxConstraints(maxWidth: 320),
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(SvSpace.s12),
      decoration: BoxDecoration(
        color: mine ? Bp.maroon : Bp.sand,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (!mine)
            Text(
              _who[message.from] ?? '',
              style: Bp.sans(12, weight: Bp.semi, color: Bp.muted),
            ),
          Text(
            message.text,
            style: Bp.sans(15, color: mine ? Bp.white : Bp.ink),
          ),
          const SizedBox(height: SvSpace.s4),
          Text(
            held
                ? 'Sent · delivered to your teacher at 7:00 am'
                : whenLabel(message.sentAt),
            style: Bp.sans(11, color: mine ? Bp.white : Bp.muted),
          ),
        ],
      ),
    ),
  );
}

/// A row in a list of threads.
class ThreadRow extends StatelessWidget {
  const ThreadRow({
    super.key,
    required this.title,
    required this.thread,
    required this.onTap,
    this.needsReply = false,
  });

  final String title;
  final Thread thread;
  final VoidCallback onTap;
  final bool needsReply;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: BpCard(
      sand: true,
      onTap: onTap,
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: Bp.sans(15, weight: Bp.semi)),
                Text(
                  'Last message ${whenLabel(thread.lastAt)}',
                  style: Bp.sans(13, color: Bp.muted),
                ),
              ],
            ),
          ),
          if (needsReply)
            const TpPill('Needs a reply', color: Bp.maroon, fill: Bp.white),
        ],
      ),
    ),
  );
}

/// An announcement as a family sees it; marks it read once shown.
class AnnouncementCard extends StatefulWidget {
  const AnnouncementCard({
    super.key,
    required this.announcement,
    this.onRead,
    this.showReads = false,
  });

  final Announcement announcement;
  final Future<void> Function()? onRead;

  /// The sender's view: "Read by 5 of 6 families" (TE13).
  final bool showReads;

  @override
  State<AnnouncementCard> createState() => _AnnouncementCardState();
}

class _AnnouncementCardState extends State<AnnouncementCard> {
  @override
  void initState() {
    super.initState();
    // Read receipts are best effort; a failure changes nothing on screen.
    widget.onRead?.call().catchError((Object _) {});
  }

  @override
  Widget build(BuildContext context) {
    final Announcement a = widget.announcement;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: BpCard(
        sand: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(a.title, style: Bp.serif(18)),
            Text(
              '${a.from} · ${whenLabel(a.sentAt)}',
              style: Bp.sans(12, color: Bp.muted),
            ),
            const SizedBox(height: 6),
            Text(a.body, style: Bp.sans(14)),
            if (widget.showReads) ...<Widget>[
              const SizedBox(height: 6),
              Text(
                'Read by ${a.readCount} of ${a.families} '
                '${a.families == 1 ? 'family' : 'families'}',
                style: Bp.sans(12, weight: Bp.semi, color: Bp.goldInk),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// TE15/AE13: write an announcement to [audience] (a class or a branch).
class AnnouncementComposer extends StatefulWidget {
  const AnnouncementComposer({
    super.key,
    required this.audiences,
    required this.send,
  });

  /// Choices: (label, id).
  final List<(String, String)> audiences;
  final Future<int> Function(String id, String title, String body) send;

  @override
  State<AnnouncementComposer> createState() => _AnnouncementComposerState();
}

class _AnnouncementComposerState extends State<AnnouncementComposer> {
  late String? _to = widget.audiences.length == 1
      ? widget.audiences.first.$2
      : null;
  final TextEditingController _title = TextEditingController();
  final TextEditingController _body = TextEditingController();
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final String title = _title.text.trim();
    final String body = _body.text.trim();
    final String? error = _to == null
        ? 'Choose who it goes to.'
        : title.length < 3
        ? 'Write a short title.'
        : body.length < 3
        ? 'Write the message.'
        : null;
    setState(() => _error = error);
    if (error != null) return;
    setState(() => _sending = true);
    final void Function(String) toast = svToaster(context);
    final NavigatorState nav = Navigator.of(context);
    try {
      final int n = await widget.send(_to!, title, body);
      nav.pop();
      toast('Announcement sent to $n ${n == 1 ? 'family' : 'families'}.');
    } on AcademyFailure catch (f) {
      if (mounted) {
        setState(
          () => _error = f.message == 'no-families'
              ? 'No families to send to yet.'
              : failureMessage(f),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) => TpPage(
    back: true,
    bottom: BpButton(
      _sending ? 'Sending…' : 'Send announcement',
      onPressed: _sending ? null : _send,
    ),
    children: <Widget>[
      const TpHeader(title: 'New announcement', size: 28),
      const SizedBox(height: SvSpace.s8),
      Text(
        'Families see it in their app. For one family, send a message instead.',
        style: Bp.sans(13, color: Bp.muted),
      ),
      const SizedBox(height: SvSpace.s16),
      Text('To', style: Bp.sans(14, weight: Bp.semi)),
      const SizedBox(height: SvSpace.s8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: <Widget>[
          for (final (String label, String id) in widget.audiences)
            ChoiceChip(
              label: Text(label),
              selected: _to == id,
              onSelected: _sending ? null : (_) => setState(() => _to = id),
            ),
        ],
      ),
      const SizedBox(height: SvSpace.s16),
      TextField(
        controller: _title,
        enabled: !_sending,
        maxLength: 80,
        decoration: const InputDecoration(labelText: 'Title'),
      ),
      TextField(
        controller: _body,
        enabled: !_sending,
        minLines: 3,
        maxLines: 8,
        maxLength: 1000,
        decoration: const InputDecoration(labelText: 'Message'),
      ),
      if (_error case final String e)
        Semantics(
          liveRegion: true,
          child: Text(
            e,
            style: Bp.sans(14, weight: Bp.semi, color: Bp.danger),
          ),
        ),
    ],
  );
}
