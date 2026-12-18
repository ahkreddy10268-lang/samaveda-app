import 'package:material_ui/material_ui.dart';

import '../../../core/content/academy_channels.dart';
import '../../../core/platform/external_links.dart';
import '../../../design_system/design_system.dart';
import '../../branches/presentation/branches_screen.dart' show callAcademy;
import '../../messages/messages.dart';
import '../../messages/role_messages.dart';
import '../../student/blueprint/bp_kit.dart';
import 'parent_data.dart';
import 'parent_stitch_child.dart' show ParentEmpty, ParentRiyaz;
import 'parent_stitch_fees.dart' show ParentFeesScreen;
import 'pp_shell.dart';

/// Google Stitch parent batch C: Family Engagement Hub, teacher message
/// thread, notifications and their detail, Help & Support and Settings.
/// Sample conversations show on the owner's preview data only; nothing is
/// ever delivered to a teacher or synced to a server from here.

/// Eyebrow, subtitle and, on sample data, the preview banner.
List<Widget> _intro(
  BuildContext context,
  String eyebrow,
  String subtitle, [
  String? banner,
]) {
  final SvColors c = SvColors.of(context);
  final bool sample = ParentScope.of(context).data.synthetic;
  return <Widget>[
    Text(eyebrow, style: SvType.label.copyWith(color: c.gold700)),
    Text(subtitle, style: SvType.body.copyWith(color: c.textSecondaryAa)),
    if (sample && banner != null)
      BpCard(
        sand: true,
        padding: 12,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'ILLUSTRATIVE PREVIEW',
              style: SvType.overline.copyWith(color: c.gold700),
            ),
            Text(banner, style: SvType.caption.copyWith(color: c.textPrimary)),
          ],
        ),
      ),
  ];
}

Widget _body(BuildContext context, String s, {bool bold = false}) => Text(
  s,
  style: (bold ? SvType.bodyBold : SvType.body).copyWith(
    color: bold
        ? SvColors.of(context).textPrimary
        : SvColors.of(context).textSecondaryAa,
  ),
);

String _first(BuildContext context, int child) {
  final List<ParentChild> kids = ParentScope.of(context).data.children;
  return child < kids.length ? kids[child].firstName : '';
}

String _parent(BuildContext context) =>
    ParentScope.of(context).data.parentName?.split(' ').first ?? 'Parent';

// ---------------------------------------------------------- sample data

/// Teacher, role and messages (sender, time, text) for each preview child.
/// `{c}` is the child's first name, `{p}` the parent's.
const List<(String, String, List<(String, String, String)>)> _threads =
    <(String, String, List<(String, String, String)>)>[
      (
        'Guru Ananya Lakshmi',
        'Carnatic Vocal · Gachibowli',
        <(String, String, String)>[
          (
            'teacher',
            '10:15 AM',
            'Namaste {p}, {c} practised Sarali Varisai and Mayamalavagowla '
                "alankaras with steady shruti alignment in today's session.",
          ),
          (
            'parent',
            '10:42 AM',
            'Thank you, Guruji. She enjoyed practising the slower tempo at '
                'home this week.',
          ),
          (
            'teacher',
            '11:05 AM',
            'Wonderful. Please continue 10 minutes of tanpura-aligned '
                "practice before Saturday's class.",
          ),
        ],
      ),
      (
        'Guru Sai Charan',
        'Keyboard Faculty · Kondapur',
        <(String, String, String)>[
          (
            'teacher',
            'Yesterday · 4:30 PM',
            "Namaste {p}, {c}'s left-hand chord transitions are much smoother "
                'this week.',
          ),
          (
            'parent',
            'Yesterday · 6:10 PM',
            'Thank you! Should he focus on any specific finger exercises '
                'before Sunday?',
          ),
          (
            'teacher',
            'Yesterday · 6:25 PM',
            'Yes, 10 minutes of daily C-major scale with a slow metronome will '
                'help.',
          ),
        ],
      ),
    ];

