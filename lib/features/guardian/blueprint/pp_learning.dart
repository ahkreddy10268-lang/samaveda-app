import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';

import '../../student/blueprint/bp_kit.dart';
import '../../teacher/blueprint/tp_kit.dart';
import 'parent_data.dart';
import 'pp_comms.dart';
import 'pp_home.dart';
import 'pp_schedule.dart';
import 'pp_shell.dart';

const Color _cream = Color(0xFFFFF9E8);

Widget _quote(String text) => Text(
  text,
  style: Bp.serif(15)
      .copyWith(fontStyle: FontStyle.italic, fontWeight: FontWeight.w600),
);

/// Figma `Learning Progress / Learning Progress` (`12578:20111`), the
/// Progress tab.
class LearningProgress extends StatefulWidget {
  const LearningProgress({super.key});

  @override
  State<LearningProgress> createState() => _LearningProgressState();
}

class _LearningProgressState extends State<LearningProgress> {
  int _period = 1;

  List<(IconData, String, VoidCallback)> _actions(
    BuildContext context,
  ) => <(IconData, String, VoidCallback)>[
    (
      LucideIcons.calendarCheck,
      'Attendance',
      () => ppGo(context, ParentShell.schedule),
    ),
    (
      LucideIcons.music,
      'Practice',
      () => ppOpen(context, const PracticeOverview()),
    ),
    (
      LucideIcons.award,
      'Certificates',
      () => ppOpen(context, const ParentCertificates()),
    ),
    (
      LucideIcons.messageCircle,
      'Messages',
      () => ppGo(context, ParentShell.communication),
    ),
    (LucideIcons.clock, 'Schedule', () => ppGo(context, ParentShell.schedule)),
    (
      LucideIcons.clipboardCheck,
      'Assessments',
      () => ppUnavailable(
        context,
        'Assessment results',
        'They open once the academy approves its assessment criteria.',
      ),
    ),
    (
      LucideIcons.calendar,
      'Events',
      () => ppOpen(context, const ParentEvents()),
    ),
    (
      LucideIcons.chartLine,
      'Analytics',
      () => ppUnavailable(context, 'Progress analytics'),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final ParentScope scope = ParentScope.of(context);
    final ParentSample? s = scope.sample;
    final ParentChild? child = scope.current;
    return TpPage(
      back: true, // opened from the child profile (D85)
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(
            child == null ? 'Progress' : "${child.firstName}'s Progress",
            style: Bp.serif(32),
          ),
        ),
        if (s == null)
          TpEmpty(
            icon: LucideIcons.trendingUp,
            title: 'No progress shared yet',
            message: child == null
                ? 'Progress appears once the academy links your child.'
                : "${child.firstName}'s lessons, skills and Musical Growth "
                      'appear here once their teacher shares them.',
          )
        else
          ..._sample(context, s, child!),
        const PpCaps('QUICK ACTIONS'),
        PpQuickGrid(_actions(context)),
      ],
    );
  }

  List<Widget> _sample(
    BuildContext context,
    ParentSample s,
    ParentChild child,
  ) => <Widget>[
    const SizedBox(height: SvSpace.s16),
    BpChips(
      labels: const <String>['Weekly', 'Monthly', 'Quarterly', 'All Time'],
      selected: _period,
      onSelected: (int i) => setState(() => _period = i),
    ),
    PpCard(
      fill: Bp.white,
      title: s.courseTitle,
      trailing: const TpPill('68% COMPLETE', color: Bp.goldInk, fill: _cream),
      children: <Widget>[
        Row(
          children: <Widget>[
            const PpCircle('68%'),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Completed 24 of 36 Lessons',
                    style: Bp.sans(13, weight: Bp.semi),
                  ),
                  const SizedBox(height: SvSpace.s4),
                  Text(
                    'Keep up the consistent Riyaz to reach the next milestone.',
                    style: Bp.sans(11, color: Bp.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    ),
    const SizedBox(height: SvSpace.s16),
    PpGrid(<Widget>[
      for (final (String v, String l) in s.progressStats) PpStat(v, l),
    ]),
    PpCard(
      fill: Bp.white,
      title: 'Skill Assessment Grid',
      children: <Widget>[
        for (final (String k, double v) in s.skills) ...<Widget>[
          Row(
            children: <Widget>[
              Expanded(child: Text(k, style: Bp.sans(12))),
              Text(
                '${(v * 100).round()}%',
                style: Bp.sans(12, weight: Bp.bold, color: Bp.maroon),
              ),
            ],
          ),
          const SizedBox(height: SvSpace.s4),
          TpBar(v),
          const SizedBox(height: 10),
        ],
      ],
    ),
    PpCard(
      fill: _cream,
      children: <Widget>[
        TpEyebrow("${s.teacherShort}'s assessment"),
        const SizedBox(height: SvSpace.s8),
        _quote('“${s.guruRemark}”'),
      ],
    ),
    PpCard(
      fill: _cream,
      children: <Widget>[
        const TpEyebrow('NEXT MILESTONE'),
        const SizedBox(height: SvSpace.s8),
        Text(
          'Complete Module 5 — Shankarabharanam Avarohanam',
          style: Bp.sans(14, weight: Bp.bold),
        ),
        const SizedBox(height: 6),
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                '3 of 4 lessons completed',
                style: Bp.sans(11, color: Bp.muted),
              ),
            ),
            Text('75%', style: Bp.sans(12, weight: Bp.bold)),
          ],
        ),
        const SizedBox(height: 6),
        const TpBar(0.75),
      ],
    ),
    PpCard(
      fill: Bp.white,
      title: 'Learning Consistency',
      trailing: Text('This Week', style: Bp.sans(11, color: Bp.muted)),
      children: <Widget>[
        Semantics(
          label: '5 of 7 days practiced this week',
          excludeSemantics: true,
          child: Row(
            children: <Widget>[
              for (int i = 0; i < 7; i++)
                Expanded(
                  child: Column(
                    children: <Widget>[
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: s.week[i] ? Bp.maroon : Bp.sand,
                      ),
                      const SizedBox(height: SvSpace.s4),
                      Text(
                        maxLines: 1,
                        overflow: TextOverflow.fade,
                        softWrap: false,
                        const <String>[
                          'Mon',
                          'Tue',
                          'Wed',
                          'Thu',
                          'Fri',
                          'Sat',
                          'Sun',
                        ][i],
                        style: Bp.sans(
                          10,
                          color: s.week[i] ? Bp.maroon : Bp.muted,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          '5 of 7 days practiced — Great consistency! 🎯',
          style: Bp.sans(12, weight: Bp.semi),
        ),
      ],
    ),
    PpCard(
      fill: Bp.white,
      title: 'Learning Timeline',
      trailing: PpLink(
        'View All ›',
        onTap: () => ppUnavailable(context, 'The full learning timeline'),
      ),
      children: <Widget>[
        for (final PpItem t in s.timeline)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        t.title,
                        style: Bp.sans(13, weight: Bp.semi, color: Bp.maroon),
                      ),
                      Text(t.body, style: Bp.sans(11, color: Bp.muted)),
                    ],
                  ),
                ),
                Text(t.meta, style: Bp.sans(10, color: Bp.muted)),
              ],
            ),
          ),
      ],
    ),
    PpCard(
      fill: Bp.white,
      title: 'Teacher Feedback',
      trailing: PpLink(
        'Full History ›',
        onTap: () => ppUnavailable(context, 'Feedback history'),
      ),
      children: <Widget>[
        const TpEyebrow('LATEST — JULY 2024'),
        for (final (String head, List<String> lines, Color fill, IconData dot)
            in <(String, List<String>, Color, IconData)>[
              ('STRENGTHS', s.strengths, _cream, Icons.circle),
              (
                'AREAS FOR IMPROVEMENT',
                s.improvements,
                Bp.sand,
                Icons.circle_outlined,
              ),
              (
                'PRACTICE SUGGESTIONS',
                s.suggestions,
                Bp.sand,
                LucideIcons.arrowRight,
              ),
            ])
          Container(
            margin: const EdgeInsets.only(top: SvSpace.s12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(SvRadius.lg),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                TpEyebrow(head),
                for (final String l in lines)
                  Padding(
                    padding: const EdgeInsets.only(top: SvSpace.s8),
                    child: Row(
                      children: <Widget>[
                        Icon(dot, size: 8, color: Bp.gold),
                        const SizedBox(width: 10),
                        Expanded(child: Text(l, style: Bp.sans(12))),
                      ],
                    ),
                  ),
              ],
            ),
          ),
      ],
    ),
    PpCard(
      fill: Bp.white,
      title: 'Weekly Progress',
      children: <Widget>[
        PpBars(s.weeklyMinutes, const <String>[
          'M',
          'T',
          'W',
          'T',
          'F',
          'S',
          'S',
        ]),
        const SizedBox(height: SvSpace.s8),
        Text(
          'Practice minutes per day — Avg 44 min/day',
          style: Bp.sans(11, color: Bp.muted),
        ),
      ],
    ),
    const TpSection('Monthly Summary — July'),
    PpGrid(<Widget>[
      for (final (String k, String v) in s.monthly) PpStat(v, k, sub: ''),
    ]),
    const SizedBox(height: SvSpace.s12),
    _quote('“Every small step builds a lifelong relationship with music.”'),
    TpSection(
      'Achievements',
      action: 'VIEW ALL',
      onAction: () => ppOpen(context, const ParentCertificates()),
    ),
    const TpEyebrow('RECENTLY COMPLETED'),
    const SizedBox(height: 10),
    for (final PpItem a in s.achievements)
      PpTile(
        title: a.title,
        body: a.body,
        fill: _cream,
        leading: const Icon(LucideIcons.award, size: 22, color: Bp.gold),
        meta: Text(a.meta, style: Bp.sans(10, color: Bp.muted)),
      ),
    const SizedBox(height: 6),
    const TpEyebrow('UPCOMING'),
    const SizedBox(height: 10),
    for (final (String t, String b) in s.upcomingAchievements)
      PpTile(
        title: t,
        body: b,
        fill: Bp.sand,
        leading: const Icon(LucideIcons.target, size: 18, color: Bp.maroon),
      ),
  ];
}

