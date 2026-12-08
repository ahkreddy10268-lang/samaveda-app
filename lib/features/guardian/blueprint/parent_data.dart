// Public parameter names over private fields keep call sites readable.
// ignore_for_file: prefer_initializing_formals
import 'package:flutter/foundation.dart';

import '../../admin/data/academy_records.dart';
import '../../branches/data/branch_catalog.dart';
import '../../courses/data/course_catalog.dart';

/// Everything the Parent Experience screens display (Figma page "Parent
/// Experience - Product Blueprint", frame `12578:20014`; D80).
///
/// [ParentData.preview] carries the sample printed in those frames. It is
/// synthetic and shown only in debug preview builds: [synthetic] is false in
/// release, and [ParentSample] is only ever created by [preview], which is
/// referenced only behind the compile-time preview flag, so the sample
/// compiles out (same rule as Student and Teacher, D72/D79).
/// Corrections to the sample follow the academy's confirmed scope: Veena and
/// Mridangam read Violin and Keyboard (three courses only), the second child
/// follows the Family Switcher frame, and the name reads "SaMaVeDa".
///
/// Real accounts use [ParentData.forAccount]: only the children the academy
/// linked to this guardian (read under the server's guardian rules), with
/// their branch and courses. Classes, attendance, progress, practice,
/// messages, fees and certificates do not exist yet, so every module shows
/// the frames' own empty states.
@immutable
class ParentData {
  const ParentData._({
    required bool synthetic,
    required this.children,
    this.parentName,
    this.account,
    this.guardianId,
    ParentSample? sample,
  }) : _synthetic = synthetic,
       _sample = sample;

  final bool _synthetic;
  final ParentSample? _sample;

  /// True only for the debug preview sample.
  bool get synthetic => !kReleaseMode && _synthetic;

  /// Figma sample text; null for real accounts.
  ParentSample? get sample => synthetic ? _sample : null;

  /// Linked children, in the order the academy returned them.
  final List<ParentChild> children;

  /// First name for the greeting; null when the academy has not given one.
  final String? parentName;

  /// The signed-in identifier (phone number) shown in Settings.
  final String? account;

  /// The real guardian's id (fees and receipts are per family); null in preview.
  final String? guardianId;

  /// A real guardian: only their linked children. [guardianId] filters
  /// again on the client (the server rules already do) so a stray record
  /// can never show.
  factory ParentData.forAccount({
    required String guardianId,
    required List<StudentRecord> students,
    required List<GuardianLink> links,
    String? account,
  }) => ParentData._(
    synthetic: false,
    account: account,
    guardianId: guardianId,
    children: <ParentChild>[
      for (final StudentRecord s in students)
        if (s.guardianIds.contains(guardianId))
          ParentChild.fromRecord(
            s,
            links.where((GuardianLink l) => l.studentId == s.id).firstOrNull,
          ),
    ],
  );

  static const String _a = 'assets/teacher/';

  /// Figma "Parent Experience" sample (debug preview only).
  static const ParentData preview = ParentData._(
    synthetic: true,
    parentName: 'Testparent Four',
    account: 'parent.sharma@example.com',
    sample: ParentSample(),
    children: <ParentChild>[
      ParentChild(
        name: 'Testchild Five',
        firstName: 'Testchild Five',
        course: 'Carnatic Vocal — Foundation',
        level: 'Carnatic Vocal — Intermediate',
        branch: 'Gachibowli',
        batch: 'Batch B',
        slot: 'Saturday Morning',
        teacher: 'Your Vocal teacher',
        progress: 0.68,
        avatar: '${_a}preview_student_girl.jpg',
        relationship: 'Mother',
      ),
      ParentChild(
        name: 'Testchild Six',
        firstName: 'Testchild Six',
        course: 'Keyboard — Beginner',
        level: 'Keyboard — Beginner',
        branch: 'Kondapur',
        batch: 'Batch A',
        slot: 'Sunday Afternoon',
        teacher: 'Your Vocal teacher',
        progress: 0.24,
        avatar: '${_a}preview_student_boy.jpg',
        relationship: 'Mother',
      ),
    ],
  );
}