/// One sample notification.
typedef ParentNote = ({
  String category,
  String title,
  String body,
  String time,
  int? child,
  bool unread,
});

const List<ParentNote> parentNotes = <ParentNote>[
  (
    category: 'Messages',
    title: 'New note from Guru Ananya Lakshmi',
    body:
        '{c0} practised Sarali Varisai and Mayamalavagowla alankaras with '
        'steady shruti alignment.',
    time: '10:15 AM',
    child: 0,
    unread: true,
  ),
  (
    category: 'Events',
    title: 'Annual Classical Music Showcase',
    body:
        'Families are invited to our December 2026 student showcase at '
        'Gachibowli.',
    time: '12 Dec 2026',
    child: null,
    unread: true,
  ),
  (
    category: 'Practice',
    title: 'Riyaz reminder for Keyboard batch',
    body:
        "10 minutes of daily C-major scale practice recommended before "
        "Sunday's session.",
    time: 'Yesterday',
    child: 1,
    unread: false,
  ),
  (
    category: 'Fees',
    title: 'Term fee receipt recorded',
    body: 'Sample fee summary is available in your Payments view.',
    time: '08 Dec 2026',
    child: 0,
    unread: false,
  ),
];

String _fill(BuildContext context, String s, int child) => s
    .replaceAll('{c}', _first(context, child))
    .replaceAll('{c0}', _first(context, 0))
    .replaceAll('{p}', _parent(context));

// ------------------------------------------------------------------ hub

/// Stitch parent-family-engagement-hub (Hub tab). Real accounts with
/// messaging get the real family thread.
class AcademyMessages extends StatefulWidget {
  const AcademyMessages({super.key});

  @override
  State<AcademyMessages> createState() => _AcademyMessagesState();
}

class _AcademyMessagesState extends State<AcademyMessages> {
  /// 0 = all children, otherwise child index + 1.
  int _child = 0;

  @override
  Widget build(BuildContext context) {
    final ParentScope scope = ParentScope.of(context);
    final MessagesRepository? messages = MessagesScope.of(context);
    final String? gid = scope.data.guardianId;
    final ParentChild? child = scope.current;
    final String? childId = child?.record?.id;
    if (messages != null &&
        gid != null &&
        childId != null &&
        !scope.data.synthetic) {
      return FamilyMessages(
        guardianId: gid,
        studentId: childId,
        firstName: child!.firstName,
        repository: messages,
      );
    }
    final bool sample = scope.data.synthetic;
    final int kids = scope.data.children.length;
    return BpPage(
      title: 'Family Engagement Hub',
      back: false,
      gap: 16,
      children: <Widget>[
        ..._intro(
          context,
          'Parent Space',
          kids == 1
              ? "Stay connected with ${child!.firstName}'s learning journey "
                    'and the SaMaVeDa Academy.'
              : "Stay connected with your child's learning journey and the "
                    'SaMaVeDa Academy.',
          'Sample conversations and announcements below are for design '
              'demonstration only, not live academy messages.',
        ),
        if (sample && kids > 1)
          BpChips(
            labels: <String>[
              'All Children',
              for (final ParentChild c in scope.data.children) c.name,
            ],
            selected: _child,
            onSelected: (int i) => setState(() => _child = i),
          ),
        const SvSectionHeader(title: 'Teacher Communication'),
        if (!sample) ...<Widget>[
          ParentEmpty(
            Icons.forum_outlined,
            'Teacher messaging is not available just yet.',
            "Your family's teacher messages and class updates will appear "
                'here once the academy enables messaging. Until then, you can '
                'explore approved academy information in Discover.',
          ),
          SvPill(
            label: 'Open Discover',
            onPressed: () => scope.selectTab(ParentShell.discover),
          ),
          SvPill(
            label: 'Contact the Academy',
            style: SvPillStyle.outlined,
            onPressed: () => callAcademy(context),
          ),
        ] else
          for (int i = 0; i < kids && i < _threads.length; i++)
            if (_child == 0 || _child == i + 1) _TeacherCard(child: i),
        const SvSectionHeader(title: 'Academy Announcements'),
        if (!sample)
          const ParentEmpty(
            Icons.campaign_outlined,
            'No academy announcements at the moment',
            'Published academy-wide notices and schedule updates will appear '
                'here when posted for your family.',
          )
        else ...<Widget>[
          _Announcement(
            tag: 'Pinned · Family-Wide',
            date: '12 Dec 2026',
            title: 'Annual Classical Music Showcase — December 2026',
            body:
                'Families are invited to our year-end student showcase. Tap to '
                'view published academy events.',
            onTap: () => scope.selectTab(ParentShell.discover),
          ),
          const _Announcement(
            tag: 'Family-Wide · Notice',
            date: '10 Dec 2026',
            title: 'Winter Break Schedule Reminder',
            body:
                'Sample announcement: Regular weekend batches pause 25 Dec – '
                '1 Jan and resume on Saturday, 2 Jan.',
          ),
        ],
        const SvSectionHeader(title: 'Notifications'),
        SvNavRow(
          iconData: Icons.notifications_none_outlined,
          title: 'Open Notifications Centre',
          subtitle: sample
              ? 'View sample alerts, class updates, and event notices'
              : "You're all caught up · Alerts appear when enabled",
          onTap: () => ppOpen(context, const ParentNotifications()),
        ),
      ],
    );
  }
}

