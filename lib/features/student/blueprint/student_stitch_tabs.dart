import 'package:material_ui/material_ui.dart';

import '../../../core/content/academy_channels.dart';
import '../../../core/platform/external_links.dart';
import '../../../design_system/design_system.dart';
import '../../events/events_data.dart';
import '../../events/events_screens.dart';
import '../../family/child_growth.dart';
import '../../family/family_repository.dart';
import '../../identity/presentation/privacy_terms_screen.dart';
import '../../messages/messages.dart';
import '../../messages/role_messages.dart';
import 'bp_kit.dart';
import 'bp_modules.dart';
import 'bp_shell.dart';
import 'bp_tabs.dart' show bpFeesPending, bpPending, realStudent;
import 'student_data.dart';
import 'student_stitch_fees.dart';
import 'student_stitch_more.dart';

/// Stitch student sample content (st-learningactive, st-growthnotes,
/// st-adultprofile). Shown only for the established preview student on
/// review builds ([StudentData.history]); real accounts never see it.
abstract final class StudentStitchSample {
  static const String teacher = 'Sample Guru';

  /// (title, due, state, progress, teacher note).
  static const List<(String, String?, String, double?, String?)> tasks =
      <(String, String?, String, double?, String?)>[
        ('Janta Varisai 1–2 (Sample)', 'Due Sat 14 Dec', 'New', null, null),
        (
          'Sarali Varisai 1–4, slow then medium speed (Sample)',
          'Due Wed 11 Dec',
          'In progress',
          0.6,
          null,
        ),
        (
          'Bowing exercise: open strings (Sample)',
          null,
          'Reviewed',
          null,
          '"Good tone, keep the bow straight."',
        ),
      ];
  static const String taskBrief =
      'Play each swara twice with steady bow strokes. Keep Adi Tala even '
      'before increasing tempo.';
  static const List<(String, String)> lessons = <(String, String)>[
    ('Lesson 6 · Janta Varisai introduction (Sample)', '4 Dec'),
    ('Lesson 5 · Holding the bow (Sample)', '27 Nov'),
  ];
  static const List<String> levels = <String>[
    'Foundation',
    'Elementary',
    'Intermediate',
    'Advanced',
  ];
  static const List<(String, String)> skills = <(String, String)>[
    ('Shruti (pitch)', 'Steady'),
    ('Tala (rhythm)', 'Growing'),
    ('Bowing', 'Steady'),
    ('Posture', 'Strong'),
    ('Listening', 'Growing'),
  ];
  static const List<(String, String)> notes = <(String, String)>[
    (
      '12 Dec',
      'Your Sarali Varisai is clean at slow speed. Next: medium speed with '
          'the metronome at 60. (Sample)',
    ),
    ('28 Nov', 'Remember to relax the bow hand. (Sample)'),
  ];
  static const String milestone = 'Completed Sarali Varisai · 5 Dec (Sample)';
}

String _course(StudentData d) =>
    d.enrollment.isEmpty ? 'Student Portal' : d.enrollment.first.$2;

Widget _eyebrow(BuildContext context, String text) => Text(
  text,
  style: SvType.label.copyWith(color: SvColors.of(context).gold700),
);