/// One linked child.
@immutable
class ParentChild {
  const ParentChild({
    required this.name,
    required this.firstName,
    required this.course,
    required this.branch,
    this.level,
    this.batch,
    this.slot,
    this.teacher,
    this.progress,
    this.avatar,
    this.relationship,
    this.consentVersion,
    this.record,
  });

  factory ParentChild.fromRecord(StudentRecord s, GuardianLink? link) {
    final List<String> courses = <String>[
      for (final String c in s.courseIds) ?CourseCatalog.byId(c)?.name,
    ];
    final String r = link?.relationship ?? '';
    return ParentChild(
      name: s.fullName,
      firstName: s.firstName,
      course: courses.isEmpty ? 'Course not set' : courses.join(', '),
      branch: BranchCatalog.byId(s.branchId)?.name ?? 'Branch not set',
      relationship: link == null
          ? null
          : r.isEmpty
          ? 'Guardian'
          : '${r[0].toUpperCase()}${r.substring(1)}',
      consentVersion: link?.consentVersion,
      record: s,
    );
  }

  final String name;
  final String firstName;

  /// "Carnatic Vocal — Foundation" in the sample; course names for real.
  final String course;
  final String? level;
  final String branch;
  final String? batch;
  final String? slot;
  final String? teacher;
  final double? progress;
  final String? avatar;

  /// Null when no guardian link was returned for this child.
  final String? relationship;
  final String? consentVersion;

  /// The academy record (real accounts only).
  final StudentRecord? record;
}

/// A titled row with a time or status: activity, conversations,
/// notifications, classes.
typedef PpItem = ({String title, String body, String meta});

/// Figma sample text for every Parent module. Only [ParentData.preview]
/// creates one.
class ParentSample {
  const ParentSample();

  // ----------------------------------------------------------- Dashboard
  final String todayClass = 'Vocal Intermediate Group B';
  final String todayTime = '5:00 PM (In 45m)';
  final String todayMeta = '60 min • Online • Live';
  final String attendance = '94%';
  final String streak = '5 Days';
  final List<PpItem> actions = const <PpItem>[
    (
      title: 'Fee Due - Aug 15',
      body: 'Quarterly tuition ₹12,500 pending',
      meta: 'High Priority',
    ),
    (
      title: 'Homework Pending',
      body: 'Raag Yaman notation practice due tomorrow',
      meta: 'Due Tomorrow',
    ),
    (
      title: 'PTM Scheduled',
      body: 'Parent-Teacher Meeting on Aug 20, 4:00 PM',
      meta: 'Aug 20, 4:00 PM',
    ),
  ];
  final List<String> actionDetails = const <String>[
    'Quarterly tuition of ₹12,500 is due on August 15. Pay online or at the '
        'academy office to avoid late charges.',
    'Raag Yaman notation practice assigned by your Vocal teacher. Practice the '
        'aaroh-avroh and submit recording.',
    "Parent-Teacher Meeting scheduled with your Vocal teacher. Review Testchild Five's "
        'progress and upcoming assessments.',
  ];
  final List<PpItem> activity = const <PpItem>[
    (title: 'Attended Vocal Class', body: 'done', meta: '2h ago'),
    (title: 'Completed 30min Riyaz', body: 'riyaz', meta: '5h ago'),
    (title: 'Teacher rated: Excellent', body: 'star', meta: 'Yesterday'),
    (title: 'Certificate: Raag Bhairav', body: 'cert', meta: '2 days ago'),
  ];
  final List<(String, String, String, String)> upcoming =
      const <(String, String, String, String)>[
        ('20', 'AUG', 'Parent-Teacher Meeting', 'With your Vocal teacher • 4:00 PM'),
        ('25', 'AUG', 'Summer Sabha', 'Annual Recital • Auditorium B'),
      ];
  final String insight =
      "Testchild Five's attendance improved by 12% this month. Consistent Riyaz is "
      'building strong foundations!';
  final List<(String, String)> classDetail = const <(String, String)>[
    ('Time', '5:00 PM — 6:00 PM'),
    ('Duration', '60 minutes'),
    ('Mode', 'Online — Live'),
    ('Teacher', 'Your Vocal teacher'),
    ('Batch', 'Group B — Intermediate'),
    ('Room', 'Virtual Classroom 3'),
  ];

