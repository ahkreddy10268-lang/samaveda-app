import 'package:flutter/foundation.dart';

/// Which Student experience the data describes (D70).
enum StudentExperience {
  /// A real account: only what the account actually has.
  real,

  /// Debug preview: newly admitted, no history yet.
  fresh,

  /// Debug preview: several months of synthetic history (blueprint sample).
  established,
}

/// Everything the Student blueprint screens display (D64, D65).
///
/// [StudentData.preview] carries the sample values printed in Figma
/// "AcademyOS — Student Experience v1.0 • Product Blueprint". It is
/// synthetic and used only in debug preview builds (owner decision,
/// 2026-11-27). Real builds use [StudentData.forAccount], which holds only
/// what the account actually has; every other section renders the
/// blueprint's own empty state.
@immutable
class StudentData {
  const StudentData({
    required bool synthetic,
    this.experience = StudentExperience.real,
    this.welcome,
    required this.name,
    this.studentId,
    this.status,
    this.avatarHome,
    this.avatarProfile,
    this.profile = const <ProfileField>[],
    this.father,
    this.mother,
    this.stats = const <Stat>[],
    this.enrollment = const <(String, String)>[],
    this.services = const <(String, String)>[],
    this.notifications = const <StudentNotification>[],
    this.attendance,
  }) : _synthetic = synthetic; // ignore: prefer_initializing_formals

  final bool _synthetic;

  /// True only for the debug preview sample data. Constant false in release
  /// builds, so the compiler can drop every sample branch (D72).
  bool get synthetic => !kReleaseMode && _synthetic;

  final StudentExperience experience;

  /// Whether the student has learning history (attendance, certificates,
  /// achievements, downloads, tickets, feedback). Only the established
  /// preview has it until real records exist.
  bool get history =>
      !kReleaseMode && experience == StudentExperience.established;

  /// First-days note shown on Home (Fresh preview only).
  final String? welcome;

  final String name;
  final String? studentId;
  final String? status;
  final String? avatarHome;
  final String? avatarProfile;
  final List<ProfileField> profile;
  final String? father;
  final String? mother;
  final List<Stat> stats;
  final List<(String, String)> enrollment;

  /// Quick Services subtitles: Attendance, Fee Status, Certificates, Support.
  final List<(String, String)> services;
  final List<StudentNotification> notifications;
  final AttendanceData? attendance;

  /// A real account: only its label is known until student records exist.
  factory StudentData.forAccount(String? label) => StudentData(
    synthetic: false,
    name: label ?? 'Student',
    services: const <(String, String)>[
      ('Attendance', 'No records yet'),
      ('Fee Status', 'Ask your branch'),
      ('Certificates', 'None yet'),
      ('Support', 'Contact Academy'),
    ],
  );

  /// Debug preview of a newly admitted student (D70): enrolled, no history.
  static const StudentData fresh = StudentData(
    synthetic: true,
    experience: StudentExperience.fresh,
    name: 'Fresh Student',
    studentId: 'SAM-PREVIEW-NEW',
    status: 'NEW STUDENT',
    welcome:
        'Welcome to SaMaVeDa! Your classes, attendance and Musical Growth '
        'observations will appear here as your teacher and the academy add '
        'them. Start with This week below.',
    stats: <Stat>[
      Stat('—', 'Attendance', 'No classes yet'),
      Stat('—', 'Streak', 'Not started'),
      Stat('0', 'Lessons', 'Just beginning'),
      Stat('0', 'Certificates', 'None yet'),
    ],
    enrollment: <(String, String)>[
      ('Course', 'Carnatic Vocal'),
      ('Batch', 'Foundation A'),
      ('Teacher', 'Awaiting assignment'),
      ('Branch', 'Gachibowli'),
    ],
    services: <(String, String)>[
      ('Attendance', 'No records yet'),
      ('Fee Status', 'View fee status'),
      ('Certificates', 'None yet'),
      ('Support', 'Contact Academy'),
    ],
  );

  /// Debug preview of an established student: the blueprint sample.
  static const StudentData established = preview;