/// Stitch "Pending Academy Decision" notice.
class _Notice extends StatelessWidget {
  const _Notice(this.title, this.body);
  final String? title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return BpCard(
      sand: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(Icons.info_outline_rounded, color: c.gold700),
          const SizedBox(width: SvSpace.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (title case final String t)
                  Text(t, style: SvType.bodyBold.copyWith(color: c.primary)),
                Text(
                  body,
                  style: SvType.caption.copyWith(color: c.textSecondaryAa),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Stitch empty block: icon, title, one line.
class _Empty extends StatelessWidget {
  const _Empty(this.icon, this.title, this.body);
  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return BpCard(
      child: Column(
        children: <Widget>[
          SvIconTile(icon),
          const SizedBox(height: SvSpace.s8),
          Text(
            title,
            textAlign: TextAlign.center,
            style: SvType.bodyBold.copyWith(color: c.textPrimary),
          ),
          const SizedBox(height: SvSpace.s4),
          Text(
            body,
            textAlign: TextAlign.center,
            style: SvType.caption.copyWith(color: c.textSecondaryAa),
          ),
        ],
      ),
    );
  }
}

/// Stitch st-learning (empty) and st-learningactive (sample tasks).
class LearningTab extends StatefulWidget {
  const LearningTab({super.key});

  static const List<String> sections = <String>[
    'Practice Tasks',
    'Lessons',
    'Resources',
  ];

  @override
  State<LearningTab> createState() => _LearningTabState();
}

class _LearningTabState extends State<LearningTab> {
  int _section = 0;
  final Set<int> _done = <int>{};

  @override
  Widget build(BuildContext context) {
    final StudentData d = StudentScope.of(context).data;
    final (FamilyRepository, String)? real = realStudent(context);
    final MessagesRepository? messages = MessagesScope.of(context);
    final bool sample = d.history;
    return BpPage(
      title: sample ? 'Learning' : 'My Learning',
      back: false,
      gap: 16,
      children: <Widget>[
        _eyebrow(context, sample ? _course(d) : 'Student Portal · Learning'),
        if (!sample)
          const _Notice(
            'Pending Academy Decision 4 & 5',
            'Course lessons, batch materials, and guru assignments appear '
                'once student account access and teaching batches are '
                'published.',
          ),
        SvSegmented(
          options: LearningTab.sections,
          selected: _section,
          onChanged: (int i) => setState(() => _section = i),
        ),
        ...switch (_section) {
          0 => _tasks(context, sample),
          1 => _lessons(context, sample, d),
          _ => _resources(context),
        },
        if ((real, EventsScope.active) case (
          (_, final String id),
          final EventsRepository ev,
        ))
          SvNavRow(
            iconData: Icons.event_outlined,
            title: 'Events',
            subtitle: 'Recitals and workshops you are invited to',
            onTap: () =>
                bpOpen(context, StudentEvents(studentId: id, repository: ev)),
          ),
        if (real != null && messages != null)
          SvNavRow(
            iconData: Icons.forum_outlined,
            title: 'Ask your teacher',
            subtitle: 'A question about your lessons or practice',
            onTap: () => bpOpen(
              context,
              StudentQuestions(
                studentId: real.$2,
                family: real.$1,
                repository: messages,
              ),
            ),
          ),
      ],
    );
  }

  List<Widget> _tasks(BuildContext context, bool sample) {
    if (!sample) {
      return <Widget>[
        const _Empty(
          Icons.assignment_outlined,
          'No Assignments Yet',
          'No assignments shared by your guru yet. Practice tasks and audio '
              'feedback appear once classes begin.',
        ),
      ];
    }
    final SvColors c = SvColors.of(context);
    return <Widget>[
      for (final (int i, (String, String?, String, double?, String?) t)
          in StudentStitchSample.tasks.indexed)
        BpCard(
          onTap: () => _openTask(context, i),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      t.$1,
                      style: SvType.bodyBold.copyWith(color: c.textPrimary),
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: c.textSecondaryAa),
                ],
              ),
              const SizedBox(height: SvSpace.s8),
              Wrap(
                spacing: SvSpace.s8,
                runSpacing: SvSpace.s4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  SvChip(
                    label: _done.contains(i) ? 'Done' : t.$3,
                    tone: _done.contains(i) || t.$3 == 'Reviewed'
                        ? SvChipTone.positive
                        : t.$3 == 'New'
                        ? SvChipTone.brand
                        : SvChipTone.warning,
                  ),
                  if (t.$2 case final String due)
                    Text(
                      due,
                      style: SvType.caption.copyWith(color: c.textSecondaryAa),
                    ),
                ],
              ),
              if (t.$4 case final double p) ...<Widget>[
                const SizedBox(height: SvSpace.s8),
                LinearProgressIndicator(
                  value: p,
                  color: c.primary,
                  backgroundColor: c.divider,
                  semanticsLabel: '${(p * 100).round()}% done',
                ),
              ],
              if (t.$5 case final String note) ...<Widget>[
                const SizedBox(height: SvSpace.s8),
                Text(
                  note,
                  style: SvType.caption.copyWith(color: c.textSecondaryAa),
                ),
              ],
            ],
          ),
        ),
    ];
  }

  void _openTask(BuildContext context, int i) {
    final (String, String?, String, double?, String?) t =
        StudentStitchSample.tasks[i];
    final SvColors c = SvColors.of(context);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: c.surface,
      builder: (BuildContext sheet) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            SvSpace.s20,
            0,
            SvSpace.s20,
            SvSpace.s20,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'Task Detail',
                style: SvType.label.copyWith(color: c.gold700),
              ),
              const SizedBox(height: SvSpace.s4),
              Text(t.$1, style: SvType.h2.copyWith(color: c.primary)),
              const SizedBox(height: SvSpace.s4),
              Text(
                'Teacher: ${StudentStitchSample.teacher}',
                style: SvType.caption.copyWith(color: c.textSecondaryAa),
              ),
              const SizedBox(height: SvSpace.s12),
              Text(
                StudentStitchSample.taskBrief,
                style: SvType.body.copyWith(color: c.textPrimary),
              ),
              const SizedBox(height: SvSpace.s12),
              const _Notice(
                'Reference · 1:20 (Sample)',
                'Audio from ${StudentStitchSample.teacher}. Playback opens '
                    'when the academy sets up file storage.',
              ),
              const SizedBox(height: SvSpace.s16),
              SvPill(
                label: 'Log Practice',
                icon: Icons.graphic_eq_rounded,
                onPressed: () {
                  Navigator.of(sheet).pop();
                  StudentScope.of(context).selectTab(StudentShell.practice);
                },
              ),
              const SizedBox(height: SvSpace.s8),
              SvPill(
                label: _done.contains(i) ? 'Marked as Done' : 'Mark as Done',
                style: SvPillStyle.outlined,
                onPressed: _done.contains(i)
                    ? null
                    : () {
                        SvHaptics.success();
                        setState(() => _done.add(i));
                        Navigator.of(sheet).pop();
                      },
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _lessons(BuildContext context, bool sample, StudentData d) {
    if (!sample) {
      return <Widget>[
        _Empty(
          Icons.menu_book_outlined,
          d.enrollment.isEmpty
              ? 'Foundation'
              : '${d.enrollment.first.$2} — Track Preview',
          'No lessons published yet. Your guru\'s syllabus modules will '
          'unlock here after batch allocation.',
        ),
        SvNavRow(
          iconData: Icons.calendar_today_outlined,
          title: 'Check Class Schedule',
          onTap: () => bpOpen(context, const StudentAttendanceScreen()),
        ),
      ];
    }
    return <Widget>[
      for (final (String title, String date) in StudentStitchSample.lessons)
        SvNavRow(
          iconData: Icons.menu_book_outlined,
          title: title,
          subtitle: date,
          onTap: () => bpPending(
            context,
            'Lesson notes',
            'Lesson notes open when the academy publishes lesson content.',
          ),
        ),
    ];
  }

  List<Widget> _resources(BuildContext context) => <Widget>[
    SvSectionHeader(title: 'Practice Material'),
    for (final (String name, String file) in AcademyChannels.practiceSheets)
      SvNavRow(
        iconData: Icons.picture_as_pdf_outlined,
        title: name,
        subtitle: 'PDF · from the academy website',
        onTap: () => ExternalLinks.open(
          context,
          AcademyChannels.sheet(file),
          failure: "Couldn't open the PDF.",
        ),
      ),
    SvNavRow(
      iconData: Icons.graphic_eq_rounded,
      title: 'Open Practice Tools',
      subtitle: 'Tanpura Sa & Riyaaz timer',
      onTap: () => StudentScope.of(context).selectTab(StudentShell.practice),
    ),
    SvNavRow(
      iconData: Icons.smart_display_outlined,
      title: 'SaMaVeDa on YouTube',
      subtitle: '@saamavedamusicacademy',
      onTap: () => ExternalLinks.open(
        context,
        AcademyChannels.youTube,
        failure: "Couldn't open YouTube.",
      ),
    ),
  ];
}