  // ------------------------------------------------------- Child profile
  final String studentId = 'SVA-2024-0847';
  final List<(String, String)> enrollment = const <(String, String)>[
    ('Course', 'Carnatic Vocal Foundation'),
    ('Current Level', 'Intermediate — Month 8'),
    ('Branch', 'Gachibowli Academy'),
    ('Teacher', 'Your Vocal teacher'),
    ('Current Batch', 'Saturday Morning — Batch A'),
    ('Joining Date', '12 March 2024'),
    ('Enrollment Status', 'Active — Enrolled'),
  ];
  final List<(String, String)> academic = const <(String, String)>[
    ('Current Module', 'Geethams & Swarajatis'),
    ('Completed Lessons', '24 of 36'),
    ('Remaining Lessons', '12'),
  ];
  final List<(String, String)> academicNext = const <(String, String)>[
    ('Next Assessment', 'Level Test — 15 Jan 2025'),
    ('Expected Completion', 'March 2025'),
  ];
  final List<String> goals = const <String>[
    'Master Shankarabharanam Aarohana',
    'Practice Sarali Varisai at 3 speeds',
    'Consistent daily 20 mins Riyaz',
    'Weekly Focus: Tala patterns in Adi',
    'Practice Target: 140 mins/week',
  ];
  final String teacherName = 'Your Vocal teacher';
  final String teacherShort = 'Your Vocal teacher';
  final String teacherRole = 'Carnatic Vocal Teacher · 12 Years Experience';
  final String teacherAvatar = 'assets/teacher/preview_guru.jpg';
  final List<(String, String)> teacherDetails = const <(String, String)>[
    ('Experience', '12 Years'),
    ('Specialization', 'Carnatic Vocal'),
    ('Branch', 'Gachibowli Academy'),
    ('Designation', 'Senior Teacher'),
    ('Students Taught', '200+'),
  ];
  final String guruRemark =
      'Showing excellent grasp of Shankarabharanam. Needs more focus on tala '
      'variations and consistent rhythm alignment.';
  final List<(String, String)> branchInfo = const <(String, String)>[
    ('Branch', 'Gachibowli Academy'),
    ('Address', 'Plot 44, Telecom Nagar'),
    ('Class Days', 'Saturday & Sunday'),
    ('Class Timing', '9:00 AM — 10:30 AM'),
    ('Classroom Mode', 'In-Person + Live Online'),
  ];
  final List<(String, String)> milestones = const <(String, String)>[
    ('UPCOMING MILESTONE', 'Foundation Certificate — 2 months away'),
    ('NEXT ASSESSMENT', 'Level Test — January 15, 2025'),
    ('PERFORMANCE OPPORTUNITY', 'Winter Recital — December 2024'),
    ('PRACTICE GOAL', '30-day streak — 18 days completed'),
  ];

