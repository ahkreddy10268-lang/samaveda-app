import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';

import '../../student/blueprint/bp_kit.dart';
import '../../teacher/blueprint/tp_kit.dart';
import 'parent_data.dart';
import 'pp_child.dart';
import 'pp_comms.dart';
import 'pp_learning.dart';
import 'pp_schedule.dart';
import 'parent_stitch_fees.dart';
import 'pp_shell.dart';

/// Sample for the child being viewed: the frames describe the first child
/// only, so another child shows the modules' empty states.
extension ParentScopeSample on ParentScope {
  ParentSample? get sample => childIndex == 0 ? data.sample : null;
}

String _greeting() {
  final int h = DateTime.now().hour;
  return h < 12
      ? 'Good Morning'
      : h < 17
      ? 'Good Afternoon'
      : 'Good Evening';
}

/// Every Parent destination, for the Quick Actions sheet and search.
List<(IconData, String, void Function(BuildContext))>
ppDestinations() => <(IconData, String, void Function(BuildContext))>[
  (LucideIcons.user, 'Child Profile', (c) => ppGo(c, ParentShell.profile)),
  (
    LucideIcons.calendarCheck,
    'Attendance',
    (c) => ppGo(c, ParentShell.schedule),
  ),
  (LucideIcons.music, 'Practice', (c) => ppOpen(c, const PracticeOverview())),
  (
    LucideIcons.messageCircle,
    'Messages',
    (c) => ppGo(c, ParentShell.communication),
  ),
  (LucideIcons.indianRupee, 'Fees', (c) => ppOpen(c, const ParentFeesScreen())),
  (
    LucideIcons.award,
    'Certificates',
    (c) => ppOpen(c, const ParentCertificates()),
  ),
  (LucideIcons.calendar, 'Events', (c) => ppOpen(c, const ParentEvents())),
  (
    LucideIcons.bell,
    'Notifications',
    (c) => ppOpen(c, const ParentNotifications()),
  ),
  (LucideIcons.lifeBuoy, 'Support', (c) => ppOpen(c, const ParentSupport())),
  (LucideIcons.settings, 'Settings', (c) => ppOpen(c, const ParentSettings())),
  (LucideIcons.search, 'Search', (c) => ppOpen(c, const ParentSearch())),
];

/// The eight quick-action tiles the Dashboard and Child Profile share.
List<(IconData, String, VoidCallback)> ppQuickActions(
  BuildContext context,
) => <(IconData, String, VoidCallback)>[
  (LucideIcons.user, 'Profile', () => ppGo(context, ParentShell.profile)),
  (
    LucideIcons.chartColumn,
    'Attendance',
    () => ppGo(context, ParentShell.schedule),
  ),
  (
    LucideIcons.trendingUp,
    'Progress',
    () => ppGo(context, ParentShell.progress),
  ),
  (
    LucideIcons.music,
    'Practice',
    () => ppOpen(context, const PracticeOverview()),
  ),
  (
    LucideIcons.messageCircle,
    'Messages',
    () => ppGo(context, ParentShell.communication),
  ),
  (LucideIcons.indianRupee, 'Fees', () => ppOpen(context, const ParentFeesScreen())),
  (
    LucideIcons.award,
    'Certificates',
    () => ppOpen(context, const ParentCertificates()),
  ),
  (LucideIcons.calendar, 'Events', () => ppOpen(context, const ParentEvents())),
];

/// Figma `Dashboard / Sheet — Quick Actions` (`12583:77745`).
Future<void> showQuickActions(BuildContext context) => showBpSheet<void>(
  context,
  title: 'Quick Actions',
  children: (BuildContext sheet) => <Widget>[
    for (final (IconData icon, String label, void Function(BuildContext) go)
        in ppDestinations())
      BpSheetAction(
        icon: icon,
        label: label,
        onTap: () {
          Navigator.pop(sheet);
          go(context);
        },
      ),
  ],
);

/// Explains how children are linked; no self-linking (identity rules).
Future<void> ppLinkChild(BuildContext context) => showBpDialog(
  context,
  icon: LucideIcons.link,
  title: 'Linked by the academy',
  message:
      'The academy links your children to your account at admission. Ask your '
      "branch to link a child, and they'll appear here.",
  confirm: 'OK',
  cancel: '',
);

