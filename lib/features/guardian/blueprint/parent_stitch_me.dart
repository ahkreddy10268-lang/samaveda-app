import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';
import '../../student/blueprint/bp_kit.dart';
import 'parent_data.dart';
import 'parent_stitch_child.dart'
    show DevicePracticeTimer, ParentScheduleUpdates;
import 'parent_stitch_fees.dart';
import 'pp_shell.dart';

/// Google Stitch parent batch E, the parent who also learns ("Family with
/// Me"): the Me card and summary on Family, My Learning, My Practice &
/// Schedule, and Family Fees. Preview data only (ParentData.me); online
/// class links stay closed until the academy shares them.

String _me(BuildContext context) =>
    'Me — ${ParentScope.of(context).data.parentName?.split(' ').first ?? 'Parent'}';

Widget _muted(BuildContext context, String s) => Text(
  s,
  style: SvType.body.copyWith(color: SvColors.of(context).textSecondaryAa),
);

Widget _bold(BuildContext context, String s) => Text(
  s,
  style: SvType.bodyBold.copyWith(color: SvColors.of(context).textPrimary),
);

/// Eyebrow and the "viewing Me" line every Me page starts with.
List<Widget> _meHeader(BuildContext context, ParentLearner me) => <Widget>[
  Text(
    'Parent Space · Me',
    style: SvType.label.copyWith(color: SvColors.of(context).gold700),
  ),
  BpCard(
    sand: true,
    padding: 12,
    child: Text(
      'Viewing: ${_me(context)} · ${me.course} · ${me.mode}',
      style: SvType.caption.copyWith(color: SvColors.of(context).textPrimary),
    ),
  ),
  Text(
    'ILLUSTRATIVE SAMPLE',
    style: SvType.overline.copyWith(
      color: SvColors.of(context).textSecondaryAa,
    ),
  ),
];

const String _nextClass = 'Sun, 20 Dec · 7:00 AM';

/// A disabled Join button with the reason under it.
class _JoinLater extends StatelessWidget {
  const _JoinLater();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      const SvPill(
        label: 'Join',
        icon: Icons.videocam_outlined,
        onPressed: null,
      ),
      const SizedBox(height: SvSpace.s4),
      Text(
        'Join opens 10 min before class, once the academy shares the link.',
        textAlign: TextAlign.center,
        style: SvType.caption.copyWith(
          color: SvColors.of(context).textSecondaryAa,
        ),
      ),
    ],
  );
}

// ------------------------------------------------------------ on Family

/// The Me card, My Learning summary and family week for the Family tab
/// (Stitch parent-home-family-with-me). Empty when the parent isn't a
/// learner.
class ParentMeOnFamily extends StatelessWidget {
  const ParentMeOnFamily({super.key});