  static const StudentData preview = StudentData(
    synthetic: true,
    experience: StudentExperience.established,
    name: 'Testchild Five',
    studentId: 'SAM-2024-0142',
    status: 'ACTIVE STUDENT',
    avatarHome: 'assets/student/preview_avatar_home.jpg',
    avatarProfile: 'assets/student/preview_avatar_profile.jpg',
    profile: <ProfileField>[
      ProfileField('Name', 'Testchild Five', ProfileIcon.user),
      ProfileField('Date of Birth', 'March 15, 2012', ProfileIcon.calendar),
      ProfileField('Gender', 'Female', ProfileIcon.user),
      ProfileField('Phone', '+91 98000 00105', ProfileIcon.phone),
      ProfileField('Email', 'testchild5@samaveda.test', ProfileIcon.mail),
      ProfileField(
        'Emergency Contact (Parent)',
        'Testparent Five (+91 98000 00106)',
        ProfileIcon.phone,
      ),
      ProfileField(
        'Address',
        'Flat 302, Serene Heights, Gachibowli, Hyderabad',
        ProfileIcon.mapPin,
      ),
    ],
    father: 'Testparent Five',
    mother: 'Testparent Four',
    stats: <Stat>[
      Stat('92%', 'Attendance', 'Excellent'),
      Stat('7 Days', 'Streak', 'Active'),
      Stat('20', 'Lessons', 'Completed'),
      Stat('1', 'Certificates', 'Verified'),
    ],
    enrollment: <(String, String)>[
      ('Course', 'Carnatic Vocal'),
      ('Batch', 'Foundation A'),
      ('Teacher', 'Your Vocal teacher'),
      ('Branch', 'Gachibowli'),
    ],
    services: <(String, String)>[
      ('Attendance', '92% Attendance'),
      ('Fee Status', 'All Paid'),
      ('Certificates', '1 Active Award'),
      ('Support', 'Contact Academy'),
    ],
    notifications: <StudentNotification>[
      StudentNotification(
        title: 'Fee Reminder',
        priority: 'High',
        body: 'Your August installment of ₹5,000 is due tomorrow',
        time: 'Today, 9:30 AM',
        state: 'Unread',
        category: 'Fee Status',
        detail:
            'Your August 2024 installment of ₹5,000 for the Vocal '
            'Foundation course is due tomorrow (August 1, 2024). Please '
            'complete the payment to avoid late fees.',
        note: 'Late fee of ₹250 will be applied after August 5, 2024.',
      ),
      StudentNotification(
        title: 'Schedule Update',
        priority: 'Medium',
        body: 'Carnatic Vocal class on Jul 20 rescheduled to Jul 22',
        time: 'Yesterday, 2:15 PM',
        state: 'Read',
        category: 'Schedule',
      ),
      StudentNotification(
        title: 'Payment Confirmation',
        priority: 'Low',
        body: 'Payment of ₹5,000 received for July installment',
        time: 'Jul 15, 2024',
        state: 'Archived',
        category: 'Fee Status',
      ),
      StudentNotification(
        title: 'Attendance Alert',
        priority: 'Medium',
        body: 'Your attendance dropped below 80% this week',
        time: '3 days ago',
        state: 'Archived',
        category: 'Attendance',
      ),
    ],
    attendance: AttendanceData.preview,
  );
}

enum ProfileIcon { user, calendar, phone, mail, mapPin, globe }

@immutable
class ProfileField {
  const ProfileField(this.label, this.value, this.icon);
  final String label;
  final String value;
  final ProfileIcon icon;
}

@immutable
class Stat {
  const Stat(this.value, this.label, this.sub);
  final String value;
  final String label;
  final String sub;
}

@immutable
class StudentNotification {
  const StudentNotification({
    required this.title,
    required this.priority,
    required this.body,
    required this.time,
    required this.state,
    required this.category,
    this.detail,
    this.note,
  });

  final String title;
  final String priority;
  final String body;
  final String time;

  /// Unread, Read or Archived.
  final String state;
  final String category;
  final String? detail;
  final String? note;
}

/// One class session in the attendance log.
@immutable
class SessionRecord {
  const SessionRecord({
    required this.month,
    required this.day,
    required this.course,
    required this.time,
    required this.status,
  });

  final String month;
  final String day;
  final String course;
  final String time;

  /// Present, Late, Absent or Excused.
  final String status;
}

@immutable
class LeaveRecord {
  const LeaveRecord(this.date, this.reason, this.status);
  final String date;
  final String reason;
  final String status;
}

/// Attendance module (blueprint section 4) sample values.
@immutable
class AttendanceData {
  const AttendanceData({
    required this.rate,
    required this.rating,
    required this.message,
    required this.month,
    required this.presentDays,
    required this.absentDays,
    required this.today,
    required this.daysInMonth,
    required this.firstWeekday,
    required this.attended,
    required this.missed,
    required this.holidays,
    required this.insight,
    required this.remark,
    required this.trend,
    required this.log,
    required this.logFooter,
    required this.currentStreak,
    required this.longestStreak,
    required this.monthly,
    required this.courses,
    required this.analyticsTip,
    required this.leaves,
    required this.minimumRate,
    required this.weekLabel,
    required this.week,
    required this.weekSummary,
    required this.classesThisWeek,
  });

  /// `Week View`: label, then (weekday, date, state) where state is
  /// present, absent, holiday or none.
  final String weekLabel;
  final List<(String, String, String)> week;
  final List<(String, String)> weekSummary;
  final List<(String, String)> classesThisWeek;