/// Figma `Dashboard / Dashboard` (`12578:20015`); with no linked child,
/// `States / Dashboard Empty` (`12583:77398`).
class ParentDashboard extends StatelessWidget {
  const ParentDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final ParentScope scope = ParentScope.of(context);
    final ParentChild? child = scope.current;
    final ParentSample? s = scope.sample;
    final String? name = scope.data.parentName;
    return TpPage(
      children: <Widget>[
        _Header(
          title: name == null ? _greeting() : '${_greeting()}, $name',
          subtitle: child == null
              ? 'SaMaVeDa Parent Companion'
              : "SaMaVeDa Parent Companion • Keep track of ${child.firstName}'s "
                    'Riyaz',
          unread: s != null,
        ),
        if (child == null)
          const _NoChildLinked()
        else ...<Widget>[
          const SizedBox(height: SvSpace.s20),
          _ChildCard(child: child, onTap: () => showFamily(context)),
          if (s == null)
            PpCard(
              children: <Widget>[
                const TpEyebrow("TODAY'S CLASS"),
                const SizedBox(height: 10),
                Text('No class scheduled yet', style: Bp.serif(22)),
                const SizedBox(height: 6),
                Text(
                  "Class times appear here once the academy sets "
                  "${child.firstName}'s schedule.",
                  style: Bp.sans(12, color: Bp.muted),
                ),
              ],
            )
          else ...<Widget>[
            _TodayClass(s),
            const SizedBox(height: SvSpace.s16),
            PpGrid(<Widget>[
              _Tap(
                onTap: () => ppGo(context, ParentShell.schedule),
                child: PpStat(s.attendance, 'Attendance'),
              ),
              _Tap(
                onTap: () => ppOpen(context, const PracticeOverview()),
                child: PpStat('${s.streak} 🔥', 'Riyaz Streak'),
              ),
            ]),
          ],
          Row(
            children: <Widget>[
              const Expanded(child: PpCaps('QUICK ACTIONS')),
              Padding(
                padding: const EdgeInsets.only(top: SvSpace.s12),
                child: PpLink('MORE', onTap: () => showQuickActions(context)),
              ),
            ],
          ),
          PpQuickGrid(ppQuickActions(context)),
          if (s != null) ..._sample(context, s),
        ],
      ],
    );
  }

  List<Widget> _sample(BuildContext context, ParentSample s) => <Widget>[
    const SizedBox(height: SvSpace.s12),
    Row(
      children: <Widget>[
        const Padding(
          padding: EdgeInsets.only(top: 12, right: 6),
          child: Icon(LucideIcons.triangleAlert, size: 14, color: Bp.maroon),
        ),
        const PpCaps('ACTION REQUIRED'),
      ],
    ),
    for (int i = 0; i < s.actions.length; i++)
      _ActionCard(
        item: s.actions[i],
        icon: <IconData>[
          LucideIcons.indianRupee,
          LucideIcons.bookOpen,
          LucideIcons.calendar,
        ][i],
        onTap: () => ppOpen(context, const ActionRequiredDetail()),
      ),
    const PpCaps('RECENT ACTIVITY'),
    Text('Recent Activity', style: Bp.serif(22, color: Bp.ink)),
    const SizedBox(height: SvSpace.s12),
    Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 4),
      decoration: Bp.sandCard(),
      child: Column(
        children: <Widget>[
          for (final PpItem a in s.activity)
            PpTile(
              title: a.title,
              leading: _ActivityIcon(a.body),
              meta: Text(a.meta, style: Bp.sans(11, color: Bp.muted)),
            ),
        ],
      ),
    ),
    const PpCaps('UPCOMING EVENTS'),
    for (final (String d, String m, String t, String sub) in s.upcoming)
      PpTile(
        title: t,
        body: sub,
        fill: Bp.sand,
        leading: PpDate(d, m),
        onTap: () => ppOpen(context, const ParentEvents()),
      ),
    PpCard(
      onTap: () => ppOpen(context, const GuidanceOverview()),
      children: <Widget>[
        Text(
          s.insight,
          style: Bp.serif(
            15,
            color: Bp.maroon,
          ).copyWith(fontStyle: FontStyle.italic, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: SvSpace.s8),
        const TpEyebrow('— Weekly insight'),
      ],
    ),
  ];
}