  @override
  Widget build(BuildContext context) {
    final ParentData data = ParentScope.of(context).data;
    final ParentLearner? me = data.me;
    final SvColors c = SvColors.of(context);
    if (data.realLearner) {
      // Real parent-learner: honest until the academy enrols them.
      return Padding(
        padding: const EdgeInsets.only(bottom: SvSpace.s16),
        child: BpCard(
          sand: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'Me · My Learning',
                style: SvType.h3.copyWith(color: c.textPrimary),
              ),
              const SizedBox(height: SvSpace.s4),
              _muted(
                context,
                'The academy has marked you as a learner too. Your classes, '
                'practice and schedule appear here once you are enrolled in '
                'a batch. Your fees show with the family fees.',
              ),
            ],
          ),
        ),
      );
    }
    if (me == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SvNavRow(
          iconData: Icons.person_outline,
          title: _me(context),
          subtitle: 'Learner · ${me.course} · ${me.mode}',
          onTap: () => ppOpen(context, const ParentMyLearning()),
        ),
        const SizedBox(height: SvSpace.s12),
        BpCard(
          sand: true,
          onTap: () => ppOpen(context, const ParentMyLearning()),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Wrap(
                spacing: SvSpace.s8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  Text(
                    'My Learning',
                    style: SvType.h3.copyWith(color: c.textPrimary),
                  ),
                  const SvChip(label: 'Illustrative Sample'),
                ],
              ),
              _muted(context, '${me.course} · ${me.mode} · ${me.teacher}'),
              const SizedBox(height: SvSpace.s8),
              _bold(context, 'Next class: $_nextClass (video call)'),
              const SizedBox(height: SvSpace.s8),
              const _JoinLater(),
            ],
          ),
        ),
        const SizedBox(height: SvSpace.s12),
        SvShortcutGrid(
          items: <SvShortcut>[
            (
              icon: Icons.music_note_outlined,
              label: 'My Practice',
              onTap: () => ppOpen(context, const ParentMyPractice()),
            ),
            (
              icon: Icons.calendar_month_outlined,
              label: 'My Schedule',
              onTap: () => ppOpen(context, const ParentMyPractice(tab: 1)),
            ),
            (
              icon: Icons.account_balance_wallet_outlined,
              label: 'Family Fees',
              onTap: () => ppOpen(context, const ParentFamilyFees()),
            ),
          ],
        ),
        const SizedBox(height: SvSpace.s12),
        const SvSectionHeader(title: 'This week for the family'),
        SvInfoRow(label: 'Me', value: 'Sun 7:00 AM ${me.course} (Online)'),
        for (final (int i, String at) in const <(int, String)>[
          (0, 'Sat 3:00 PM'),
          (1, 'Sat 5:00 PM'),
        ])
          if (i < data.children.length)
            SvInfoRow(
              label: data.children[i].firstName,
              value:
                  '$at ${data.children[i].course} '
                  '(${data.children[i].branch})',
            ),
        const SizedBox(height: SvSpace.s8),
        SvNavRow(
          iconData: Icons.receipt_long_outlined,
          title: 'Family Fees',
          subtitle: '3 items · 1 due for Me',
          onTap: () => ppOpen(context, const ParentFamilyFees()),
        ),
        const SizedBox(height: SvSpace.s16),
      ],
    );
  }
}

// ---------------------------------------------------------- my learning

/// Stitch parent-my-learning.
class ParentMyLearning extends StatelessWidget {
  const ParentMyLearning({super.key});

  @override
  Widget build(BuildContext context) {
    final ParentLearner me = ParentScope.of(context).data.me!;
    final SvColors c = SvColors.of(context);
    return BpPage(
      title: 'My Learning',
      gap: 16,
      children: <Widget>[
        ..._meHeader(context, me),
        BpCard(
          child: Column(
            children: <Widget>[
              SvInfoRow(label: 'Level', value: me.level),
              SvInfoRow(label: 'Mode', value: me.mode),
              SvInfoRow(label: 'Teacher', value: me.teacher),
              const SvInfoRow(label: 'Joined', value: 'Sample date'),
            ],
          ),
        ),
        const SvSectionHeader(title: 'Current Lesson'),
        BpCard(
          sand: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _bold(context, 'Geetham — Sri Gananatha (Malahari), first line'),
              const SizedBox(height: SvSpace.s8),
              Semantics(
                label: 'Lesson 40 percent complete',
                child: LinearProgressIndicator(
                  value: 0.4,
                  minHeight: 6,
                  color: c.primary,
                  backgroundColor: c.divider,
                  borderRadius: BorderRadius.circular(SvRadius.full),
                ),
              ),
              const SizedBox(height: SvSpace.s4),
              _muted(context, '40%'),
            ],
          ),
        ),
        const SvSectionHeader(title: 'Notes from Guru'),
        BpCard(
          child: _muted(
            context,
            'Steady breath support on the first line. Keep the madhyamam '
            'gentle as we move into the second line.',
          ),
        ),
        const SvSectionHeader(title: 'Assignments'),
        for (final (String task, String due, String status)
            in const <(String, String, String)>[
              ('Learn the second line', 'Due Fri', 'In progress'),
              ('Record the first line once', 'Due Sun', 'Not started'),
            ])
          SvNavRow(
            iconData: Icons.assignment_outlined,
            title: task,
            subtitle: '$due · $status',
            onTap: null,
          ),
        const SvSectionHeader(title: 'Attendance'),
        _muted(context, '5 of 6 classes this term'),
        const SvSectionHeader(title: 'Certificates & Milestones'),
        _muted(
          context,
          "Your first milestone will appear after your teacher's review.",
        ),
        SvNavRow(
          iconData: Icons.music_note_outlined,
          title: 'My Practice & Schedule',
          onTap: () => ppOpen(context, const ParentMyPractice()),
        ),
      ],
    );
  }
}

