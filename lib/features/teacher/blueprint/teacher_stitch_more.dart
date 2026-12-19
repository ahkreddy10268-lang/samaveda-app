import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';
import '../../branches/presentation/branches_screen.dart' show callAcademy;
import '../../student/blueprint/bp_kit.dart';
import 'teacher_stitch_students.dart';
import 'tp_shell.dart';

/// Google Stitch teacher batch C: Families (preview), Family Thread
/// (preview), Notifications (preview) and Faculty Help (everyone). The
/// thread composer keeps messages on this screen only.

Widget _muted(BuildContext context, String s) => Text(
  s,
  style: SvType.body.copyWith(color: SvColors.of(context).textSecondaryAa),
);

Widget _eyebrow(BuildContext context, String s) =>
    Text(s, style: SvType.label.copyWith(color: SvColors.of(context).gold700));

/// The Stitch empty card used by the batch C screens.
class _Pending extends StatelessWidget {
  const _Pending(this.title, this.message);
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => BpCard(
    sand: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          title,
          style: SvType.bodyBold.copyWith(
            color: SvColors.of(context).textPrimary,
          ),
        ),
        const SizedBox(height: SvSpace.s4),
        _muted(context, message),
      ],
    ),
  );
}

/// Stitch t-messages (preview).
class TeacherFamiliesStitch extends StatelessWidget {
  const TeacherFamiliesStitch({super.key});

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Family Updates',
    back: false,
    gap: 16,
    children: <Widget>[
      _eyebrow(context, 'Faculty · Families'),
      const _Pending(
        'No Family Threads Active',
        'Parent and guardian communication channels activate once your '
            'teaching batches are assigned under Academy Decision 5.',
      ),
      SvNavRow(
        iconData: Icons.forum_outlined,
        title: 'Preview: Family Thread',
        subtitle: 'Sample Parent (Sample) · Riya Sharma',
        onTap: () => tpOpen(context, const TeacherFamilyThread()),
      ),
    ],
  );
}

/// Stitch t-familythread (preview): new messages stay on this screen.
class TeacherFamilyThread extends StatefulWidget {
  const TeacherFamilyThread({super.key});

  @override
  State<TeacherFamilyThread> createState() => _TeacherFamilyThreadState();
}

class _TeacherFamilyThreadState extends State<TeacherFamilyThread> {
  static const Map<String, String> _quick = <String, String>{
    'Practice reminder': 'A gentle reminder to practise this week’s task.',
    'Class change': 'Please note a change to this week’s class time.',
    'Great progress': 'Riya is making great progress. Well done!',
  };

  final TextEditingController _text = TextEditingController();
  final List<(String, String, bool)> _messages = <(String, String, bool)>[
    (
      'Riya was unwell on Wednesday, sorry she missed class.',
      'Wed · 6:15 PM',
      false,
    ),
    (
      "Hope she's better. Please ask her to practise Lesson 5 at home.",
      'Wed · 7:40 PM',
      true,
    ),
    ('Will do. Is the recital piece decided?', 'Today · 9:10 AM', false),
  ];

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _send() {
    final String t = _text.text.trim();
    if (t.isEmpty) return;
    SvHaptics.light();
    setState(() {
      _messages.add((t, 'Just now', true));
      _text.clear();
    });
    showSvToast(
      context,
      'Added to local preview only. Real message delivery is not enabled.',
    );
  }

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Sample Parent (Sample)',
    gap: 12,
    children: <Widget>[
      _muted(context, 'Parent of Riya Sharma · Violin Foundation A'),
      _eyebrow(context, 'Messages are visible to the academy office.'),
      SvNavRow(
        iconData: Icons.person_outline,
        title: 'About Riya · Open student',
        subtitle: 'Attendance 92% · Practice 2 h 10 min this week (Sample)',
        onTap: () => tpOpen(
          context,
          const TeacherStudentWorkspace(name: 'Riya Sharma (Sample)'),
        ),
      ),
      for (final (String t, String m, bool me) in _messages)
        SvMessageBubble(text: t, meta: m, fromMe: me),
      Wrap(
        spacing: SvSpace.s8,
        runSpacing: SvSpace.s4,
        children: <Widget>[
          for (final MapEntry<String, String> q in _quick.entries)
            ActionChip(
              label: Text(q.key),
              onPressed: () => setState(() => _text.text = q.value),
            ),
        ],
      ),
      Row(
        children: <Widget>[
          Expanded(
            child: SvField(label: 'Message', controller: _text),
          ),
          IconButton(
            tooltip: 'Send',
            icon: const Icon(Icons.send_rounded),
            onPressed: _send,
          ),
        ],
      ),
    ],
  );
}

/// Stitch t-notifications (preview).
class TeacherNotificationsStitch extends StatelessWidget {
  const TeacherNotificationsStitch({super.key});

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Notifications',
    gap: 16,
    children: <Widget>[
      _eyebrow(context, 'Faculty · Notices'),
      const _Pending(
        'No Academy Notices Today',
        'Faculty operational updates, batch changes, and academy '
            'announcements appear here once teaching allocations are '
            'published.',
      ),
    ],
  );
}

/// Stitch t-support: true for every teacher, so it is not preview-only.
class TeacherHelpStitch extends StatelessWidget {
  const TeacherHelpStitch({super.key});

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Faculty Help',
    gap: 16,
    children: <Widget>[
      _eyebrow(context, 'Faculty · Support'),
      const _Pending(
        'Teaching Allocation & Access',
        'Batch assignments, attendance, and family messaging are governed '
            'by Academy Decision 5. Contact Academy Administration for '
            'branch scheduling updates.',
      ),
      SvPill(
        label: 'Call Academy Desk · 9866513521',
        icon: Icons.call_outlined,
        onPressed: () => callAcademy(context),
      ),
    ],
  );
}