class _Tap extends StatelessWidget {
  const _Tap({required this.child, required this.onTap});

  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: child,
    ),
  );
}

class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.subtitle,
    required this.unread,
  });

  final String title;
  final String subtitle;
  final bool unread;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Semantics(header: true, child: Text(title, style: Bp.serif(32))),
            const SizedBox(height: SvSpace.s4),
            Text(
              subtitle,
              style: Bp.sans(12, weight: Bp.medium, color: Bp.muted),
            ),
          ],
        ),
      ),
      IconButton(
        tooltip: 'Search',
        constraints: const BoxConstraints(minWidth: 40, minHeight: 48),
        padding: EdgeInsets.zero,
        onPressed: () => ppOpen(context, const ParentSearch()),
        icon: const Icon(LucideIcons.search, size: 22, color: Bp.maroon),
      ),
      IconButton(
        tooltip: 'Notifications',
        constraints: const BoxConstraints(minWidth: 40, minHeight: 48),
        padding: EdgeInsets.zero,
        onPressed: () => ppOpen(context, const ParentNotifications()),
        icon: Badge(
          isLabelVisible: unread,
          smallSize: 8,
          backgroundColor: const Color(0xFFB42828),
          child: const Icon(LucideIcons.bell, size: 22, color: Bp.maroon),
        ),
      ),
    ],
  );
}

class _ChildCard extends StatelessWidget {
  const _ChildCard({required this.child, required this.onTap});

  final ParentChild child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final double? p = child.progress;
    final String line = <String>[
      '${child.branch} Branch',
      ?child.batch,
      if (p != null) 'Active',
    ].join(' • ');
    return Semantics(
      button: true,
      label: '${child.name}, ${child.course}. Switch child',
      excludeSemantics: true,
      child: Material(
        color: Bp.sand,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(SvSpace.s16),
            child: Row(
              children: <Widget>[
                BpAvatar(size: 56, asset: child.avatar, name: child.name),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(child.name, style: Bp.serif(20)),
                      const SizedBox(height: 2),
                      Text(
                        <String>[
                          child.course,
                          if (child.teacher case final String t) t,
                        ].join(' • '),
                        style: Bp.sans(12, weight: Bp.medium, color: Bp.muted),
                      ),
                      const SizedBox(height: SvSpace.s4),
                      Text(
                        line,
                        style: Bp.sans(10, weight: Bp.medium, color: Bp.muted),
                      ),
                      if (p != null) ...<Widget>[
                        const SizedBox(height: 6),
                        Row(
                          children: <Widget>[
                            Text(
                              '${(p * 100).round()}%',
                              style: Bp.sans(
                                10,
                                weight: Bp.semi,
                                color: Bp.maroon,
                              ),
                            ),
                            const SizedBox(width: SvSpace.s8),
                            SizedBox(width: 100, child: TpBar(p)),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const Icon(
                  LucideIcons.chevronsUpDown,
                  size: 18,
                  color: Bp.chevron,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TodayClass extends StatelessWidget {
  const _TodayClass(this.s);

  final ParentSample s;

  @override
  Widget build(BuildContext context) => PpCard(
    onTap: () => ppOpen(context, const TodayClassDetail()),
    children: <Widget>[
      Row(
        children: <Widget>[
          const Expanded(child: TpEyebrow("TODAY'S CLASS")),
          Text(
            s.todayTime,
            style: Bp.sans(12, weight: Bp.bold, color: Bp.maroon),
          ),
        ],
      ),
      const SizedBox(height: 14),
      Text(s.todayClass, style: Bp.serif(22)),
      const Padding(
        padding: EdgeInsets.symmetric(vertical: 14),
        child: Divider(height: 1, color: Color(0xFFE5D9CC)),
      ),
      Text(s.todayMeta, style: Bp.sans(12, color: Bp.muted)),
      const SizedBox(height: SvSpace.s16),
      BpButton('Enter Live Classroom', onPressed: () => joinClass(context)),
    ],
  );
}

/// Figma `Dashboard / Dialog — Join Class` (`12583:77535`). Online classes
/// are not connected to the app, so joining never pretends to work.
Future<void> joinClass(BuildContext context) async {
  final ParentSample? s = ParentScope.of(context).sample;
  if (s == null) return;
  final bool ok = await showBpDialog(
    context,
    icon: LucideIcons.video,
    title: 'Join Live Classroom?',
    message:
        'You are about to enter the live session for ${s.todayClass} with '
        '${s.teacherShort}.\n\nToday, ${s.classDetail.first.$2}\n'
        '${s.teacherName}\n${s.classDetail.last.$2}',
    confirm: 'Join Now',
  );
  if (ok && context.mounted) {
    await ppUnavailable(
      context,
      'Joining an online class',
      'Online classes are not connected to the app yet.',
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.item,
    required this.icon,
    required this.onTap,
  });

  final PpItem item;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: SvSpace.s12),
    child: Material(
      color: const Color(0xFFFFF9E8),
      borderRadius: BorderRadius.circular(SvRadius.lg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: const BoxDecoration(
            border: Border(left: BorderSide(color: Bp.maroon, width: 3)),
          ),
          padding: const EdgeInsets.all(SvSpace.s16),
          child: Row(
            children: <Widget>[
              Icon(icon, size: 20, color: Bp.maroon),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      item.title,
                      style: Bp.sans(14, weight: Bp.bold, color: Bp.maroon),
                    ),
                    const SizedBox(height: 2),
                    Text(item.body, style: Bp.sans(12)),
                  ],
                ),
              ),
              const Icon(LucideIcons.chevronRight, size: 18, color: Bp.maroon),
            ],
          ),
        ),
      ),
    ),
  );
}

class _ActivityIcon extends StatelessWidget {
  const _ActivityIcon(this.kind);

  final String kind;

  @override
  Widget build(BuildContext context) {
    final (IconData icon, Color color) = switch (kind) {
      'done' => (LucideIcons.circleCheck, Bp.success),
      'riyaz' => (LucideIcons.music, Bp.late),
      'star' => (LucideIcons.star, Bp.gold),
      _ => (LucideIcons.scrollText, const Color(0xFF2F6FB0)),
    };
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 16, color: color),
    );
  }
}

