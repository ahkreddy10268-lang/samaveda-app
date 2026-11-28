import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'bp_kit.dart';
import 'bp_modules.dart';
import 'bp_shell.dart';
import 'student_data.dart';

/// Figma `Notifications / Center` (`12558:76202`), `Empty State`
/// (`12558:76326`) and `Dialog — Mark All Read` (`12558:77006`).
class NotificationsCenter extends StatefulWidget {
  const NotificationsCenter({super.key, this.tabRoot = false});

  final bool tabRoot;

  @override
  State<NotificationsCenter> createState() => _NotificationsCenterState();
}

class _NotificationsCenterState extends State<NotificationsCenter> {
  static const List<String> _filters = <String>[
    'All',
    'Unread',
    'Read',
    'Archived',
  ];
  int _filter = 0;
  String _query = '';
  final Set<int> _readNow = <int>{};

  String _state(List<StudentNotification> all, int i) =>
      _readNow.contains(i) && all[i].state == 'Unread' ? 'Read' : all[i].state;

  Future<void> _markAll(List<StudentNotification> all) async {
    final int unread = <int>[
      for (int i = 0; i < all.length; i++)
        if (_state(all, i) == 'Unread') i,
    ].length;
    final bool ok = await showBpDialog(
      context,
      icon: LucideIcons.checkCheck,
      title: 'Mark All as Read?',
      message:
          'This will mark all $unread unread notifications as read. This '
          'action cannot be undone.',
      confirm: 'Mark All as Read',
    );
    if (ok) {
      setState(
        () => _readNow.addAll(<int>[for (int i = 0; i < all.length; i++) i]),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<StudentNotification> all = StudentScope.of(context)
        .data
        .notifications;
    if (all.isEmpty) {
      return BpPage(
        title: 'Notifications',
        back: !widget.tabRoot,
        children: <Widget>[
          BpEmpty(
            icon: LucideIcons.bellOff,
            title: 'No Notifications Yet',
            message:
                "You're all caught up! When you receive new notifications "
                "about classes, payments, or updates, they'll appear here.",
            primary: 'Go to Dashboard',
            onPrimary: () => _toTab(context, StudentShell.home),
            link: 'View Schedule',
            onLink: () => _toTab(context, StudentShell.schedule),
          ),
        ],
      );
    }
    final List<int> shown = <int>[
      for (int i = 0; i < all.length; i++)
        if ((_filter == 0 || _state(all, i) == _filters[_filter]) &&
            (_query.isEmpty ||
                '${all[i].title} ${all[i].body}'.toLowerCase().contains(
                  _query.toLowerCase(),
                )))
          i,
    ];
    return BpPage(
      title: 'Notifications',
      back: !widget.tabRoot,
      gap: 16,
      trailing: IconButton(
        tooltip: 'Mark all as read',
        onPressed: () => _markAll(all),
        icon: const Icon(LucideIcons.checkCheck, color: Bp.maroon),
      ),
      children: <Widget>[
        BpSearchField(
          hint: 'Search notifications...',
          onChanged: (String v) => setState(() => _query = v),
        ),
        BpChips(
          labels: _filters,
          selected: _filter,
          onSelected: (int i) => setState(() => _filter = i),
        ),
        if (shown.isEmpty)
          Text('No notifications match.', style: Bp.sans(14, color: Bp.muted)),
        for (final int i in shown)
          _NotificationCard(
            n: all[i],
            state: _state(all, i),
            onTap: () {
              setState(() => _readNow.add(i));
              bpOpen(context, NotificationDetail(n: all[i]));
            },
          ),
      ],
    );
  }

  void _toTab(BuildContext context, int tab) {
    Navigator.of(context).popUntil((Route<dynamic> r) => r.isFirst);
    StudentScope.of(context).selectTab(tab);
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.n,
    required this.state,
    required this.onTap,
  });

  final StudentNotification n;
  final String state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => BpCard(
    onTap: onTap,
    borderColor: state == 'Unread' ? Bp.maroon : null,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(n.title, style: Bp.sans(14, weight: Bp.bold)),
            ),
            BpBadge.status(n.priority),
          ],
        ),
        const SizedBox(height: 6),
        Text(n.body, style: Bp.sans(12, color: Bp.muted)),
        const SizedBox(height: 8),
        Row(
          children: <Widget>[
            Expanded(
              child: Text(n.time, style: Bp.sans(10, color: Bp.muted)),
            ),
            Text(
              state,
              style: Bp.sans(
                10,
                weight: Bp.semi,
                color: state == 'Unread' ? Bp.maroon : Bp.muted,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

/// Figma `Notifications / Detail` (`12558:76396`).
class NotificationDetail extends StatelessWidget {
  const NotificationDetail({super.key, required this.n});

  final StudentNotification n;

  @override
  Widget build(BuildContext context) {
    final String? note = n.note;
    final bool fee = n.category == 'Fee Status';
    return BpPage(
      title: 'Notification',
      children: <Widget>[
        BpCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                '${n.category} · ${n.time}',
                style: Bp.sans(12, color: Bp.muted),
              ),
              const SizedBox(height: 8),
              Text(n.title, style: Bp.serif(22)),
              const SizedBox(height: 12),
              Text(n.detail ?? n.body, style: Bp.sans(14)),
              if (note != null) ...<Widget>[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Bp.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Bp.gold),
                  ),
                  child: Row(
                    children: <Widget>[
                      const Icon(LucideIcons.info, size: 16, color: Bp.goldInk),
                      const SizedBox(width: 12),
                      Expanded(child: Text(note, style: Bp.sans(12))),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        if (fee) ...<Widget>[
          const BpSectionTitle('Quick Actions'),
          BpButton(
            'Pay Now',
            onPressed: () => openModule(context, BpModule.feePayment),
          ),
          BpButton(
            'View Fee Details',
            outlined: true,
            onPressed: () => openModule(context, BpModule.fees),
          ),
        ],
      ],
    );
  }
}