/// Stitch st-growth (pillars pending) and st-growthnotes (sample notes).
class GrowthTab extends StatelessWidget {
  const GrowthTab({super.key});

  static const List<(IconData, String, String)> pillars =
      <(IconData, String, String)>[
        (Icons.tune_rounded, 'Shruti', 'Pitch accuracy & swara alignment'),
        (Icons.timer_outlined, 'Laya', 'Rhythm stability & tala cycles'),
        (
          Icons.piano_outlined,
          'Technique',
          'Posture, bowing & fingering craft',
        ),
        (Icons.auto_awesome_outlined, 'Expression', 'Bhava, gamaka & phrasing'),
      ];

  @override
  Widget build(BuildContext context) {
    final StudentData d = StudentScope.of(context).data;
    final (FamilyRepository, String)? real = realStudent(context);
    final SvColors c = SvColors.of(context);
    if (real != null) {
      return BpPage(
        title: 'Musical Growth',
        back: false,
        gap: 12,
        children: <Widget>[
          _eyebrow(context, _course(d)),
          Text(
            'Your teacher writes observations on each area in words. There '
            'are no marks or scores.',
            style: SvType.caption.copyWith(color: c.textSecondaryAa),
          ),
          ObservationsOf(
            repository: real.$1,
            studentId: real.$2,
            builder: (List<Observation> o) => GrowthAreas(observations: o),
          ),
        ],
      );
    }
    if (!d.history) {
      return BpPage(
        title: 'Musical Growth',
        back: false,
        gap: 12,
        children: <Widget>[
          _eyebrow(context, 'Student Portal · Growth'),
          const _Notice(
            null,
            'Learning records and guru milestone reviews appear once classes '
            'begin and student access is active (Academy Decision 4 & 5).',
          ),
          SvSectionHeader(title: 'Core Pillars'),
          for (final (IconData icon, String name, String what) in pillars)
            SvNavRow(
              iconData: icon,
              title: name,
              subtitle: '$what · Pending',
              onTap: () => bpPending(
                context,
                name,
                'No observations yet. Your teacher\'s written observations '
                'on $name will appear here.',
              ),
            ),
        ],
      );
    }
    return BpPage(
      title: 'Musical Growth',
      back: false,
      gap: 12,
      children: <Widget>[
        _eyebrow(context, '${_course(d)} · Term 2 (Sample)'),
        BpCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Where you are',
                      style: SvType.title.copyWith(color: c.primary),
                    ),
                  ),
                  Text(
                    'Step 3 of 5',
                    style: SvType.caption.copyWith(color: c.textSecondaryAa),
                  ),
                ],
              ),
              const SizedBox(height: SvSpace.s8),
              for (final (int i, String level)
                  in StudentStitchSample.levels.indexed)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: SvSpace.s4),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        i == 0
                            ? Icons.music_note_rounded
                            : Icons.radio_button_unchecked_rounded,
                        size: 20,
                        color: i == 0 ? c.primary : c.textSecondaryAa,
                      ),
                      const SizedBox(width: SvSpace.s8),
                      Flexible(
                        child: Text(
                          level,
                          style: (i == 0 ? SvType.bodyBold : SvType.body)
                              .copyWith(
                                color: i == 0 ? c.primary : c.textSecondaryAa,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        SvSectionHeader(title: 'Skills'),
        BpCard(
          child: Column(
            children: <Widget>[
              for (final (String skill, String level)
                  in StudentStitchSample.skills)
                SvInfoRow(label: skill, value: level),
            ],
          ),
        ),
        SvSectionHeader(title: 'Notes from your teacher'),
        for (final (String date, String note) in StudentStitchSample.notes)
          BpCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '${StudentStitchSample.teacher} · $date',
                  style: SvType.caption.copyWith(color: c.textSecondaryAa),
                ),
                const SizedBox(height: SvSpace.s4),
                Text(note, style: SvType.body.copyWith(color: c.textPrimary)),
                SvTextAction(
                  label: 'Practice this',
                  onPressed: () =>
                      StudentScope.of(context).selectTab(StudentShell.practice),
                ),
              ],
            ),
          ),
        SvSectionHeader(title: 'Recent milestones'),
        SvNavRow(
          iconData: Icons.star_outline_rounded,
          title: StudentStitchSample.milestone,
          onTap: () => bpOpen(context, const StudentCertificatesScreen()),
        ),
        SvTextAction(
          label: 'Certificates & Achievements',
          onPressed: () => bpOpen(context, const StudentCertificatesScreen()),
        ),
      ],
    );
  }
}