/// `States / Dashboard Empty` (`12583:77398`).
class _NoChildLinked extends StatelessWidget {
  const _NoChildLinked();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      TpEmpty(
        icon: LucideIcons.music,
        title: 'No Child Profile Linked',
        message:
            "Link your child's student profile to start tracking their "
            'learning journey, attendance, and practice progress.',
        primary: 'Link Child Profile',
        onPrimary: () => ppLinkChild(context),
      ),
      const SizedBox(height: SvSpace.s8),
      Center(
        child: PpLink(
          'Need help? Contact Academy',
          onTap: () => ppOpen(context, const ParentSupport()),
        ),
      ),
    ],
  );
}

/// Figma `Dashboard / Family Switcher` (`12578:20972`) as a sheet, then
/// `Dashboard / Dialog — Switch Child` (`12612:80434`).
Future<void> showFamily(BuildContext context) {
  final ParentScope scope = ParentScope.of(context);
  return showBpSheet<void>(
    context,
    title: 'Your Family',
    children: (BuildContext sheet) => <Widget>[
      for (int i = 0; i < scope.data.children.length; i++)
        _FamilyRow(
          child: scope.data.children[i],
          current: i == scope.childIndex,
          onTap: () async {
            if (i == scope.childIndex) return Navigator.pop(sheet);
            final ParentChild from = scope.data.children[scope.childIndex];
            final ParentChild to = scope.data.children[i];
            final bool ok = await showBpDialog(
              sheet,
              icon: LucideIcons.users,
              title: 'Switch to ${to.firstName}?',
              message:
                  "You are currently viewing ${from.firstName}'s profile. "
                  'Switch to ${to.name} to see their progress, attendance, '
                  'and schedule.',
              confirm: 'Switch to ${to.firstName}',
              cancel: 'Stay on ${from.firstName}',
            );
            if (!ok || !sheet.mounted) return;
            Navigator.pop(sheet);
            scope.selectChild(i);
          },
        ),
      const SizedBox(height: SvSpace.s8),
      BpButton(
        'Add Another Child',
        outlined: true,
        icon: LucideIcons.plus,
        onPressed: () => ppLinkChild(sheet),
      ),
      const SizedBox(height: SvSpace.s12),
      Text(
        'Switch between children to view their individual progress, '
        'attendance, and updates.',
        textAlign: TextAlign.center,
        style: Bp.sans(12, color: Bp.muted),
      ),
    ],
  );
}

