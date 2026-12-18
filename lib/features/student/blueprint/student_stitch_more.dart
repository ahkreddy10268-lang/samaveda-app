import 'package:material_ui/material_ui.dart';

import '../../../core/content/academy_channels.dart';
import '../../../core/platform/external_links.dart';
import '../../../design_system/design_system.dart';
import '../../branches/presentation/branches_screen.dart' show callAcademy;
import '../../family/family_repository.dart';
import '../../messages/messages.dart';
import '../../messages/role_messages.dart';
import 'bp_kit.dart';
import 'bp_shell.dart';
import 'bp_tabs.dart' show realStudent;
import 'student_data.dart';

/// Gold eyebrow over a page title.
Widget _eyebrow(BuildContext context, String text) => Text(
  text,
  style: SvType.label.copyWith(color: SvColors.of(context).gold700),
);

/// Stitch empty block: icon tile, title, one line.
class StudentEmpty extends StatelessWidget {
  const StudentEmpty(this.icon, this.title, this.body, {super.key});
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

/// Stitch st-schedule (nothing published) and st-attendance (records).
class StudentAttendanceScreen extends StatelessWidget {
  const StudentAttendanceScreen({super.key});

  static const Map<String, String> _legend = <String, String>{
    'Present': 'Attended',
    'Late': 'Attended',
    'Absent': 'Missed',
    'Excused': 'Excused',
  };