/// Figma `Riyaz & Practice / Practice Overview` (`12578:20255`).
class PracticeOverview extends StatelessWidget {
  const PracticeOverview({super.key});

  @override
  Widget build(BuildContext context) {
    final ParentSample? s = ParentScope.of(context).sample;
    const String reason =
        'Practice tracking opens once teachers set practice for your child.';
    if (s == null) {
      return TpPage(
        back: true,
        children: <Widget>[
          const TpHeader(title: 'Riyaz & Practice'),
          TpEmpty(
            icon: LucideIcons.music,
            title: 'No Practice Logged',
            message:
                'No practice sessions recorded yet. Start tracking daily riyaz '
                'practice.',
            primary: 'Start Practicing',
            onPrimary: () => ppUnavailable(context, 'Logging practice', reason),
          ),
        ],
      );
    }
    return TpPage(
      back: true,
      children: <Widget>[
        const TpHeader(title: 'Riyaz & Practice'),
        PpCard(
          fill: Bp.maroon,
          children: <Widget>[
            Text(
              '12 Day Riyaz Streak! 🔥',
              style: Bp.serif(24, color: Bp.white),
            ),
            const SizedBox(height: SvSpace.s4),
            Text(
              '18 Hours total practice logged this month',
              style: Bp.sans(12, color: Bp.sand),
            ),
          ],
        ),
        PpCard(
          fill: Bp.white,
          title: 'Weekly Practice Minutes',
          children: <Widget>[
            PpBars(s.weeklyMinutes, const <String>[
              'M',
              'T',
              'W',
              'T',
              'F',
              'S',
              'S',
            ], highlight: 3),
          ],
        ),
        PpCard(
          fill: _cream,
          children: <Widget>[
            Text(
              "Teacher's Recommended Drill",
              style: Bp.sans(14, weight: Bp.bold, color: Bp.maroon),
            ),
            const SizedBox(height: 6),
            Text(
              'Focus on Arohanam patterns in Mayamalavagowla for 15 mins daily '
              'before jumping to Raga Shankarabharanam.',
              style: Bp.sans(12),
            ),
          ],
        ),
        PpCard(
          fill: Bp.white,
          title: "Today's Practice Status",
          trailing: const TpPill(
            '67% COMPLETE',
            color: Bp.goldInk,
            fill: _cream,
          ),
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    "Today's Goal: 30 min",
                    style: Bp.sans(13, weight: Bp.semi),
                  ),
                ),
                Text('20/30', style: Bp.serif(18)),
              ],
            ),
            const SizedBox(height: SvSpace.s8),
            const TpBar(0.67),
            const SizedBox(height: SvSpace.s8),
            Text(
              'Keep going! 10 min remaining',
              style: Bp.sans(12, color: Bp.success),
            ),
            Text('Last logged: 2h ago', style: Bp.sans(11, color: Bp.muted)),
            const SizedBox(height: 14),
            BpButton(
              'Log Practice',
              icon: LucideIcons.plus,
              onPressed: () => ppAct(
                context,
                action: 'Logging practice',
                reason: reason,
                simulate: () => showSvToast(
                  context,
                  "Practice Logged — today's session has been recorded.",
                ),
              ),
            ),
          ],
        ),
        const TpSection('Practice Goals'),
        for (final (String k, String goal, String done, double v)
            in s.practiceGoals)
          PpCard(
            fill: Bp.white,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(child: TpEyebrow(k)),
                  Text(
                    '${(v * 100).round()}%',
                    style: Bp.sans(12, weight: Bp.bold, color: Bp.maroon),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text('$goal • $done', style: Bp.sans(12, color: Bp.muted)),
              const SizedBox(height: 6),
              TpBar(v),
            ],
          ),
        const TpSection('Practice Stats'),
        PpGrid(<Widget>[
          for (final (String k, String v) in s.practiceStats) PpStat(v, k),
        ]),
        PpCard(
          fill: Bp.white,
          title: 'Practice Completion',
          trailing: const TpPill(
            '72% COMPLETE',
            color: Bp.goldInk,
            fill: _cream,
          ),
          children: <Widget>[
            const TpBar(0.72),
            const SizedBox(height: SvSpace.s8),
            Text(
              '22 of 30 days practiced this month',
              style: Bp.sans(12, color: Bp.muted),
            ),
          ],
        ),
        TpSection(
          'Upcoming Assignments',
          action: 'VIEW ALL',
          onAction: () => ppUnavailable(context, 'All practice assignments'),
        ),
        for (final (String d, String t, String p, String due) in s.assignments)
          PpTile(
            title: t,
            body: due,
            fill: Bp.sand,
            leading: PpDate(d, 'JUL'),
            meta: TpPill(
              p,
              color: p == 'High' ? Bp.danger : Bp.late,
              fill: p == 'High' ? Bp.dangerFill : Bp.lateFill,
            ),
          ),
        const PpCaps('QUICK ACTIONS'),
        PpQuickGrid(<(IconData, String, VoidCallback)>[
          for (final (IconData i, String l) in const <(IconData, String)>[
            (LucideIcons.calendar, 'Calendar'),
            (LucideIcons.history, 'History'),
            (LucideIcons.chartLine, 'Analytics'),
            (LucideIcons.clipboardList, 'Assignments'),
          ])
            (i, l, () => ppUnavailable(context, 'Practice $l'.trim())),
          (
            LucideIcons.award,
            'Achievements',
            () => ppOpen(context, const ParentCertificates()),
          ),
          (
            LucideIcons.messageSquare,
            'Feedback',
            () => ppOpen(context, const MessageDetail()),
          ),
        ]),
      ],
    );
  }
}