class _TeacherCard extends StatelessWidget {
  const _TeacherCard({required this.child});
  final int child;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final (String teacher, String role, List<(String, String, String)> msgs) =
        _threads[child];
    final (_, String time, String text) = msgs.first;
    return BpCard(
      onTap: () => ppOpen(context, MessageDetail(child: child)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(teacher, style: SvType.bodyBold.copyWith(color: c.textPrimary)),
          Text(
            '$role · $time',
            style: SvType.caption.copyWith(color: c.textSecondaryAa),
          ),
          const SizedBox(height: SvSpace.s8),
          Text(
            '${child == 0 ? 'Teacher message' : 'Class update'} — '
            '${_first(context, child)}',
            style: SvType.caption.copyWith(color: c.gold700),
          ),
          _body(context, _fill(context, text, child)),
          SvTextAction(
            label: 'Message',
            onPressed: () => ppOpen(context, MessageDetail(child: child)),
          ),
        ],
      ),
    );
  }
}

class _Announcement extends StatelessWidget {
  const _Announcement({
    required this.tag,
    required this.date,
    required this.title,
    required this.body,
    this.onTap,
  });

  final String tag;
  final String date;
  final String title;
  final String body;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return BpCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            '$tag · $date',
            style: SvType.caption.copyWith(color: c.gold700),
          ),
          _body(context, title, bold: true),
          _body(context, body),
        ],
      ),
    );
  }
}

// --------------------------------------------------------------- thread

/// Stitch parent-message-detail. On sample data the composer adds to a local
/// preview only; nothing reaches a teacher.
class MessageDetail extends StatefulWidget {
  const MessageDetail({super.key, this.child});

  /// Preview child whose thread to show; the selected child when null.
  final int? child;

  @override
  State<MessageDetail> createState() => _MessageDetailState();
}