  final int rate;
  final String rating;
  final String message;
  final String month;
  final Set<int> presentDays;
  final Set<int> absentDays;
  final int today;
  final int daysInMonth;

  /// 1 = Monday.
  final int firstWeekday;
  final String attended;
  final String missed;
  final String holidays;
  final String insight;
  final String remark;
  final List<(String, int)> trend;
  final List<SessionRecord> log;
  final String logFooter;
  final String currentStreak;
  final String longestStreak;
  final List<(String, int)> monthly;
  final List<(String, int)> courses;
  final String analyticsTip;
  final List<LeaveRecord> leaves;

  /// The blueprint's sample policy minimum (synthetic).
  final int minimumRate;

  static const AttendanceData preview = AttendanceData(
    rate: 92,
    rating: 'Excellent',
    message: "You're maintaining a top-tier track record!",
    month: 'July 2024',
    presentDays: <int>{
      1, 2, 3, 4, 5, 8, 10, 11, 12, 15, 16, 17, 18, 22, 23, 24, 25, 27, //
    },
    absentDays: <int>{9, 19},
    today: 26,
    daysInMonth: 31,
    firstWeekday: 1,
    attended: '22/24',
    missed: '2',
    holidays: '4',
    insight: 'Insight: Your attendance improved 5% compared to last month!',
    remark: '"Consistent attendance. Keep it up! — your Vocal teacher"',
    trend: <(String, int)>[('May', 88), ('Jun', 90), ('Jul', 92)],
    log: <SessionRecord>[
      SessionRecord(
        month: 'Jul',
        day: '19',
        course: 'Carnatic Vocal — Grade 3',
        time: '10:00 AM – 11:30 AM',
        status: 'Present',
      ),
      SessionRecord(
        month: 'Jul',
        day: '17',
        course: 'Keyboard Practice',
        time: '02:00 PM – 03:30 PM',
        status: 'Late',
      ),
      SessionRecord(
        month: 'Jul',
        day: '15',
        course: 'Carnatic Vocal — Grade 3',
        time: '10:00 AM – 11:30 AM',
        status: 'Present',
      ),
      SessionRecord(
        month: 'Jul',
        day: '12',
        course: 'Music Theory basics',
        time: '11:00 AM – 12:30 PM',
        status: 'Absent',
      ),
      SessionRecord(
        month: 'Jul',
        day: '10',
        course: 'Carnatic Vocal — Grade 3',
        time: '10:00 AM – 11:30 AM',
        status: 'Present',
      ),
      SessionRecord(
        month: 'Jul',
        day: '08',
        course: 'Special Raga Session',
        time: '04:00 PM – 05:30 PM',
        status: 'Excused',
      ),
      SessionRecord(
        month: 'Jul',
        day: '05',
        course: 'Music Theory basics',
        time: '11:00 AM – 12:30 PM',
        status: 'Present',
      ),
    ],
    logFooter: 'Showing 24 of 156 records',
    currentStreak: '15 Days',
    longestStreak: '42 Days',
    monthly: <(String, int)>[
      ('Feb', 88),
      ('Mar', 90),
      ('Apr', 92),
      ('May', 89),
      ('Jun', 95),
      ('Jul', 92),
    ],
    courses: <(String, int)>[
      ('Carnatic Vocal — Grade 3', 94),
      ('Keyboard Practice', 88),
      ('Music Theory Basics', 91),
    ],
    analyticsTip:
        'Attend 2 more classes this month to hit a top-tier 95% record!',
    leaves: <LeaveRecord>[
      LeaveRecord('25 Jul 2024', 'Medical / Cold & Fever', 'Pending'),
      LeaveRecord('12 Jun 2024', 'Family Event / Festival', 'Approved'),
      LeaveRecord('18 May 2024', 'School Exam Prep', 'Approved'),
      LeaveRecord('04 Apr 2024', 'Travel / Out of station', 'Rejected'),
    ],
    minimumRate: 75,
    weekLabel: 'Jul 15–21, 2024',
    week: <(String, String, String)>[
      ('Mon', '15', 'present'),
      ('Tue', '16', 'present'),
      ('Wed', '17', 'present'),
      ('Thu', '18', 'absent'),
      ('Fri', '19', 'none'),
      ('Sat', '20', 'holiday'),
      ('Sun', '21', 'holiday'),
    ],
    weekSummary: <(String, String)>[
      ('4', 'Present'),
      ('1', 'Late'),
      ('0', 'Absent'),
      ('2', 'Holiday'),
    ],
    classesThisWeek: <(String, String)>[
      ('10:00 AM — Carnatic Vocal', 'Mon'),
      ('11:30 AM — Keyboard Practice', 'Wed'),
      ('09:00 AM — Music Theory', 'Fri'),
    ],
  );
}