  // ---------------------------------------------------- Learning progress
  final String courseTitle = 'Carnatic Vocal Foundation';
  final List<(String, String)> progressStats = const <(String, String)>[
    ('12', 'Lessons Remaining'),
    ('Module 5', 'Current Module'),
    ('78%', 'Practice Completion'),
    ('+8% ↑', 'Weekly Improvement'),
  ];
  final List<(String, double)> skills = const <(String, double)>[
    ('Swaras (Pitch Precision)', 0.85),
    ('Ragas (Melodic Structure)', 0.70),
    ('Tala (Rhythmic Control)', 0.60),
    ('Expression (Bhava)', 0.75),
    ('Theory (Sastra)', 0.68),
  ];
  final List<bool> week = const <bool>[
    true,
    true,
    false,
    true,
    true,
    true,
    false,
  ];
  final List<PpItem> timeline = const <PpItem>[
    (
      title: 'Lesson Completed',
      body: 'Shankarabharanam Arohanam — Lesson 24',
      meta: '2 days ago',
    ),
    (
      title: 'New Module Started',
      body: 'Module 5 — Advanced Raga Exploration',
      meta: '1 week ago',
    ),
    (
      title: 'Teacher Evaluation',
      body: 'Monthly assessment — Rated Excellent',
      meta: '1 week ago',
    ),
    (
      title: 'Practice Goal Achieved',
      body: '30-min daily riyaz for 7 days',
      meta: '2 weeks ago',
    ),
    (
      title: 'Assessment Completed',
      body: 'Mid-term theory exam — Score: 88%',
      meta: '3 weeks ago',
    ),
  ];
  final List<String> strengths = const <String>[
    'Excellent grasp of Shankarabharanam raga structure',
    'Strong vocal clarity in upper octave swaras',
    'Consistent practice routine maintained',
  ];
  final List<String> improvements = const <String>[
    'Tala variations need more structured practice',
    'Rhythm alignment in complex patterns',
    'Confidence during transitions between ragas',
  ];
  final List<String> suggestions = const <String>[
    'Focus on Arohanam patterns for 15 mins daily',
    'Listen to Shankarabharanam recordings before bed',
    'Practice tala with metronome at 60 BPM',
  ];
  final List<double> weeklyMinutes = const <double>[
    0.45,
    0.7,
    0.05,
    0.95,
    0.3,
    0.6,
    0.45,
  ];
  final List<(String, String)> monthly = const <(String, String)>[
    ('ATTENDANCE RATE', '94%'),
    ('LESSONS COMPLETED', '4'),
    ('PRACTICE HOURS', '18h'),
    ('TEACHER REMARK', 'Excellent'),
  ];
  final List<PpItem> achievements = const <PpItem>[
    (
      title: 'Foundation Level 1 Certified',
      body: 'Completed all 12 beginner lessons',
      meta: 'Jul 2024',
    ),
    (
      title: 'Raga Explorer Badge',
      body: 'Learned 5 different ragas',
      meta: 'Jun 2024',
    ),
    (
      title: '30-Day Riyaz Streak',
      body: 'Practiced consistently for 30 days',
      meta: 'May 2024',
    ),
  ];
  final List<(String, String)> upcomingAchievements = const <(String, String)>[
    ('Module 5 Completion', '75% complete — 1 lesson remaining'),
    ('Intermediate Certification', '68% complete — Estimated Dec 2024'),
  ];

  // ------------------------------------------------------------ Practice
  final List<(String, String, String, String)> assignments =
      const <(String, String, String, String)>[
        ('26', 'Mayamalavagowla Arohanam', 'High', 'Due Jul 26 • 15 min'),
        ('28', 'Tala Exercise - Adi Tala', 'Medium', 'Due Jul 28 • 20 min'),
      ];
  final List<(String, String, String, double)> practiceGoals =
      const <(String, String, String, double)>[
        ('DAILY GOAL', '30 min', '20 min done', 0.67),
        ('WEEKLY GOAL', '3.5 hrs', '2.1 hrs done', 0.60),
        ('MONTHLY GOAL', '15 hrs', '8.5 hrs done', 0.57),
      ];
  final List<(String, String)> practiceStats = const <(String, String)>[
    ('Total Practice Time', '48 hrs'),
    ('Current Streak', '12 days'),
    ('Longest Streak', '21 days'),
    ('Consistency Score', '78%'),
  ];
  final List<(String, String)> tips = const <(String, String)>[
    ('Create a quiet space', 'Keep riyaz distraction-free.'),
    ('Practice same time daily', 'Reinforces lessons automatically.'),
    ('Listen to recordings', 'Builds solid muscle memory.'),
    ('Praise effort, not art', 'Builds pure resilience.'),
  ];
  final List<(String, String)> help = const <(String, String)>[
    (
      'Before Class Preparation',
      'Ensure your child completes vocal warm-ups and joins the live room 5 '
          'minutes early.',
    ),
    (
      'After Class Follow-up',
      "Review the teacher's remarks together and plan practice slots for the "
          'upcoming week.',
    ),
    (
      'During Practice Sessions',
      'Keep rhythm with a physical Shruti box or Tanpura app to establish '
          'correct pitch.',
    ),
  ];
  final List<(String, String)> listening = const <(String, String)>[
    ('Sri Ganapathi — raga Saurashtram', 'Duration • 6m 12s'),
    ('Vatapi Ganapatim — raga Hamsadhvani', 'Duration • 8m 45s'),
    ('Sarali Varisai drills 1 to 14', 'Duration • 15m 00s'),
  ];