class _FamilyRow extends StatelessWidget {
  const _FamilyRow({
    required this.child,
    required this.current,
    required this.onTap,
  });

  final ParentChild child;
  final bool current;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => PpTile(
    title: child.name,
    body: <String>[
      child.level ?? child.course,
      <String>[child.branch, ?child.slot].join(' • '),
    ].join('\n'),
    fill: current ? Bp.sand : Bp.white,
    leading: BpAvatar(size: 44, asset: child.avatar, name: child.name),
    meta: current
        ? const TpPill('Current', color: Bp.success, fill: Bp.successFill)
        : null,
    onTap: onTap,
  );
}

/// Figma `Dashboard / Today Class Detail` (`12583:77497`).
class TodayClassDetail extends StatelessWidget {
  const TodayClassDetail({super.key});

  @override
  Widget build(BuildContext context) {
    final ParentSample s = ParentScope.of(context).sample!;
    return TpPage(
      back: true,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          BpButton('Enter Live Classroom', onPressed: () => joinClass(context)),
          const SizedBox(height: 10),
          BpButton(
            'View Full Schedule',
            outlined: true,
            onPressed: () => ppGo(context, ParentShell.schedule),
          ),
        ],
      ),
      children: <Widget>[
        const TpHeader(
          title: "Today's Class",
          subtitle: 'Starting in 45 minutes',
        ),
        PpCard(
          children: <Widget>[
            const TpEyebrow('VOCAL CLASS'),
            const SizedBox(height: SvSpace.s8),
            Text(s.todayClass, style: Bp.serif(24)),
            const SizedBox(height: SvSpace.s4),
            Text(
              'With ${s.teacherShort} • Carnatic Vocal',
              style: Bp.sans(12, color: Bp.muted),
            ),
            const SizedBox(height: SvSpace.s12),
            for (final (String k, String v) in s.classDetail) PpRow(k, v),
          ],
        ),
      ],
    );
  }
}

/// Figma `Dashboard / Action Required Detail` (`12583:77806`) with
/// `Riyaz & Practice / Dialog — Mark Complete` (`12583:77566`).
class ActionRequiredDetail extends StatefulWidget {
  const ActionRequiredDetail({super.key});

  @override
  State<ActionRequiredDetail> createState() => _ActionRequiredDetailState();
}

class _ActionRequiredDetailState extends State<ActionRequiredDetail> {
  final Set<int> _done = <int>{};

  Future<void> _complete(int i) async {
    final bool ok = await showBpDialog(
      context,
      icon: LucideIcons.circleCheck,
      title: 'Mark as Complete?',
      message:
          'Confirm that this action has been completed. This will clear it '
          'from your Action Required list.',
      confirm: 'Mark Complete',
    );
    if (ok) setState(() => _done.add(i));
  }

  @override
  Widget build(BuildContext context) {
    final ParentSample s = ParentScope.of(context).sample!;
    final List<int> open = <int>[
      for (int i = 0; i < s.actions.length; i++)
        if (!_done.contains(i)) i,
    ];
    return TpPage(
      back: true,
      children: <Widget>[
        TpHeader(
          title: 'Action Required',
          subtitle: open.isEmpty
              ? 'Nothing needs your attention'
              : '${open.length} item${open.length == 1 ? '' : 's'} need'
                    '${open.length == 1 ? 's' : ''} your attention',
        ),
        for (final int i in open)
          PpCard(
            title: s.actions[i].title,
            trailing: TpPill(
              s.actions[i].meta,
              color: Bp.maroon,
              fill: const Color(0xFFFFF9E8),
            ),
            children: <Widget>[
              Text(s.actionDetails[i], style: Bp.sans(13, color: Bp.muted)),
              const SizedBox(height: 14),
              switch (i) {
                0 => BpButton(
                  'Pay Now',
                  onPressed: () => ppUnavailable(
                    context,
                    'Paying fees in the app',
                    'Online payments are not set up. Your branch can tell '
                        'you how to pay.',
                  ),
                ),
                1 => BpButton(
                  'View Homework',
                  onPressed: () => ppOpen(context, const PracticeOverview()),
                ),
                _ => BpButton(
                  'Confirm Attendance',
                  onPressed: () => _complete(i),
                ),
              },
            ],
          ),
      ],
    );
  }
}

