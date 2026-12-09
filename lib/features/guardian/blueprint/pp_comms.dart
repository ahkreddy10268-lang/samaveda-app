import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';

import '../../discover/discover_routes.dart';
import '../../student/blueprint/bp_kit.dart';
import '../../teacher/blueprint/tp_kit.dart';
import 'parent_data.dart';
import 'pp_child.dart';
import 'pp_home.dart';
import 'pp_shell.dart';
import '../../messages/messages.dart';
import '../../messages/role_messages.dart';

const String _messagingReason =
    'Messaging opens once the academy assigns teachers to classes.';

Future<void> _markAllRead(BuildContext context, VoidCallback done) async {
  final bool ok = await showBpDialog(
    context,
    icon: LucideIcons.checkCheck,
    title: 'Mark All as Read?',
    message:
        'All unread messages and notifications will be marked as read. This '
        'action affects all conversations and announcements.',
    confirm: 'Mark All as Read',
  );
  if (ok) done();
}

/// Figma `Communication / Communication` (`12578:20306`), the
/// Communication tab.
class AcademyMessages extends StatefulWidget {
  const AcademyMessages({super.key});

  @override
  State<AcademyMessages> createState() => _AcademyMessagesState();
}

class _AcademyMessagesState extends State<AcademyMessages> {
  int _chip = 0;
  String _q = '';
  bool _read = false;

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
    final ParentSample? s = scope.sample;
    return TpPage(
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(
            s == null ? 'Family Engagement Hub' : 'Academy Messages',
            style: Bp.serif(32),
          ),
        ),
        if (s == null)
          Text(
            'Messages and updates between your family and the academy',
            style: Bp.sans(14, color: Bp.muted),
          ),
        const SizedBox(height: SvSpace.s16),
        // Figma P05 (12704:2050): until messaging opens, one empty card that
        // points to Discover. Notifications stay reachable from Account.
        if (s == null) ...<Widget>[
          TpEmpty(
            icon: LucideIcons.messageSquare,
            title: 'The Hub opens soon',
            message:
                'Messages from your child’s teacher and class updates will '
                'appear here. Until then, academy news is in Discover.',
            primary: 'Open Discover',
            onPrimary: () => scope.selectTab(ParentShell.discover),
          ),
        ] else
          ..._sample(context, s),
      ],
    );
  }

  List<Widget> _sample(BuildContext context, ParentSample s) {
    bool teacher(PpItem c) => c.title.startsWith('Your Vocal teacher');
    final List<PpItem> convs = <PpItem>[
      for (final PpItem c in s.conversations)
        if ((_chip == 0 ||
                (_chip == 1 && teacher(c)) ||
                (_chip == 2 && !teacher(c))) &&
            (_q.isEmpty || '${c.title} ${c.body}'.toLowerCase().contains(_q)))
          c,
    ];
    return <Widget>[
      BpSearchField(
        hint: 'Search messages, announcements...',
        onChanged: (String v) => setState(() => _q = v.trim().toLowerCase()),
      ),
      const SizedBox(height: 14),
      BpChips(
        labels: const <String>['All 5', 'Teacher 2', 'Academy 3', 'Alerts 1'],
        selected: _chip,
        onSelected: (int i) => setState(() => _chip = i),
      ),
      if (_chip != 3) ...<Widget>[
        PpCard(
          children: <Widget>[
            Row(
              children: <Widget>[
                BpAvatar(size: 56, asset: s.teacherAvatar),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(s.teacherName, style: Bp.serif(20)),
                      Text(
                        s.teacherRole.replaceAll('·', '•'),
                        style: Bp.sans(11, color: Bp.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: <Widget>[
            Expanded(
              child: BpButton(
                'Message',
                onPressed: () => ppOpen(context, const MessageDetail()),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: BpButton(
                'Book PTM',
                outlined: true,
                onPressed: () => ppUnavailable(
                  context,
                  'Booking a parent-teacher meeting',
                  'Meeting slots open once the academy sets them up.',
                ),
              ),
            ),
          ],
        ),
        TpSection(
          'Conversations',
          action: 'Mark All Read',
          onAction: () =>
              _markAllRead(context, () => setState(() => _read = true)),
        ),
        for (int i = 0; i < convs.length; i++)
          PpTile(
            title: convs[i].title,
            body: convs[i].body,
            bold: !_read && i < 2,
            fill: !_read && i == 1 ? const Color(0xFFFFF9E8) : Bp.white,
            leading: BpAvatar(
              size: 40,
              asset: teacher(convs[i]) ? s.teacherAvatar : null,
              name: convs[i].title,
            ),
            meta: Text(convs[i].meta, style: Bp.sans(10, color: Bp.muted)),
            onTap: () => teacher(convs[i])
                ? ppOpen(context, const MessageDetail())
                : ppUnavailable(
                    context,
                    'Academy office messages',
                    'Messages from the academy office are not connected yet.',
                  ),
          ),
        const TpSection('Recent Announcements'),
        for (final (String t, String b, bool pinned) in s.announcements)
          PpCard(
            fill: pinned ? const Color(0xFFFFF9E8) : Bp.sand,
            children: <Widget>[
              if (pinned) const TpEyebrow('• Pinned'),
              Text(
                t,
                style: Bp.sans(14, weight: Bp.bold, color: Bp.maroon),
              ),
              const SizedBox(height: SvSpace.s4),
              Text(b, style: Bp.sans(12, color: Bp.muted)),
            ],
          ),
      ],
      TpSection(
        'Notifications',
        action: 'VIEW ALL',
        onAction: () => ppOpen(context, const ParentNotifications()),
      ),
      for (final (_, String t, String b, String time, _)
          in s.notifications.take(_chip == 3 ? 1 : 6))
        PpTile(
          title: t,
          body: '$b\n$time',
          fill: Bp.sand,
          leading: const Icon(Icons.circle, size: 8, color: Bp.maroon),
          onTap: () => ppOpen(context, const ParentNotifications()),
        ),
      const TpSection('Quick Actions'),
      PpGrid(<Widget>[
        for (final (String t, String b, VoidCallback go)
            in <(String, String, VoidCallback)>[
              (
                'Message Teacher',
                'Send a message to ${s.teacherShort}',
                () => ppOpen(context, const MessageDetail()),
              ),
              (
                'Book PTM',
                'Schedule parent-teacher meeting',
                () => ppUnavailable(
                  context,
                  'Booking a parent-teacher meeting',
                  'Meeting slots open once the academy sets them up.',
                ),
              ),
              (
                'View Announcements',
                'All academy circulars',
                () => DiscoverRoutes.community(context),
              ),
              (
                'Download Materials',
                'Practice sheets and recordings',
                () => ppUnavailable(context, 'Downloading materials'),
              ),
              (
                'Report an Issue',
                'Contact academy support',
                () => ppOpen(context, const ParentSupport()),
              ),
              (
                'View Schedule',
                'Upcoming classes and events',
                () => ppGo(context, ParentShell.schedule),
              ),
            ])
          PpTile(title: t, body: b, onTap: go),
      ]),
    ];
  }
}

/// Figma `Communication / Message Detail` (`12598:78340`). Sending adds the
/// message to this preview thread only; nothing is delivered.
class MessageDetail extends StatefulWidget {
  const MessageDetail({super.key});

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
    ppAct(
      context,
      action: 'Sending messages',
      reason: _messagingReason,
      simulate: () => setState(() {
        _sent.add(t);
        _text.clear();
      }),
    );
  }

  Widget _bubble(String text, bool mine, String time) => Align(
    alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
    child: Container(
      margin: const EdgeInsets.only(bottom: SvSpace.s12),
      constraints: const BoxConstraints(maxWidth: 300),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: mine ? Bp.maroon : Bp.sand,
        borderRadius: BorderRadius.circular(SvRadius.xl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(text, style: Bp.sans(13, color: mine ? Bp.white : Bp.ink)),
          const SizedBox(height: 6),
          Text(time, style: Bp.sans(10, color: mine ? Bp.sand : Bp.muted)),
        ],
      ),
    ),
  );

  Widget _file(String name, String meta, IconData icon) => PpTile(
    title: name,
    body: meta,
    fill: Bp.white,
    leading: Icon(icon, size: 20, color: Bp.maroon),
    meta: TextButton(
      onPressed: () => ppUnavailable(
        context,
        'Opening attachments',
        'Shared files are not stored in the app yet.',
      ),
      child: Text(
        'Download',
        style: Bp.sans(12, weight: Bp.bold, color: Bp.maroon),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final ParentSample? s = ParentScope.of(context).sample;
    return TpPage(
      back: true,
      bottom: Row(
        children: <Widget>[
          Expanded(
            child: TextField(
              controller: _text,
              minLines: 1,
              maxLines: 4,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _send(),
              decoration: InputDecoration(
                hintText: 'Type a message...',
                hintStyle: Bp.sans(14, color: Bp.muted),
                filled: true,
                fillColor: Bp.sand,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(SvRadius.x2l),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: SvSpace.s8),
          IconButton.filled(
            tooltip: 'Send',
            onPressed: _send,
            style: IconButton.styleFrom(backgroundColor: Bp.maroon),
            icon: const Icon(LucideIcons.send, size: 18, color: Bp.white),
          ),
        ],
      ),
      children: <Widget>[
        Row(
          children: <Widget>[
            BpAvatar(size: 44, asset: s?.teacherAvatar, name: 'Teacher'),
            const SizedBox(width: SvSpace.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(s?.teacherShort ?? 'Teacher', style: Bp.serif(20)),
                  Text(
                    'Carnatic Vocal Teacher',
                    style: Bp.sans(12, color: Bp.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: SvSpace.s20),
        if (s != null)
          for (int i = 0; i < s.thread.length; i++) ...<Widget>[
            _bubble(s.thread[i].$1, s.thread[i].$2, s.thread[i].$3),
            if (i == 0)
              _file(
                'Raga_Yaman_Practice.pdf',
                '245 KB - PDF Document',
                LucideIcons.fileText,
              ),
            if (i == 2)
              _file(
                'Raga Yaman - Reference Recording',
                '4:32 - MP3 Audio',
                LucideIcons.music,
              ),
          ],
        for (final String m in _sent) _bubble(m, true, 'Just now'),
      ],
    );
  }
}

/// Figma `Notifications / Notifications` (`12578:20606`).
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

  @override
  Widget build(BuildContext context) {
    final ParentSample? s = ParentScope.of(context).sample;
    if (s == null) {
      return TpPage(
        back: true,
        children: <Widget>[
          const TpHeader(
            title: 'Notifications',
            subtitle: 'Stay updated with Academy activities',
          ),
          TpEmpty(
            icon: LucideIcons.bellOff,
            title: 'No Notifications',
            message: "You're all caught up! No new notifications at this time.",
            primary: 'Notification Settings',
            onPrimary: () => ppOpen(context, const ParentSettings()),
          ),
        ],
      );
    }
    final List<int> shown = <int>[
      for (int i = 0; i < s.notifications.length; i++)
        if (_chip == 0 || s.notifications[i].$1 == _chips[_chip]) i,
    ];
    String? section;
    return TpPage(
      back: true,
      children: <Widget>[
        TpHeader(
          title: 'Notifications',
          subtitle: 'Stay updated with Academy activities',
          trailing: TextButton(
            onPressed: () =>
                _markAllRead(context, () => setState(() => _read = true)),
            child: Text(
              'Mark All as Read',
              style: Bp.sans(12, weight: Bp.bold, color: Bp.goldInk),
            ),
          ),
        ),
        const SizedBox(height: 14),
        BpChips(
          labels: _chips,
          selected: _chip,
          onSelected: (int i) => setState(() => _chip = i),
        ),
        if (shown.isEmpty)
          const TpEmpty(
            icon: LucideIcons.bellOff,
            title: 'No Notifications',
            message: 'Nothing in this category.',
          ),
        for (final int i in shown) ...<Widget>[
          if (s.notifications[i].$5 != section)
            PpCaps(section = s.notifications[i].$5),
          PpTile(
            title: s.notifications[i].$2,
            body: '${s.notifications[i].$3}\n${s.notifications[i].$4}',
            bold: !_read && s.notifications[i].$5 == 'TODAY',
            fill: Bp.sand,
            onTap: () => ppOpen(context, NotificationDetail(index: i)),
          ),
        ],
      ],
    );
  }
}

/// Figma `Notifications / Notification Detail` (`12612:80246`).
class NotificationDetail extends StatelessWidget {
  const NotificationDetail({super.key, required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    final ParentSample s = ParentScope.of(context).sample!;
    final (String cat, String title, String body, String time, _) =
        s.notifications[index];
    final bool attendance = index == 0;
    return TpPage(
      back: true,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          BpButton(
            'Message Teacher',
            onPressed: () => ppOpen(context, const MessageDetail()),
          ),
          if (attendance) ...<Widget>[
            const SizedBox(height: 10),
            BpButton(
              'View Attendance Record',
              outlined: true,
              onPressed: () => ppGo(context, ParentShell.schedule),
            ),
          ],
        ],
      ),
      children: <Widget>[
        TpHeader(
          eyebrow: attendance ? 'Attendance alert' : cat,
          title: title,
          subtitle: time,
          size: 28,
        ),
        const SizedBox(height: SvSpace.s16),
        Text(
          attendance
              ? '$body\n\nIf this is incorrect, please contact the teacher '
                    'directly.'
              : body,
          style: Bp.sans(14),
        ),
        if (attendance)
          PpCard(
            children: <Widget>[
              const TpEyebrow('RELATED DETAILS'),
              const SizedBox(height: SvSpace.s8),
              for (final (String k, String v) in s.alertDetail) PpRow(k, v),
            ],
          ),
      ],
    );
  }
}