  @override
  Widget build(BuildContext context) {
    final StudentData d = StudentScope.of(context).data;
    final SvColors c = SvColors.of(context);
    final AttendanceData? a = d.history ? d.attendance : null;
    if (a == null) {
      return BpPage(
        title: 'Class Schedule',
        gap: 16,
        children: <Widget>[
          _eyebrow(context, 'Student Portal · Schedule'),
          const StudentEmpty(
            Icons.calendar_today_outlined,
            'No Class Published Yet',
            'Your class timetable and attendance history activate once '
                'student access and teaching batches are published under '
                'Academy Decision 4 & 5.',
          ),
          SvSectionHeader(title: 'Attendance Summary'),
          const SvNavRow(
            iconData: Icons.event_available_outlined,
            title: 'Session Attendance',
            subtitle: 'No attendance records yet · Pending',
            onTap: null,
          ),
        ],
      );
    }
    final int attended = a.log
        .where((SessionRecord s) => _legend[s.status] == 'Attended')
        .length;
    return BpPage(
      title: 'Attendance',
      gap: 16,
      children: <Widget>[
        _eyebrow(context, 'Me'),
        BpCard(
          sand: true,
          child: Row(
            children: <Widget>[
              Text(
                '${a.rate}%',
                style: SvType.statNumber.copyWith(color: c.primary),
              ),
              const SizedBox(width: SvSpace.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'This term',
                      style: SvType.bodyBold.copyWith(color: c.textPrimary),
                    ),
                    Text(
                      '$attended of ${a.log.length} recent classes attended '
                      '(Sample)',
                      style: SvType.caption.copyWith(color: c.textSecondaryAa),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Wrap(
          spacing: SvSpace.s12,
          runSpacing: SvSpace.s4,
          children: <Widget>[
            for (final (String label, Color color) in <(String, Color)>[
              ('Attended', c.successAa),
              ('Missed', c.errorAa),
              ('Excused', c.gold700),
              ('Cancelled by academy', c.textSecondaryAa),
            ])
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(Icons.circle, size: 10, color: color),
                  const SizedBox(width: SvSpace.s4),
                  Flexible(
                    child: Text(
                      label,
                      style: SvType.caption.copyWith(color: c.textSecondaryAa),
                    ),
                  ),
                ],
              ),
          ],
        ),
        BpCard(child: _Month(a)),
        SvSectionHeader(title: 'Recent classes'),
        for (final SessionRecord s in a.log.take(5))
          SvNavRow(
            iconData: _legend[s.status] == 'Attended'
                ? Icons.check_circle_outline_rounded
                : Icons.cancel_outlined,
            title: '${s.day} ${s.month} · ${s.time}',
            subtitle: '${s.course} · ${_legend[s.status] ?? s.status}',
            onTap: null,
          ),
        BpCard(
          sand: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Absent for a reason? Let the office know in Messages.',
                style: SvType.body.copyWith(color: c.textPrimary),
              ),
              SvTextAction(
                label: 'Messages',
                onPressed: () => bpOpen(context, const StudentMessagesScreen()),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Month extends StatelessWidget {
  const _Month(this.a);
  final AttendanceData a;

  static const List<String> _letters = <String>[
    'M',
    'T',
    'W',
    'T',
    'F',
    'S',
    'S',
  ];

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final int lead = a.firstWeekday - 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          '${a.month} (Sample)',
          style: SvType.bodyBold.copyWith(color: c.primary),
        ),
        const SizedBox(height: SvSpace.s8),
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: <Widget>[
            for (final String l in _letters)
              Center(
                child: Text(
                  l,
                  style: SvType.caption.copyWith(color: c.textSecondaryAa),
                ),
              ),
            for (int i = 0; i < lead; i++) const SizedBox.shrink(),
            for (int day = 1; day <= a.today; day++)
              Semantics(
                label:
                    'Day $day${a.presentDays.contains(day)
                        ? ', attended'
                        : a.absentDays.contains(day)
                        ? ', missed'
                        : ''}',
                excludeSemantics: true,
                child: Center(
                  child: Container(
                    width: 30,
                    height: 30,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: a.presentDays.contains(day)
                          ? c.successAa
                          : a.absentDays.contains(day)
                          ? c.errorAa
                          : null,
                    ),
                    child: Text(
                      '$day',
                      style: SvType.caption.copyWith(
                        color:
                            a.presentDays.contains(day) ||
                                a.absentDays.contains(day)
                            ? c.white
                            : c.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Stitch st-notifications: empty until the account has notices.
class StudentNotificationsScreen extends StatelessWidget {
  const StudentNotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final StudentData d = StudentScope.of(context).data;
    final SvColors c = SvColors.of(context);
    return BpPage(
      title: 'Notifications',
      gap: 12,
      children: <Widget>[
        _eyebrow(context, 'Student Portal · Updates'),
        if (d.notifications.isEmpty)
          const StudentEmpty(
            Icons.notifications_none_rounded,
            'No Student Notifications Yet',
            'Class reminders, assignment alerts, and guru notes appear once '
                'your student account is enabled under Academy Decision 4.',
          )
        else
          for (final StudentNotification n in d.notifications)
            BpCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    n.title,
                    style: SvType.bodyBold.copyWith(color: c.textPrimary),
                  ),
                  Text(
                    n.time,
                    style: SvType.caption.copyWith(color: c.textSecondaryAa),
                  ),
                  const SizedBox(height: SvSpace.s4),
                  Text(
                    n.body,
                    style: SvType.caption.copyWith(color: c.textSecondaryAa),
                  ),
                ],
              ),
            ),
      ],
    );
  }
}

/// Stitch st-support, with the academy's official channels.
class StudentHelpScreen extends StatelessWidget {
  const StudentHelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return BpPage(
      title: 'Student Help',
      gap: 12,
      children: <Widget>[
        _eyebrow(context, 'Student Portal · Support'),
        BpCard(
          sand: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Need Help Accessing Classes?',
                style: SvType.title.copyWith(color: c.primary),
              ),
              const SizedBox(height: SvSpace.s4),
              Text(
                'Student accounts are governed by Academy Decision 4. Your '
                'parent or guardian can view active class updates in the '
                'Parent Portal while student login is pending.',
                style: SvType.caption.copyWith(color: c.textSecondaryAa),
              ),
            ],
          ),
        ),
        SvPill(
          label: 'Call Academy · ${AcademyChannels.phone}',
          icon: Icons.call_outlined,
          onPressed: () => callAcademy(context),
        ),
        SvNavRow(
          iconData: Icons.chat_outlined,
          title: 'WhatsApp the Academy',
          onTap: () => ExternalLinks.open(
            context,
            AcademyChannels.whatsApp(
              'Namaste SaMaVeDa Music Academy, I need help with my student '
              'account.',
            ),
            failure: "Couldn't open WhatsApp. Call ${AcademyChannels.phone}.",
          ),
        ),
        SvNavRow(
          iconData: Icons.mail_outline_rounded,
          title: 'Email the Academy',
          subtitle: AcademyChannels.email,
          onTap: () => ExternalLinks.open(
            context,
            AcademyChannels.mail,
            failure: 'Could not open your email app.',
          ),
        ),
        BpCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Academy Desk',
                style: SvType.bodyBold.copyWith(color: c.textPrimary),
              ),
              Text(
                'Support hours: Tuesday – Sunday, 9:00 AM – 7:00 PM IST',
                style: SvType.caption.copyWith(color: c.textSecondaryAa),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Stitch st-messages: academy notices and the student's questions.
class StudentMessagesScreen extends StatefulWidget {
  const StudentMessagesScreen({super.key});

  static const List<(String, String)> sampleNotices = <(String, String)>[
    (
      'Class moved: Sat 14 Dec now 5:00 PM',
      'Gachibowli office · today (Sample)',
    ),
    ('December fee received, awaiting check', 'Accounts · 2 days ago (Sample)'),
    ('Annual recital: save the date', 'SaMaVeDa · last week (Sample)'),
  ];

  @override
  State<StudentMessagesScreen> createState() => _StudentMessagesScreenState();
}

class _StudentMessagesScreenState extends State<StudentMessagesScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final StudentData d = StudentScope.of(context).data;
    final SvColors c = SvColors.of(context);
    final (FamilyRepository, String)? real = realStudent(context);
    final MessagesRepository? repo = MessagesScope.of(context);
    return BpPage(
      title: 'Messages',
      gap: 12,
      children: <Widget>[
        _eyebrow(context, 'Me'),
        SvSegmented(
          options: const <String>['From the Academy', 'My Questions'],
          selected: _tab,
          onChanged: (int i) => setState(() => _tab = i),
        ),
        if (_tab == 0)
          if (d.history)
            for (final (String title, String from)
                in StudentMessagesScreen.sampleNotices)
              SvNavRow(
                iconData: Icons.campaign_outlined,
                title: title,
                subtitle: from,
                onTap: null,
              )
          else
            const StudentEmpty(
              Icons.campaign_outlined,
              'No messages yet',
              'Notices from the academy about classes, fees and events '
                  'appear here.',
            )
        else if (real != null && repo != null)
          SvNavRow(
            iconData: Icons.forum_outlined,
            title: 'Ask the Office',
            subtitle: 'Your questions and the academy\'s replies',
            onTap: () => bpOpen(
              context,
              StudentQuestions(
                studentId: real.$2,
                family: real.$1,
                repository: repo,
              ),
            ),
          )
        else if (d.history) ...<Widget>[
          BpCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  'Gachibowli Office · Sample thread',
                  style: SvType.caption.copyWith(color: c.textSecondaryAa),
                ),
                const SizedBox(height: SvSpace.s8),
                const SvMessageBubble(
                  text: 'Can I shift my Saturday class to Sunday this month?',
                  meta: 'You',
                  fromMe: true,
                ),
                const SizedBox(height: SvSpace.s8),
                const SvMessageBubble(
                  text: "We'll check with your teacher and reply by tomorrow.",
                  meta: 'Gachibowli Office',
                  fromMe: false,
                ),
              ],
            ),
          ),
        ] else
          const StudentEmpty(
            Icons.forum_outlined,
            'No questions yet',
            'Ask the Gachibowli office about schedules, fees, or classes '
                'anytime.',
          ),
        BpCard(
          sand: true,
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'For urgent help call the academy.',
                  style: SvType.caption.copyWith(color: c.textPrimary),
                ),
              ),
              SvPill(
                label: 'Call',
                icon: Icons.call_outlined,
                expand: false,
                onPressed: () => callAcademy(context),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Stitch st-certificates: certificates, achievements, performances.
class StudentCertificatesScreen extends StatelessWidget {
  const StudentCertificatesScreen({super.key});

  static const List<(IconData, String, bool)> achievements =
      <(IconData, String, bool)>[
        (Icons.music_note_rounded, 'First Class', true),
        (Icons.local_fire_department_outlined, '7-Day Practice Streak', true),
        (Icons.star_outline_rounded, 'Sarali Varisai Complete', true),
        (Icons.timer_outlined, '100 Practice Minutes', true),
        (Icons.lock_outline_rounded, 'Performed at Recital', false),
      ];

  @override
  Widget build(BuildContext context) {
    final StudentData d = StudentScope.of(context).data;
    final SvColors c = SvColors.of(context);
    if (!d.history) {
      return BpPage(
        title: 'Certificates & Achievements',
        gap: 12,
        children: <Widget>[
          _eyebrow(context, 'Musical Growth'),
          const StudentEmpty(
            Icons.workspace_premium_outlined,
            'No certificates yet',
            'Your first certificate arrives when you complete a stage.',
          ),
        ],
      );
    }
    return BpPage(
      title: 'Certificates & Achievements',
      gap: 12,
      children: <Widget>[
        _eyebrow(context, 'Musical Growth'),
        SvSectionHeader(title: 'Certificates'),
        BpCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const SvIconTile(
                    Icons.workspace_premium_outlined,
                    gold: true,
                  ),
                  const SizedBox(width: SvSpace.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Violin Foundation · Stage 1 Completed',
                          style: SvType.bodyBold.copyWith(color: c.textPrimary),
                        ),
                        Text(
                          'Issued 20 Sep 2026 (Sample)',
                          style: SvType.caption.copyWith(
                            color: c.textSecondaryAa,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: SvSpace.s8),
              Text(
                'Viewing and downloading certificates opens when the academy '
                'issues them in the app.',
                style: SvType.caption.copyWith(color: c.textSecondaryAa),
              ),
            ],
          ),
        ),
        BpCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Violin Foundation · Stage 2',
                style: SvType.bodyBold.copyWith(color: c.textPrimary),
              ),
              Text(
                'In progress (Sample)',
                style: SvType.caption.copyWith(color: c.textSecondaryAa),
              ),
              const SizedBox(height: SvSpace.s8),
              LinearProgressIndicator(
                value: 0.6,
                color: c.primary,
                backgroundColor: c.divider,
                semanticsLabel: '60% done',
              ),
            ],
          ),
        ),
        SvSectionHeader(title: 'Achievements'),
        Wrap(
          spacing: SvSpace.s8,
          runSpacing: SvSpace.s8,
          children: <Widget>[
            for (final (_, String name, bool earned) in achievements)
              SvChip(
                label: earned ? name : '$name · Locked',
                tone: earned ? SvChipTone.brand : SvChipTone.neutral,
              ),
          ],
        ),
        SvSectionHeader(title: 'Performances'),
        const SvNavRow(
          iconData: Icons.graphic_eq_rounded,
          title: 'Annual Recital 2026 (Sample)',
          subtitle: 'Played Sarali Varisai · Gachibowli',
          onTap: null,
        ),
      ],
    );
  }
}