/// Figma `Global Search / Search` (`12578:20789`): searches the Parent
/// destinations; a query with no match shows `No Search Results`.
class ParentSearch extends StatefulWidget {
  const ParentSearch({super.key});

  @override
  State<ParentSearch> createState() => _ParentSearchState();
}

class _ParentSearchState extends State<ParentSearch> {
  final TextEditingController _q = TextEditingController();
  int _chip = 0;

  static const List<String> _chips = <String>[
    'All',
    'Attendance',
    'Fees',
    'Practice',
    'Support',
  ];

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  void _search(String text) => setState(() => _q.text = text);

  @override
  Widget build(BuildContext context) {
    final ParentSample? s = ParentScope.of(context).sample;
    final String q = _q.text.trim().toLowerCase();
    final String chip = _chip == 0 ? '' : _chips[_chip].toLowerCase();
    final List<(IconData, String, void Function(BuildContext))> hits =
        <(IconData, String, void Function(BuildContext))>[
          for (final (IconData i, String l, void Function(BuildContext) g)
              in ppDestinations())
            if (l != 'Search' &&
                (q.isEmpty ||
                    l.toLowerCase().contains(q) ||
                    q.contains(l.toLowerCase())) &&
                (chip.isEmpty || l.toLowerCase().contains(chip)))
              (i, l, g),
        ];
    return TpPage(
      back: true,
      children: <Widget>[
        TextField(
          controller: _q,
          autofocus: false,
          textInputAction: TextInputAction.search,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Search across reports, attendance, schedules...',
            hintStyle: Bp.sans(14, color: Bp.muted),
            prefixIcon: const Icon(
              LucideIcons.search,
              size: 18,
              color: Bp.muted,
            ),
            filled: true,
            fillColor: Bp.sand,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 14),
        BpChips(
          labels: _chips,
          selected: _chip,
          onSelected: (int i) => setState(() => _chip = i),
        ),
        if (q.isEmpty && _chip == 0 && s != null) ...<Widget>[
          const PpCaps('RECENT SEARCHES'),
          for (final String r in s.recentSearches)
            PpTile(
              title: r,
              leading: const Icon(
                LucideIcons.history,
                size: 18,
                color: Bp.muted,
              ),
              onTap: () => _search(r.split(' ').first),
            ),
        ] else if (hits.isEmpty)
          TpEmpty(
            icon: LucideIcons.searchX,
            title: 'No Search Results',
            message:
                'No results found for your search. Try different keywords or '
                'browse categories.',
            primary: 'Clear Search',
            onPrimary: () => setState(() {
              _q.clear();
              _chip = 0;
            }),
          )
        else ...<Widget>[
          const PpCaps('RESULTS'),
          for (final (IconData i, String l, void Function(BuildContext) go)
              in hits)
            PpTile(
              title: l,
              fill: Bp.sand,
              leading: Icon(i, size: 18, color: Bp.maroon),
              onTap: () => go(context),
            ),
        ],
      ],
    );
  }
}

/// `States / Loading Skeleton` (`12612:3466`) and `States / Dashboard
/// Loading` (`12583:77355`).
class ParentLoading extends StatelessWidget {
  const ParentLoading({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Bp.canvas,
    body: SafeArea(
      child: Semantics(
        label: 'Loading your family',
        child: ListView(
          padding: const EdgeInsets.all(SvSpace.s16),
          children: const <Widget>[
            BpSkeleton(height: 40, width: 240),
            SizedBox(height: 10),
            BpSkeleton(height: 14, width: 180),
            SizedBox(height: SvSpace.s24),
            BpSkeleton(height: 113),
            SizedBox(height: SvSpace.s20),
            BpSkeleton(height: 207),
            SizedBox(height: SvSpace.s20),
            BpSkeleton(height: 86),
          ],
        ),
      ),
    ),
  );
}

/// `States / Error Network` (`12612:3420`).
class ParentNetworkError extends StatelessWidget {
  const ParentNetworkError({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Bp.canvas,
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(SvSpace.s24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            TpEmpty(
              icon: LucideIcons.wifiOff,
              title: 'Connection Lost',
              message:
                  'Unable to connect to SaMaVeDa. Please check your internet '
                  'connection and try again.',
              primary: 'Try Again',
              onPrimary: onRetry,
            ),
          ],
        ),
      ),
    ),
  );
}