/// Stitch st-profile (access pending) and st-adultprofile (sample adult).
class MeTab extends StatelessWidget {
  const MeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final StudentData d = StudentScope.of(context).data;
    final SvColors c = SvColors.of(context);
    final bool sample = d.history;
    final String initials = d.name
        .split(' ')
        .where((String w) => w.isNotEmpty)
        .take(2)
        .map((String w) => w[0].toUpperCase())
        .join();
    return BpPage(
      title: sample ? 'Me' : 'Profile & Access',
      back: false,
      gap: 8,
      children: <Widget>[
        _eyebrow(context, 'Student Portal · Me'),
        BpCard(
          sand: true,
          child: Row(
            children: <Widget>[
              SvInitialsDisc(initials.isEmpty ? 'S' : initials),
              const SizedBox(width: SvSpace.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      d.name,
                      style: SvType.title.copyWith(color: c.primary),
                    ),
                    Text(
                      d.enrollment.isEmpty
                          ? 'Student Account'
                          : d.enrollment.map((e) => e.$2).join(' · '),
                      style: SvType.caption.copyWith(color: c.textSecondaryAa),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (sample) ...<Widget>[
          SvSectionHeader(
            title: 'My details',
            actionLabel: 'Edit details',
            onAction: () => openModule(context, BpModule.profile),
          ),
          const _Notice(
            'Adult learner (18+)',
            'You manage your own account and fees. No parent account is '
                'linked.',
          ),
        ],
        SvSectionHeader(title: 'Money'),
        SvNavRow(
          iconData: Icons.payments_outlined,
          title: 'Fees & Payments',
          subtitle: sample ? '₹ 3,000 due (Sample)' : null,
          onTap: () => sample
              ? bpOpen(context, const StudentFeesScreen())
              : bpFeesPending(context),
        ),
        SvNavRow(
          iconData: Icons.receipt_long_outlined,
          title: 'Payment History & Receipts',
          onTap: () => sample
              ? bpOpen(context, const StudentReceiptsScreen())
              : bpFeesPending(context),
        ),
        SvSectionHeader(title: sample ? 'Academy' : 'Account & Support'),
        SvNavRow(
          iconData: Icons.chat_outlined,
          title: 'Messages',
          onTap: () => bpOpen(context, const StudentMessagesScreen()),
        ),
        SvNavRow(
          iconData: Icons.workspace_premium_outlined,
          title: 'Certificates & Achievements',
          onTap: () => bpOpen(context, const StudentCertificatesScreen()),
        ),
        SvNavRow(
          iconData: Icons.calendar_today_outlined,
          title: 'Class Schedule & Attendance',
          subtitle: sample ? null : 'View timetable & attendance status',
          onTap: () => bpOpen(context, const StudentAttendanceScreen()),
        ),
        SvNavRow(
          iconData: Icons.notifications_outlined,
          title: 'Notifications',
          subtitle: sample ? null : 'Student alerts & class updates',
          onTap: () => bpOpen(context, const StudentNotificationsScreen()),
        ),
        SvNavRow(
          iconData: Icons.support_agent_outlined,
          title: 'Help & Support',
          subtitle: sample ? null : 'Student access & academy help',
          onTap: () => bpOpen(context, const StudentHelpScreen()),
        ),
        SvNavRow(
          iconData: Icons.settings_outlined,
          title: 'Settings',
          onTap: () => openModule(context, BpModule.settings),
        ),
        SvSectionHeader(title: 'Account'),
        SvNavRow(
          iconData: Icons.policy_outlined,
          title: 'Privacy & Terms',
          subtitle: sample ? null : 'Academy policies & data notice',
          onTap: () => bpOpen(context, const PrivacyTermsScreen()),
        ),
        const SizedBox(height: SvSpace.s8),
        SvPill(
          label: 'Sign out',
          icon: Icons.logout_rounded,
          style: SvPillStyle.outlined,
          onPressed: () => bpSignOut(context),
        ),
        const SizedBox(height: SvSpace.s8),
        Center(
          child: Text(
            'SaMaVeDa Music Academy · Student app',
            style: SvType.caption.copyWith(color: c.textSecondaryAa),
          ),
        ),
      ],
    );
  }
}
