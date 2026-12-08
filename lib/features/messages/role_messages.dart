import 'package:material_ui/material_ui.dart';

import '../admin/presentation/admin_common.dart' show branchName;
import '../family/family_repository.dart';
import '../student/blueprint/bp_kit.dart';
import '../teacher/blueprint/tp_classes.dart' show dayKey;
import '../teacher/blueprint/tp_kit.dart';
import '../teacher/data/class_repository.dart';
import 'messages.dart';

const String _houseRules =
    'Text only. No calls or phone numbers. Questions about fees or class '
    'times go to the branch desk.';

void _open(BuildContext context, Widget page) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

Widget _note(String text) => BpCard(
  sand: true,
  child: Text(text, style: Bp.sans(14, color: Bp.muted)),
);

const String _loadError =
    "This couldn't be loaded. Check your connection and try again.";

/// PH01/PH02 with real records: a parent's conversations with the child's
/// teacher and the branch desk, the child's questions (read only) and
/// announcements.
class FamilyMessages extends StatelessWidget {
  const FamilyMessages({
    super.key,
    required this.guardianId,
    required this.studentId,
    required this.firstName,
    required this.repository,
  });

  final String guardianId;
  final String studentId;
  final String firstName;
  final MessagesRepository repository;

  @override
  Widget build(BuildContext context) => TpPage(
    children: <Widget>[
      const TpHeader(title: 'Messages', size: 32),
      const SizedBox(height: 8),
      StreamBuilder<List<Thread>>(
        stream: repository.familyThreads(guardianId),
        builder: (BuildContext context, AsyncSnapshot<List<Thread>> s) {
          final List<Thread> all = s.data ?? const <Thread>[];
          Thread? find(String kind) => all
              .where((Thread t) => t.kind == kind && t.studentId == studentId)
              .firstOrNull;
          Widget start(String label, String kind) => Padding(
            padding: const EdgeInsets.only(top: 10),
            child: BpButton(
              label,
              outlined: true,
              onPressed: () => _open(
                context,
                ThreadPage(
                  title: kind == 'teacher'
                      ? '$firstName’s teacher'
                      : 'Branch desk',
                  repository: repository,
                  mine: const <String>{'guardian'},
                  threadId: find(kind)?.id,
                  note: _houseRules,
                  firstMessage: (String text) => repository.sendMessage(
                    to: kind,
                    studentId: studentId,
                    text: text,
                  ),
                ),
              ),
            ),
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              start('Message $firstName’s teacher', 'teacher'),
              start('Message the branch desk', 'branch'),
              const TpSection('Conversations'),
              if (s.hasError)
                _note(_loadError)
              else if (!s.hasData)
                const Center(child: CircularProgressIndicator())
              else if (all.isEmpty)
                _note('No messages yet.')
              else
                for (final Thread t in all)
                  ThreadRow(
                    title: familyThreadTitle(t),
                    thread: t,
                    onTap: () => _open(
                      context,
                      ThreadPage(
                        title: familyThreadTitle(t),
                        repository: repository,
                        mine: const <String>{'guardian'},
                        threadId: t.id,
                        canWrite: t.kind != 'question',
                        note: t.kind == 'question' ? null : _houseRules,
                        readOnlyNote: t.kind == 'question'
                            ? 'You can read ${t.studentName.split(' ').first}’s '
                                  'questions and the teacher’s answers.'
                            : null,
                      ),
                    ),
                  ),
            ],
          );
        },
      ),
      const TpSection('Announcements'),
      StreamBuilder<List<Announcement>>(
        stream: repository.familyAnnouncements(guardianId),
        builder: (BuildContext context, AsyncSnapshot<List<Announcement>> s) {
          if (s.hasError) return _note(_loadError);
          if (!s.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (s.data!.isEmpty) return _note('No announcements yet.');
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (final Announcement a in s.data!)
                AnnouncementCard(
                  key: ValueKey<String>(a.id),
                  announcement: a,
                  onRead: () => repository.markAnnouncementRead(a.id),
                ),
            ],
          );
        },
      ),
    ],
  );
}

/// SE16/SE17: a student asks their class teacher. Questions after 9 pm reach
/// the teacher at 7:00 am.
class StudentQuestions extends StatelessWidget {
  const StudentQuestions({
    super.key,
    required this.studentId,
    required this.family,
    required this.repository,
  });

  final String studentId;
  final FamilyRepository family;
  final MessagesRepository repository;

  @override
  Widget build(BuildContext context) => StreamBuilder<List<Enrolment>>(
    stream: family.enrolments(studentId),
    builder: (BuildContext context, AsyncSnapshot<List<Enrolment>> e) {
      final String? teacher = e.data
          ?.map((Enrolment x) => x.teacherUid)
          .whereType<String>()
          .firstOrNull;
      if (e.hasData && teacher == null) {
        return TpPage(
          back: true,
          children: <Widget>[
            const TpHeader(title: 'Ask your teacher', size: 28),
            const SizedBox(height: 16),
            _note(
              'You can ask questions once you’re in a class with a teacher.',
            ),
          ],
        );
      }
      return StreamBuilder<List<Thread>>(
        stream: repository.studentThreads(studentId),
        builder: (BuildContext context, AsyncSnapshot<List<Thread>> t) {
          if (!e.hasData || !t.hasData) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          final String id = 'q_${studentId}_$teacher';
          final bool exists = t.data!.any((Thread x) => x.id == id);
          return ThreadPage(
            key: ValueKey<bool>(exists),
            title: 'Ask your teacher',
            repository: repository,
            mine: const <String>{'student'},
            threadId: exists ? id : null,
            note:
                'Your parent can read your questions. Questions sent after '
                '9 pm reach your teacher at 7:00 am. $_houseRules',
            firstMessage: (String text) =>
                repository.askQuestion(teacher!, text),
          );
        },
      );
    },
  );
}