class _MessageDetailState extends State<MessageDetail> {
  final TextEditingController _text = TextEditingController();
  final List<String> _sent = <String>[];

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
      _sent.add(t);
      _text.clear();
    });
    showSvToast(
      context,
      'Added to local preview only. Real message delivery is not enabled.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final ParentScope scope = ParentScope.of(context);
    final SvColors c = SvColors.of(context);
    if (!scope.data.synthetic) {
      return BpPage(
        title: 'Teacher Messaging',
        gap: 16,
        children: <Widget>[
          const ParentEmpty(
            Icons.forum_outlined,
            'Messaging is not enabled yet',
            'Direct teacher conversations are not connected for your account '
                "yet. Once SaMaVeDa enables messaging, your child's teacher "
                'thread will appear here.',
          ),
          SvPill(
            label: 'Contact the Academy',
            onPressed: () => callAcademy(context),
          ),
          SvPill(
            label: 'Back to Hub',
            style: SvPillStyle.outlined,
            onPressed: () => ppGo(context, ParentShell.hub),
          ),
        ],
      );
    }
    final int child = (widget.child ?? scope.childIndex).clamp(
      0,
      _threads.length - 1,
    );
    final (String teacher, String role, List<(String, String, String)> msgs) =
        _threads[child];
    return BpPage(
      title: teacher,
      gap: 12,
      bottom: Padding(
        padding: const EdgeInsets.fromLTRB(
          SvSpace.s16,
          SvSpace.s8,
          SvSpace.s16,
          SvSpace.s16,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            Expanded(
              child: SvField(
                label: 'Local Preview Composer · Not sent to teacher',
                controller: _text,
                maxLines: 3,
              ),
            ),
            IconButton(
              tooltip: 'Send',
              onPressed: _send,
              icon: Icon(Icons.send_outlined, color: c.primary),
            ),
          ],
        ),
      ),
      children: <Widget>[
        Text(
          '$role · Conversation about ${_first(context, child)}',
          style: SvType.caption.copyWith(color: c.textSecondaryAa),
        ),
        Text(
          'ILLUSTRATIVE PREVIEW — Sample conversation for demonstration. '
          'Messages are not delivered to a real teacher.',
          style: SvType.caption.copyWith(color: c.gold700),
        ),
        for (final (String who, String time, String text) in msgs)
          SvMessageBubble(
            text: _fill(context, text, child),
            meta: time,
            fromMe: who == 'parent',
          ),
        for (final String t in _sent)
          SvMessageBubble(text: t, meta: 'Just now', fromMe: true),
        BpCard(
          sand: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _body(context, 'Practice Attachments (Preview Only)', bold: true),
              _body(
                context,
                'Attachment storage and downloads are not available in this '
                'prototype.',
              ),
              const SizedBox(height: SvSpace.s8),
              _body(context, 'Parent-Teacher Meeting', bold: true),
              _body(
                context,
                'Meeting booking is not operational yet and depends on academy '
                'setup.',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// -------------------------------------------------------- notifications

/// Stitch parent-notifications.
class ParentNotifications extends StatefulWidget {
  const ParentNotifications({super.key});

  @override
  State<ParentNotifications> createState() => _ParentNotificationsState();
}

class _ParentNotificationsState extends State<ParentNotifications> {
  int _chip = 0;
  bool _read = false;

  static const List<String> _chips = <String>[
    'All',
    'Alerts',
    'Messages',
    'Events',
    'Fees',
    'Practice',
  ];

  Future<void> _markAll() async {
    final void Function(String) toast = svToaster(context);
    final bool ok = await showSvDialog(
      context,
      title: 'Mark all as read?',
      message:
          'This updates sample preview items locally only and does not sync '
          'to a live server.',
      actionLabel: 'Mark Read',
    );
    if (!ok || !mounted) return;
    setState(() => _read = true);
    toast('Marked as read in preview only.');
  }

  @override
  Widget build(BuildContext context) {
    final bool sample = ParentScope.of(context).data.synthetic;
    final SvColors c = SvColors.of(context);
    final List<int> shown = <int>[
      if (sample)
        for (int i = 0; i < parentNotes.length; i++)
          if (_chip == 0 || parentNotes[i].category == _chips[_chip]) i,
    ];
    return BpPage(
      title: 'Notifications',
      gap: 16,
      children: <Widget>[
        ..._intro(
          context,
          'Parent Space',
          'Stay updated with important information from SaMaVeDa.',
          'Sample notifications for demonstration only, not live alerts.',
        ),
        if (sample) ...<Widget>[
          BpChips(
            labels: _chips,
            selected: _chip,
            onSelected: (int i) => setState(() => _chip = i),
          ),
          if (!_read && parentNotes.any((ParentNote n) => n.unread))
            Align(
              alignment: Alignment.centerRight,
              child: SvTextAction(label: 'Mark all read', onPressed: _markAll),
            ),
        ],
        if (shown.isEmpty)
          const ParentEmpty(
            Icons.notifications_none_outlined,
            "You're all caught up.",
            'New academy notifications will appear here when the service is '
                'available.',
          )
        else
          for (final int i in shown)
            BpCard(
              onTap: () => ppOpen(context, NotificationDetail(index: i)),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.only(top: 6, right: SvSpace.s8),
                    child: Icon(
                      Icons.circle,
                      size: 8,
                      color: parentNotes[i].unread && !_read
                          ? c.primary
                          : Colors.transparent,
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          '${parentNotes[i].category} · ${parentNotes[i].time}',
                          style: SvType.caption.copyWith(color: c.gold700),
                        ),
                        _body(context, parentNotes[i].title, bold: true),
                        _body(context, _fill(context, parentNotes[i].body, 0)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        if (!sample)
          BpCard(
            sand: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _body(context, 'Notification Service Pending', bold: true),
                _body(
                  context,
                  'Push and in-app notification preferences are waiting for '
                  'academy backend setup. Once connected, you will be able to '
                  'manage class alerts, messages, and fee reminders here.',
                ),
                SvTextAction(
                  label: 'Contact SaMaVeDa Academy',
                  onPressed: () => callAcademy(context),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Stitch parent-notification-detail.
class NotificationDetail extends StatelessWidget {
  const NotificationDetail({super.key, required this.index});
  final int index;

  @override
  Widget build(BuildContext context) {
    if (!ParentScope.of(context).data.synthetic ||
        index >= parentNotes.length) {
      return BpPage(
        title: 'Notification Details',
        gap: 16,
        children: <Widget>[
          const ParentEmpty(
            Icons.notifications_off_outlined,
            'This notification is unavailable',
            'This notification could not be loaded or is not available for '
                'your account right now.',
          ),
          SvPill(
            label: 'Back to Notifications',
            style: SvPillStyle.outlined,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ],
      );
    }
    final ParentNote n = parentNotes[index];
    final int? child = n.child;
    final (String label, VoidCallback open) = switch (n.category) {
      'Messages' => (
        'Open the conversation',
        () => ppOpen(context, MessageDetail(child: child)),
      ),
      'Fees' => (
        'Open Fees & Financials',
        () => ppOpen(context, const ParentFeesScreen()),
      ),
      'Practice' => (
        'Open Riyaz & Practice',
        () => ppOpen(context, const ParentRiyaz()),
      ),
      _ => ('Open Discover', () => ppGo(context, ParentShell.discover)),
    };
    return BpPage(
      title: 'Notification Details',
      gap: 16,
      children: <Widget>[
        Text(
          'ILLUSTRATIVE PREVIEW — Sample notification detail for '
          'demonstration only.',
          style: SvType.caption.copyWith(color: SvColors.of(context).gold700),
        ),
        BpCard(
          child: Column(
            children: <Widget>[
              SvInfoRow(label: 'Category', value: n.category),
              SvInfoRow(
                label: 'Child',
                value: child == null
                    ? 'Family-Wide'
                    : ParentScope.of(context).data.children[child].name,
              ),
              SvInfoRow(label: 'Time', value: n.time),
            ],
          ),
        ),
        _body(context, n.title, bold: true),
        _body(context, _fill(context, n.body, 0)),
        const SvSectionHeader(title: 'Related Context'),
        SvNavRow(iconData: Icons.arrow_forward, title: label, onTap: open),
        SvPill(
          label: 'Back to Notifications',
          style: SvPillStyle.outlined,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ],
    );
  }
}

// ----------------------------------------------------------------- help

/// Stitch parent-help-support. Contact actions open the phone or WhatsApp
/// with a prefilled message the parent reviews; nothing sends by itself.
class ParentSupport extends StatelessWidget {
  const ParentSupport({super.key});

  static const List<(IconData, String, String, String)> _topics =
      <(IconData, String, String, String)>[
        (
          Icons.family_restroom_outlined,
          'Child Profile & Account Linking',
          'How student profiles are linked to parents',
          "Your child's student profile is linked by the SaMaVeDa Academy "
              'team after verifying the parent or guardian relationship.',
        ),
        (
          Icons.calendar_month_outlined,
          'Classes & Schedules',
          'Confirmed sessions and schedule updates',
          'Confirmed class times appear in My Child\'s Schedule once the '
              'academy publishes them. Changes show under Schedule Updates.',
        ),
        (
          Icons.event_available_outlined,
          'Attendance',
          'Session attendance records',
          'Attendance appears after the teacher records each class. To report '
              'an absence, call or message the academy.',
        ),
        (
          Icons.auto_graph_outlined,
          'Learning Progress',
          'Teacher-shared milestones and updates',
          'Milestones and observations appear once the teacher shares them.',
        ),
        (
          Icons.account_balance_wallet_outlined,
          'Fees & Payment Verification',
          'Fee status, instructions, and manual verification',
          'All payments are verified manually by the academy before being '
              'marked confirmed.',
        ),
        (
          Icons.phone_iphone_outlined,
          'App Access & Sign-In',
          'OTP sign-in and account readiness guidance',
          'Parent accounts are activated after academy verification. Sign in '
              'with your registered mobile number, or contact +91 9866513521 '
              'if your account is not ready yet.',
        ),
        (
          Icons.school_outlined,
          'General Academy Enquiries',
          'Branches, courses, and direct academy contact',
          'Branches and courses are in Discover. For anything else, call or '
              'WhatsApp the academy.',
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return BpPage(
      title: 'Help & Support',
      gap: 16,
      children: <Widget>[
        ..._intro(
          context,
          'My Account',
          "We're here to help with your SaMaVeDa journey.",
        ),
        BpCard(
          sand: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _body(context, 'Contact SaMaVeDa Academy', bold: true),
              Text(
                AcademyChannels.phoneDisplay,
                style: SvType.h3.copyWith(color: c.primary),
              ),
              const SizedBox(height: SvSpace.s12),
              SvPill(
                label: 'Call Academy (${AcademyChannels.phoneDisplay})',
                icon: Icons.call_outlined,
                onPressed: () => callAcademy(context),
              ),
              const SizedBox(height: SvSpace.s8),
              SvPill(
                label: 'Message on WhatsApp',
                icon: Icons.chat_outlined,
                style: SvPillStyle.outlined,
                onPressed: () => ExternalLinks.open(
                  context,
                  AcademyChannels.whatsApp(
                    'Hello SaMaVeDa team, I am a parent and have a question.',
                  ),
                  failure:
                      'WhatsApp could not be opened on this device. Please '
                      'call ${AcademyChannels.phoneDisplay} instead.',
                ),
              ),
              const SizedBox(height: SvSpace.s8),
              Text(
                'WhatsApp opens a prefilled message for you to review before '
                'sending. Nothing is sent automatically.',
                style: SvType.caption.copyWith(color: c.textSecondaryAa),
              ),
            ],
          ),
        ),
        const SvSectionHeader(title: 'How Can We Help?'),
        for (final (IconData icon, String title, String sub, String answer)
            in _topics)
          SvNavRow(
            iconData: icon,
            title: title,
            subtitle: sub,
            onTap: () async {
              final bool call = await showSvDialog(
                context,
                title: title,
                message: answer,
                actionLabel: 'Contact Academy',
                cancelLabel: 'Close',
              );
              if (call && context.mounted) await callAcademy(context);
            },
          ),
        const SvSectionHeader(title: 'Frequently Asked Questions'),
        for (final (String q, String a) in const <(String, String)>[
          (
            'Why is my payment not marked confirmed immediately?',
            'All payments are verified manually by the academy before being '
                'marked confirmed.',
          ),
          (
            'What are the rules for leave, rescheduling, or refunds?',
            'Requires academy confirmation. Please contact your branch '
                'directly for current academy policy.',
          ),
        ])
          BpCard(
            padding: 0,
            child: ExpansionTile(
              shape: const Border(),
              title: _body(context, q, bold: true),
              childrenPadding: const EdgeInsets.fromLTRB(
                SvSpace.s16,
                0,
                SvSpace.s16,
                SvSpace.s16,
              ),
              expandedAlignment: Alignment.centerLeft,
              children: <Widget>[_body(context, a)],
            ),
          ),
      ],
    );
  }
}

// ------------------------------------------------------------- settings

/// Stitch parent-settings. Nothing here pretends to save: fixed items say
/// why they are fixed.
class ParentSettings extends StatelessWidget {
  const ParentSettings({super.key});

  @override
  Widget build(BuildContext context) {
    final bool larger = MediaQuery.textScalerOf(context).scale(10) > 10;
    return BpPage(
      title: 'Settings',
      gap: 16,
      children: <Widget>[
        ..._intro(
          context,
          'My Account',
          'Preferences, notification status, privacy, and app information.',
        ),
        const SvSectionHeader(title: 'Preferences'),
        SvNavRow(
          iconData: Icons.text_fields_outlined,
          title: 'Larger Reading Text',
          subtitle:
              '${larger ? 'Larger' : 'Standard'} size on this device · '
              "Change it in your phone's display settings",
          onTap: null,
        ),
        const SvNavRow(
          iconData: Icons.translate_outlined,
          title: 'Language',
          subtitle: 'English only in this build · Fixed',
          onTap: null,
        ),
        const SvSectionHeader(title: 'Notifications'),
        const SvNavRow(
          iconData: Icons.notifications_off_outlined,
          title: 'Push Notifications · Not Configured',
          subtitle:
              'Device push notifications are not configured yet. Academy '
              'announcements and updates appear inside Hub and Notifications.',
          onTap: null,
        ),
        SvNavRow(
          iconData: Icons.notifications_none_outlined,
          title: 'View Notifications',
          onTap: () => ppOpen(context, const ParentNotifications()),
        ),
        const SvSectionHeader(title: 'Privacy & Security'),
        SvNavRow(
          iconData: Icons.privacy_tip_outlined,
          title: 'Privacy & Terms',
          subtitle: 'Guardian data rules and policy status',
          onTap: () => parentPrivacy(context),
        ),
        const SvNavRow(
          iconData: Icons.lock_outline,
          title: 'Account Security & Session',
          subtitle:
              'Parent sign-in uses your registered mobile number with OTP '
              'verification. Family linking is controlled by SaMaVeDa Academy.',
          onTap: null,
        ),
        const SvSectionHeader(title: 'Application Information'),
        const SvInfoRow(label: 'Application', value: 'SaMaVeDa Parent Portal'),
        const SvInfoRow(label: 'Version', value: 'Test build'),
        SvNavRow(
          iconData: Icons.description_outlined,
          title: 'Open-Source Licenses',
          onTap: () => showLicensePage(context: context),
        ),
        SvPill(
          label: 'Sign Out',
          style: SvPillStyle.outlined,
          destructive: true,
          onPressed: () => ppSignOut(context),
        ),
      ],
    );
  }
}

/// Privacy & Terms waits for the academy's policy text (GU01).
Future<void> parentPrivacy(BuildContext context) => showSvDialog(
  context,
  title: 'Privacy & Terms',
  message:
      "The academy's privacy policy and terms are being finalised and will "
      'appear here once approved. Guardian details are visible only to you '
      'and the academy.',
  actionLabel: 'Close',
  cancelLabel: '',
);