/// Figma `Riyaz & Practice / Guidance Overview` (`12578:20532`), opened from
/// the Dashboard's weekly insight.
class GuidanceOverview extends StatelessWidget {
  const GuidanceOverview({super.key});

  @override
  Widget build(BuildContext context) {
    final ParentSample s = ParentScope.of(context).sample!;
    return TpPage(
      back: true,
      children: <Widget>[
        const TpHeader(
          title: 'Supporting Your Child',
          subtitle: 'Home resources & teacher guidelines',
        ),
        const TpSection('Practice Tips at Home'),
        PpGrid(<Widget>[
          for (final (String t, String b) in s.tips)
            PpCard(
              children: <Widget>[
                Text(
                  t,
                  style: Bp.sans(13, weight: Bp.bold, color: Bp.maroon),
                ),
                const SizedBox(height: SvSpace.s4),
                Text(b, style: Bp.sans(11, color: Bp.muted)),
              ],
            ),
        ]),
        const TpSection('How to Help'),
        for (final (String t, String b) in s.help)
          PpTile(title: t, body: b, fill: Bp.sand),
        const TpSection('Recommended Listening'),
        for (final (String t, String d) in s.listening)
          PpTile(
            title: t,
            body: d,
            fill: Bp.white,
            leading: const Icon(LucideIcons.circlePlay, color: Bp.maroon),
            onTap: () => ppUnavailable(
              context,
              'Playing recordings',
              'Recordings are not in the app yet.',
            ),
          ),
        const TpSection('Learning Resources'),
        Text(
          'Articles, videos & practice materials',
          style: Bp.sans(12, color: Bp.muted),
        ),
        const SizedBox(height: SvSpace.s12),
        PpQuickGrid(<(IconData, String, VoidCallback)>[
          for (final (IconData i, String l) in const <(IconData, String)>[
            (LucideIcons.fileText, 'Articles'),
            (LucideIcons.video, 'Videos'),
            (LucideIcons.download, 'Downloads'),
            (LucideIcons.circleQuestionMark, 'FAQs'),
          ])
            (i, l, () => ppUnavailable(context, 'Learning resources')),
        ]),
        const SizedBox(height: SvSpace.s16),
        PpTile(
          title: 'Development Milestones',
          body: "Track your child's musical journey",
          fill: Bp.sand,
          onTap: () => ppGo(context, ParentShell.progress),
        ),
        PpTile(
          title: 'Teacher Recommendations',
          body: "This week's focus areas",
          fill: Bp.sand,
          onTap: () => ppGo(context, ParentShell.progress),
        ),
        const SizedBox(height: SvSpace.s8),
        BpButton(
          'Message ${s.teacherShort}',
          onPressed: () => ppOpen(context, const MessageDetail()),
        ),
      ],
    );
  }
}