/// Stitch st-courseswitch: "Your courses" sheet (sample student has two).
Future<void> showCourseSwitcher(BuildContext context) {
  final SvColors c = SvColors.of(context);
  const List<(String, String, String, String)> courses =
      <(String, String, String, String)>[
        (
          'Violin',
          'Violin · Foundation (Sample)',
          'Gachibowli · In person · Sample Guru',
          'Next class: Today 5:30 PM',
        ),
        (
          'Keyboard',
          'Keyboard · Beginner (Sample)',
          'Kondapur · In person · Sample Teacher',
          'Next class: Sat 10:00 AM',
        ),
      ];
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    backgroundColor: c.surface,
    builder: (BuildContext sheet) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(
          SvSpace.s20,
          0,
          SvSpace.s20,
          SvSpace.s20,
        ),
        children: <Widget>[
          Text('Your courses', style: SvType.h2.copyWith(color: c.primary)),
          const SizedBox(height: SvSpace.s12),
          for (final (int i, (String, String, String, String) k)
              in courses.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: SvSpace.s8),
              child: BpCard(
                onTap: () => Navigator.of(sheet).pop(),
                borderColor: i == 0 ? c.primary : null,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      k.$2,
                      style: SvType.bodyBold.copyWith(color: c.textPrimary),
                    ),
                    Text(
                      k.$3,
                      style: SvType.caption.copyWith(color: c.textSecondaryAa),
                    ),
                    Text(
                      k.$4,
                      style: SvType.caption.copyWith(color: c.gold700),
                    ),
                  ],
                ),
              ),
            ),
          Text(
            'Practice, Learning and Growth follow the course you choose.',
            style: SvType.caption.copyWith(color: c.textSecondaryAa),
          ),
        ],
      ),
    ),
  );
}