// ------------------------------------------------- my practice/schedule

/// Stitch parent-my-practice-schedule: Practice and Schedule tabs.
class ParentMyPractice extends StatefulWidget {
  const ParentMyPractice({super.key, this.tab = 0});
  final int tab;

  @override
  State<ParentMyPractice> createState() => _ParentMyPracticeState();
}

class _ParentMyPracticeState extends State<ParentMyPractice> {
  late int _tab = widget.tab;

  static const List<(String, int)> _week = <(String, int)>[
    ('M', 15),
    ('T', 0),
    ('W', 20),
    ('T', 10),
    ('F', 0),
    ('S', 25),
    ('S', 0),
  ];

  @override
  Widget build(BuildContext context) {
    final ParentLearner me = ParentScope.of(context).data.me!;
    final SvColors c = SvColors.of(context);
    final int total = _week.fold(0, (int a, (String, int) d) => a + d.$2);
    return BpPage(
      title: _tab == 0 ? 'My Practice' : 'My Schedule',
      gap: 16,
      children: <Widget>[
        ..._meHeader(context, me),
        SvSegmented(
          options: const <String>['Practice', 'Schedule'],
          selected: _tab,
          onChanged: (int i) => setState(() => _tab = i),
        ),
        if (_tab == 0) ...<Widget>[
          const DevicePracticeTimer(),
          BpCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _bold(context, 'This week · $total min'),
                const SizedBox(height: SvSpace.s12),
                Semantics(
                  label:
                      'Practice minutes this week: '
                      '${_week.map(((String, int) d) => d.$2).join(', ')}',
                  excludeSemantics: true,
                  child: SizedBox(
                    height: 96,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        for (final (String day, int min) in _week)
                          Expanded(
                            child: Column(
                              children: <Widget>[
                                Expanded(
                                  child: Align(
                                    alignment: Alignment.bottomCenter,
                                    child: FractionallySizedBox(
                                      heightFactor: 0.06 + min / 27,
                                      child: Container(
                                        margin: const EdgeInsets.symmetric(
                                          horizontal: SvSpace.s4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: min == 0
                                              ? c.divider
                                              : c.primary,
                                          borderRadius: BorderRadius.circular(
                                            SvRadius.sm,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: SvSpace.s4),
                                Text(
                                  day,
                                  style: SvType.caption.copyWith(
                                    color: c.textSecondaryAa,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          SvSectionHeader(title: 'Teacher-Assigned Practice'),
          _muted(context, 'From ${me.teacher}'),
          for (final String t in const <String>[
            'Sing the first line with the shruti box — 10 min daily',
            'Listen to the reference recording — 2 times',
          ])
            SvNavRow(
              iconData: Icons.check_box_outline_blank,
              title: t,
              onTap: null,
            ),
          const SvSectionHeader(title: 'Riyaz Guidance & Shrutis'),
          BpCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _muted(context, '• Start with the tanpura at your shruti.'),
                _muted(context, '• Practise at the same time each day.'),
                _muted(
                  context,
                  '• Short daily practice beats one long session.',
                ),
              ],
            ),
          ),
        ] else ...<Widget>[
          const SvSectionHeader(title: 'Upcoming Online Classes'),
          BpCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _bold(context, _nextClass),
                _muted(context, '${me.course} · Online'),
                const SizedBox(height: SvSpace.s8),
                const _JoinLater(),
              ],
            ),
          ),
          SvNavRow(
            iconData: Icons.event_outlined,
            title: 'Sun, 27 Dec · 7:00 AM',
            subtitle: '${me.course} · Online · Scheduled',
            onTap: null,
          ),
          SvNavRow(
            iconData: Icons.update_outlined,
            title: 'Schedule changes',
            onTap: () => ppOpen(context, const ParentScheduleUpdates()),
          ),
        ],
      ],
    );
  }
}

// --------------------------------------------------------- family fees

/// Stitch parent-family-fees-with-me: the parent's and children's fees in
/// one list, filtered by learner.
class ParentFamilyFees extends StatefulWidget {
  const ParentFamilyFees({super.key});

  @override
  State<ParentFamilyFees> createState() => _ParentFamilyFeesState();
}

class _ParentFamilyFeesState extends State<ParentFamilyFees> {
  /// 0 all, 1 me, then child index + 2.
  int _filter = 0;

  static const ParentFeeSample _mine = ParentFeeSample(
    child: -1,
    title: 'January tuition · Vocal (Online)',
    ref: 'FEE-2026-901 (Sample)',
    due: '5 Jan 2027',
    status: 'Due',
    amount: 4500,
    lines: <(String, int)>[('Vocal · Online · 4 classes', 4500)],
  );

  @override
  Widget build(BuildContext context) {
    final ParentData data = ParentScope.of(context).data;
    final SvColors c = SvColors.of(context);
    final List<(int, String, String, String)>
    items = <(int, String, String, String)>[
      (-1, 'Due', 'Due 5 Jan', '${data.me?.course ?? ''} · January tuition'),
      (0, 'Paid', 'Paid', '${data.children.first.course} · January tuition'),
      if (data.children.length > 1)
        (
          1,
          'Under review',
          'Under review',
          '${data.children[1].course} · January tuition',
        ),
    ];
    bool shown(int who) =>
        _filter == 0 || (_filter == 1 && who < 0) || _filter == who + 2;
    return BpPage(
      title: 'Family Fees',
      gap: 16,
      children: <Widget>[
        Text('Parent Space', style: SvType.label.copyWith(color: c.gold700)),
        BpChips(
          labels: <String>[
            'All',
            'Me',
            for (final ParentChild k in data.children) k.firstName,
          ],
          selected: _filter,
          onSelected: (int i) => setState(() => _filter = i),
        ),
        BpCard(
          sand: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _bold(context, 'Summary · Illustrative Sample'),
              const SvInfoRow(label: 'Due this month', value: '1'),
              const SvInfoRow(label: 'Paid this term', value: '4'),
              const SvInfoRow(label: 'Under review', value: '1'),
            ],
          ),
        ),
        const SvSectionHeader(title: 'Fee Items'),
        for (final (int who, String status, String line, String what) in items)
          if (shown(who))
            BpCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    who < 0 ? 'Me' : data.children[who].firstName,
                    style: SvType.caption.copyWith(color: c.gold700),
                  ),
                  _bold(context, what),
                  const SizedBox(height: SvSpace.s4),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: SvChip(
                      label: line,
                      tone: switch (status) {
                        'Paid' => SvChipTone.positive,
                        'Due' => SvChipTone.warning,
                        _ => SvChipTone.neutral,
                      },
                    ),
                  ),
                  if (who < 0) ...<Widget>[
                    const SizedBox(height: SvSpace.s8),
                    SvPill(
                      label: 'Pay Now',
                      onPressed: () => ppOpen(
                        context,
                        const ParentPaymentInstructions(fee: _mine),
                      ),
                    ),
                  ],
                ],
              ),
            ),
        _muted(
          context,
          'Fees for you and your children are in one place. Pay each item '
          'separately.',
        ),
        SvNavRow(
          iconData: Icons.receipt_long_outlined,
          title: 'Payment History & Receipts',
          onTap: () => ppOpen(context, const ParentPaymentHistory()),
        ),
      ],
    );
  }
}