  // ---------------------------------------------------------- Attendance
  final List<(String, String, String)> attendanceStats =
      const <(String, String, String)>[
        ('Present', '15', 'days'),
        ('Absent', '1', 'day'),
        ('Leave', '2', 'approved'),
        ('Late', '0', 'this month'),
        ('Streak', '14', 'consecutive'),
        ('Year Avg', '92%', 'overall'),
      ];

  /// October 2024 from Monday 30 Sep, as the frame colours it: p present,
  /// a absent, l leave, t gold ring, o outlined, '' previous month.
  final List<String> october = const <String>[
    '', 'p', 'p', 'p', 't', 'p', 'p', //
    'p', 'p', 'o', 'p', 'p', 'p', 'p', //
    'p', 'p', 'p', 'p', 'a', 'p', 'p', //
    'p', 'p', 'p', 'l', 'p', 'p', 'p', //
    'p', 'p', 'p', 'p', //
  ];
  final List<(String, String, bool)> recentClasses =
      const <(String, String, bool)>[
        ('Oct 13 - Saturday 10:00 AM', 'Your Vocal teacher', true),
        ('Oct 12 - Friday 4:30 PM', 'Your Vocal teacher', true),
        ('Oct 11 - Thursday 4:30 PM', 'Your Vocal teacher', true),
        ('Oct 6 - Saturday 10:00 AM', 'Your Vocal teacher', true),
        ('Oct 5 - Friday 4:30 PM', 'Your Vocal teacher', false),
      ];
  final List<(String, double)> trends = const <(String, double)>[
    ('Jul', 0.88),
    ('Aug', 0.92),
    ('Sep', 0.90),
    ('Oct', 0.94),
    ('Nov', 0),
    ('Dec', 0),
  ];
  final List<(String, String, String)> leaves =
      const <(String, String, String)>[
        ('Oct 18', 'Medical - Doctor appointment', 'Approved'),
        ('Sep 5', 'Family Event', 'Approved'),
        ('Aug 22', 'Travel', 'Pending'),
      ];
  final List<(String, String)> attendanceInsights = const <(String, String)>[
    (
      'Excellent Streak',
      '14 consecutive classes attended without a single absence. '
          'Outstanding commitment!',
    ),
    (
      'Saturday Champion',
      '100% attendance on Saturday morning classes since July. Weekend '
          'consistency is strong.',
    ),
    (
      'Practice Correlation',
      'Attendance rate directly correlates with +17% improvement in swara '
          'accuracy this quarter.',
    ),
    (
      'Teacher Observation',
      '"Testchild Five\'s regular attendance has allowed for continuous skill '
          'progression. Recommending advanced track." - your Vocal teacher',
    ),
  ];

  // -------------------------------------------------------------- Events
  final List<(String, String, String, String)> eventSchedule =
      const <(String, String, String, String)>[
        (
          'NOV',
          '12',
          'Diwali Music Celebration',
          'Batch Presentation • 6:00 PM',
        ),
        (
          'NOV',
          '20',
          'Parent-Teacher Meeting',
          'Individual Slot Reviews • Virtual',
        ),
      ];
  final List<(String, String, String, String, String)> registered =
      const <(String, String, String, String, String)>[
        (
          'DEC',
          '15',
          'Annual SaMaVeDa Sabha',
          'Chowdiah Memorial Hall • 5 PM',
          'Confirmed',
        ),
        (
          'DEC',
          '22',
          'Winter Recital',
          'Academy Auditorium • 4 PM',
          'Registered',
        ),
      ];
  final List<(String, String, String, String, String)> workshops =
      const <(String, String, String, String, String)>[
        (
          'WORKSHOP',
          'Raga Exploration: Shankarabharanam',
          'Guest teacher: Sri Vidyashankar',
          'Dec 8 • 10:00 AM — 1:00 PM',
          '12 seats left',
        ),
        (
          'MASTERCLASS',
          'Tala Mastery Masterclass',
          'Vidwan K. Raghunath',
          'Jan 5 • 11:00 AM — 2:00 PM',
          '8 seats left',
        ),
      ];
  final List<(String, String, String, String, String)> pastEvents =
      const <(String, String, String, String, String)>[
        (
          'OCT',
          '26',
          'Navaratri Music Festival',
          'Academy Campus • Attended',
          'Certificate',
        ),
        (
          'SEP',
          '14',
          'Guru Purnima Sabha',
          'Virtual Event • Attended',
          'Photos',
        ),
      ];