/// TE13/TE16 with real records: students' questions and families' messages,
/// plus announcements to a class.
class TeacherInbox extends StatelessWidget {
  const TeacherInbox({
    super.key,
    required this.uid,
    required this.repository,
    required this.classes,
    this.now,
  });

  final String uid;
  final MessagesRepository repository;
  final ClassRepository classes;
  final DateTime? now;

  Future<void> _announce(BuildContext context) async {
    final DateTime today = now ?? DateTime.now();
    final List<ClassSession> next = await classes
        .sessions(
          uid,
          dayKey(today),
          dayKey(today.add(const Duration(days: 14))),
        )
        .first;
    final Map<String, String> batches = <String, String>{
      for (final ClassSession s in next)
        if (s.batchId.isNotEmpty) s.batchId: s.name,
    };
    if (!context.mounted) return;
    if (batches.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You have no classes in the next two weeks.'),
        ),
      );
      return;
    }
    _open(
      context,
      AnnouncementComposer(
        audiences: <(String, String)>[
          for (final MapEntry<String, String> b in batches.entries)
            (b.value, b.key),
        ],
        send: (String id, String title, String body) =>
            repository.sendAnnouncement(batchId: id, title: title, body: body),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int at = (now ?? DateTime.now()).millisecondsSinceEpoch;
    return TpPage(
      children: <Widget>[
        const TpHeader(title: 'Families', size: 32),
        const SizedBox(height: 8),
        Text(
          'Questions sent after 9 pm appear here at 7:00 am.',
          style: Bp.sans(13, color: Bp.muted),
        ),
        const SizedBox(height: 12),
        BpButton(
          'New announcement',
          outlined: true,
          onPressed: () => _announce(context),
        ),
        const TpSection('Questions and messages'),
        StreamBuilder<List<Thread>>(
          stream: repository.teacherThreads(uid),
          builder: (BuildContext context, AsyncSnapshot<List<Thread>> s) {
            if (s.hasError) return _note(_loadError);
            if (!s.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final List<Thread> shown = <Thread>[
              for (final Thread t in s.data!)
                if (t.deliverAt <= at) t,
            ];
            if (shown.isEmpty) return _note('No questions or messages yet.');
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (final Thread t in shown)
                  ThreadRow(
                    title: t.kind == 'question'
                        ? '${staffThreadTitle(t)} · question'
                        : staffThreadTitle(t),
                    thread: t,
                    needsReply: t.waiting,
                    onTap: () => _open(
                      context,
                      ThreadPage(
                        title: staffThreadTitle(t),
                        repository: repository,
                        mine: const <String>{'teacher'},
                        threadId: t.id,
                        holdUntilDelivered: true,
                        note: _houseRules,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        const TpSection('Your announcements'),
        StreamBuilder<List<Announcement>>(
          stream: repository.sentAnnouncements(uid),
          builder: (BuildContext context, AsyncSnapshot<List<Announcement>> s) {
            if (s.hasError) return _note(_loadError);
            if (!s.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            if (s.data!.isEmpty) return _note('No announcements sent yet.');
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (final Announcement a in s.data!)
                  AnnouncementCard(announcement: a, showReads: true),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// PH02/AE13 for branch staff and admins: families' messages to the desk
/// and announcements to a branch.
class BranchInbox extends StatelessWidget {
  const BranchInbox({
    super.key,
    required this.uid,
    required this.branches,
    required this.isAdmin,
    required this.repository,
  });

  final String uid;
  final List<String> branches;
  final bool isAdmin;
  final MessagesRepository repository;

  @override
  Widget build(BuildContext context) => TpPage(
    back: true,
    children: <Widget>[
      const TpHeader(title: 'Family messages', size: 30),
      const SizedBox(height: 12),
      BpButton(
        'New announcement',
        outlined: true,
        onPressed: () => _open(
          context,
          AnnouncementComposer(
            audiences: <(String, String)>[
              for (final String b in branches) ('${branchName(b)} families', b),
            ],
            send: (String id, String title, String body) => repository
                .sendAnnouncement(branchId: id, title: title, body: body),
          ),
        ),
      ),
      const TpSection('Messages to the desk'),
      StreamBuilder<List<Thread>>(
        stream: repository.branchThreads(isAdmin ? null : branches),
        builder: (BuildContext context, AsyncSnapshot<List<Thread>> s) {
          if (s.hasError) return _note(_loadError);
          if (!s.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (s.data!.isEmpty) return _note('No messages yet.');
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (final Thread t in s.data!)
                ThreadRow(
                  title: '${staffThreadTitle(t)} · ${branchName(t.branchId)}',
                  thread: t,
                  needsReply: t.waiting,
                  onTap: () => _open(
                    context,
                    ThreadPage(
                      title: staffThreadTitle(t),
                      repository: repository,
                      mine: const <String>{'staff'},
                      threadId: t.id,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
      const TpSection('Your announcements'),
      StreamBuilder<List<Announcement>>(
        stream: repository.sentAnnouncements(uid),
        builder: (BuildContext context, AsyncSnapshot<List<Announcement>> s) {
          if (s.hasError) return _note(_loadError);
          if (!s.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (s.data!.isEmpty) return _note('No announcements sent yet.');
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (final Announcement a in s.data!)
                AnnouncementCard(announcement: a, showReads: true),
            ],
          );
        },
      ),
    ],
  );
}