/// Figma `Certificates / Certificates` (`12578:20426`). No certificate file
/// exists in the app, so download and share explain why.
class ParentCertificates extends StatelessWidget {
  const ParentCertificates({super.key});

  @override
  Widget build(BuildContext context) {
    final ParentScope scope = ParentScope.of(context);
    final ParentSample? s = scope.sample;
    final String name = scope.current?.firstName ?? 'Your child';
    const String reason = 'Certificates are not issued in the app yet.';
    return TpPage(
      back: true,
      children: <Widget>[
        TpHeader(
          title: 'Certificates & Achievements',
          subtitle: "$name's musical milestones & awards",
        ),
        if (s == null)
          TpEmpty(
            icon: LucideIcons.award,
            title: 'No Certificates',
            message:
                'Certificates will appear here as your child completes levels '
                'and assessments.',
            primary: 'View Learning Progress',
            onPrimary: () => ppGo(context, ParentShell.progress),
          )
        else ...<Widget>[
          for (final (String kind, String date, String title) in s.certificates)
            PpCard(
              fill: _cream,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(child: TpEyebrow(kind)),
                    Text(date, style: Bp.sans(11, color: Bp.muted)),
                  ],
                ),
                const SizedBox(height: SvSpace.s8),
                Text(title, style: Bp.serif(20)),
                const SizedBox(height: SvSpace.s12),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: BpButton(
                        'Download PDF',
                        onPressed: () => ppUnavailable(
                          context,
                          'Downloading certificates',
                          reason,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: BpButton(
                        'Share',
                        outlined: true,
                        onPressed: () => ppUnavailable(
                          context,
                          'Sharing certificates',
                          reason,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          const TpSection('Achievement Timeline'),
          for (final (String t, String d) in s.journey)
            PpTile(
              title: t,
              body: d,
              fill: Bp.sand,
              leading: const Icon(
                LucideIcons.circleCheck,
                size: 18,
                color: Bp.gold,
              ),
            ),
        ],
      ],
    );
  }
}