  // ------------------------------------------------------- Communication
  final List<PpItem> conversations = const <PpItem>[
    (
      title: 'Your Vocal teacher',
      body:
          'Great progress on Raga Yaman today! Please practice the arohi '
          'pattern...',
      meta: '2h ago',
    ),
    (
      title: 'Academy Office',
      body:
          'Fee receipt for October has been generated. Please download '
          'from...',
      meta: '5h ago',
    ),
    (
      title: 'Your Vocal teacher',
      body:
          'Monthly progress report for September is ready. Testchild Five has '
          'shown...',
      meta: 'Yesterday',
    ),
    (
      title: 'SaMaVeDa Music Academy',
      body:
          'Reminder: Winter Recital registration closes on Nov 15. Reserve '
          'your...',
      meta: '2 days ago',
    ),
    (
      title: 'Your Vocal teacher',
      body:
          'Please ensure Testchild Five completes the Raga identification exercise '
          'before...',
      meta: '3 days ago',
    ),
  ];
  final List<(String, String, bool)> announcements =
      const <(String, String, bool)>[
        (
          'Special Raga Masterclass This Saturday',
          'A special workshop on the ragas related to Shankarabharanam.',
          false,
        ),
        (
          'Winter Recital Schedule Released',
          'Check slots for the Dec 15 performances.',
          false,
        ),
        (
          'Holiday Notice: Diwali Break Oct 28 - Nov 2',
          'Academy will remain closed. Online classes resume Nov 4.',
          true,
        ),
        (
          'New Beginner Batch Starting January',
          'Registrations open for January 2025 foundation course.',
          false,
        ),
        (
          'Monthly Fee Payment Reminder',
          'October fees due by Oct 25. Late fee of Rs 200 applies after.',
          false,
        ),
      ];

  /// Message Detail: text, sent by the parent, time.
  final List<(String, bool, String)> thread = const <(String, bool, String)>[
    (
      'Great progress on Raga Yaman today! Please practice the arohi pattern '
          'at least 3 times before our next session. Focus especially on the '
          'Ni-Sa transition - your intonation was excellent but the speed '
          'needs work.',
      false,
      '2:30 PM',
    ),
    (
      "Thank you! Testchild Five really enjoyed today's session. She will "
          'practice the arohi pattern. Should she also continue with the '
          'alaap exercises?',
      true,
      '2:45 PM - Read',
    ),
    (
      "Yes, absolutely! The alaap exercises are essential. I'd also recommend "
          "she listens to the recording I've attached - it demonstrates the "
          "exact bhav we're working on.",
      false,
      '3:10 PM',
    ),
  ];

  // ------------------------------------------------------- Notifications
  /// Category, title, body, time, section.
  final List<(String, String, String, String, String)> notifications =
      const <(String, String, String, String, String)>[
        (
          'Alerts',
          'Attendance Alert',
          'Testchild Five was marked absent for Oct 15 Vocal class. Contact teacher '
              'if this is incorrect.',
          '2 hours ago',
          'TODAY',
        ),
        (
          'Messages',
          'New Message from your Vocal teacher',
          'Great progress on Raga Yaman today! Please practice the arohanam '
              'pattern at least 3 times.',
          '3 hours ago',
          'TODAY',
        ),
        (
          'Practice',
          'Practice Reminder',
          "Daily vocal practice session starts in 30 minutes. Today's focus: "
              'Shankarabharanam varnam.',
          '5 hours ago',
          'TODAY',
        ),
        (
          'Fees',
          'Fee Payment Due',
          'Term 2 fees of ₹12,500 due by Oct 25. Pay now to avoid late fees.',
          '6 hours ago',
          'TODAY',
        ),
        (
          'Events',
          'Event Reminder',
          'Winter Recital rehearsal this Saturday at 3 PM. Confirm '
              'attendance.',
          'Yesterday, 4:30 PM',
          'YESTERDAY',
        ),
        (
          'Alerts',
          'Certificate Issued',
          'Foundation Level 1 certificate is ready for download. View and '
              'share.',
          'Yesterday, 2:15 PM',
          'YESTERDAY',
        ),
        (
          'Alerts',
          'Assessment Results',
          'Module 4 assessment results published. Testchild Five scored 87/100 in '
              'Raga identification.',
          'Yesterday, 11:00 AM',
          'YESTERDAY',
        ),
        (
          'Events',
          'Workshop Registration',
          'Advanced Raga Masterclass registration confirmed. Oct 19, 3-5 PM '
              'via Zoom.',
          'Oct 12, 9:00 AM',
          'EARLIER THIS WEEK',
        ),
        (
          'Alerts',
          'Support Ticket Update',
          'Your ticket #2847 regarding schedule change has been resolved. '
              'Please review.',
          'Oct 11, 3:45 PM',
          'EARLIER THIS WEEK',
        ),
        (
          'Alerts',
          'Progress Milestone',
          'Testchild Five reached Intermediate Level 2 in vocal training. View '
              'achievement details.',
          'Oct 10, 10:00 AM',
          'EARLIER THIS WEEK',
        ),
      ];
  final List<(String, String)> alertDetail = const <(String, String)>[
    ('Student', 'Testchild Five'),
    ('Class', 'Vocal - Intermediate'),
    ('Teacher', 'Your Vocal teacher'),
    ('Date', 'October 15, 2024'),
    ('Time', '3:00 PM - 4:30 PM'),
    ('Status', 'Absent (Unexcused)'),
  ];

  // ---------------------------------------------------------------- Fees
  final List<(String, String)> feeTotals = const <(String, String)>[
    ('₹50,000', 'Annual Fee'),
    ('₹27,500', 'Paid'),
    ('₹22,500', 'Remaining'),
  ];
  final List<(String, String)> receipts = const <(String, String)>[
    ('Q1 Fee (Apr - Jun)', 'Apr 5, 2024 • ₹12,500'),
    ('Registration Fee', 'Jan 10, 2024 • ₹2,500'),
    ('Exam Fee — Level 1', 'Mar 1, 2024 • ₹1,500'),
    ('Workshop: Raag Intensive', 'Feb 15, 2024 • ₹3,000'),
  ];

  // -------------------------------------------------------- Certificates
  final List<(String, String, String)> certificates =
      const <(String, String, String)>[
        (
          'COURSE COMPLETION',
          'October 12, 2024',
          'Carnatic Vocal Foundation — Level 1',
        ),
        ('WORKSHOP CERTIFICATE', 'August 24, 2024', 'Raga Intensive Workshop'),
        (
          'COMPETITION AWARD',
          'May 18, 2024',
          '2nd Place — Inter-Branch Competition',
        ),
      ];
  final List<(String, String)> journey = const <(String, String)>[
    ('Enrolled in Foundation Course', 'Jan 15, 2024'),
    ('First Riyaz Streak Milestone', 'Feb 20, 2024'),
    ('Completed Level 1 Midterm', 'Jun 10, 2024'),
    ('Workshop Participation', 'Aug 24, 2024'),
    ('Carnatic Vocal Level 1 Completed', 'Oct 12, 2024'),
    ('Level 2 Advanced Commenced', 'Nov 01, 2024'),
  ];

  // ------------------------------------------------------------- Support
  final List<(String, String, String)> contacts =
      const <(String, String, String)>[
        ('Call Academy', 'Talk directly to administration', '+91 94120 12044'),
        (
          'WhatsApp Support',
          'Drop a message for support agents',
          '+91 94120 12055',
        ),
        (
          'Email Desk',
          'Official parent query desk email',
          'parent.desk@samaveda.org',
        ),
      ];
  final String branchLine =
      'Plot 44, Telecom Nagar, Hyderabad • Open 9:00 AM - 8:00 PM';
  final List<(String, String, String)> tickets =
      const <(String, String, String)>[
        (
          '#TKT-1024 Fee payment not reflected',
          'In Progress',
          'Jul 22 • Medium',
        ),
        ('#TKT-1019 Certificate download issue', 'Resolved', 'Jul 18 • Low'),
      ];

  // ------------------------------------------------------------ Search
  final List<String> recentSearches = const <String>[
    'Attendance records November',
    'Riyaz daily targets setup',
    'Your Vocal teacher feedback reviews',
    'Gachibowli branch schedules',
  ];
}
