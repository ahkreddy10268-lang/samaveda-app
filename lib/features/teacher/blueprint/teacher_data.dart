// Public parameter names over private fields keep call sites readable.
// ignore_for_file: prefer_initializing_formals
import 'package:flutter/foundation.dart';

/// Everything the Teacher Experience screens display (Figma page "Teacher
/// Experience", `12252:6970`; D79).
///
/// [TeacherData.preview] carries the sample printed in those frames. It is
/// synthetic and shown only in debug preview builds; in release builds
/// [synthetic] is constant false and every sample list is empty, so the
/// sample compiles out (same rule as the Student blueprint, D72).
/// Two corrections to the sample follow the academy's confirmed scope:
/// "Veena" batches read "Violin", and "Hindustani Classical" reads
/// "Carnatic" (three courses only; Carnatic academy).
/// Real accounts use [TeacherData.forAccount]: no classes, students,
/// reviews or messages exist until the academy assigns teaching
/// (decision 5), so the screens show the frames' own empty states.
@immutable
class TeacherData {
  const TeacherData._({
    required bool synthetic,
    required this.name,
    this.role = 'Teacher',
    this.employeeId,
    this.avatar,
    this.dateLine,
    List<TeacherBatch> batches = const <TeacherBatch>[],
    List<TeacherStudent> students = const <TeacherStudent>[],
    List<AttentionNote> attention = const <AttentionNote>[],
    List<Conversation> conversations = const <Conversation>[],
    List<PracticeSubmission> submissions = const <PracticeSubmission>[],
    List<Assignment> assignments = const <Assignment>[],
    this.notice,
    TeacherSample? sample,
  }) : _synthetic = synthetic,
       _sample = sample,
       _batches = batches,
       _students = students,
       _attention = attention,
       _conversations = conversations,
       _submissions = submissions,
       _assignments = assignments;

  final bool _synthetic;
  final List<TeacherBatch> _batches;
  final List<TeacherStudent> _students;
  final List<AttentionNote> _attention;
  final List<Conversation> _conversations;
  final List<PracticeSubmission> _submissions;
  final List<Assignment> _assignments;
  final TeacherSample? _sample;

  /// Figma sample text for detail screens; null for real accounts.
  TeacherSample? get sample => synthetic ? _sample : null;

  /// True only for the debug preview sample.
  bool get synthetic => !kReleaseMode && _synthetic;

  List<T> _gate<T>(List<T> v) => synthetic ? v : <T>[];

  final String name;
  final String role;
  final String? employeeId;
  final String? avatar;

  /// "Thursday, 12 October" in the sample; real accounts use today's date.
  final String? dateLine;
  final String? notice;

  List<TeacherBatch> get batches => _gate(_batches);
  List<TeacherStudent> get students => _gate(_students);
  List<AttentionNote> get attention => _gate(_attention);
  List<Conversation> get conversations => _gate(_conversations);
  List<PracticeSubmission> get submissions => _gate(_submissions);
  List<Assignment> get assignments => _gate(_assignments);

  TeacherStudent? student(String name) {
    for (final TeacherStudent s in students) {
      if (s.name == name) return s;
    }
    return null;
  }

  /// A real teacher account: only its label is known.
  factory TeacherData.forAccount(String? label) => TeacherData._(
    synthetic: false,
    name: (label == null || label.isEmpty) ? 'Teacher' : label,
  );

  static const String _a = 'assets/teacher/';

  /// Figma "Teacher Experience" sample (debug preview only).
  static const TeacherData preview = TeacherData._(
    synthetic: true,
    name: 'Vocal teacher 1 (VT-01)',
    role: 'Senior Vocal & Violin Instructor',
    employeeId: 'EMP-2019-042',
    avatar: '${_a}preview_guru.jpg',
    dateLine: 'Thursday, 12 October',
    notice: 'Annual Margazhi festival slot sign-up starts tomorrow.',
    sample: TeacherSample(),
    batches: <TeacherBatch>[
      TeacherBatch(
        title: 'Vocal Beginner A',
        time: '09:00 AM',
        room: 'Classroom 1',
        students: 8,
        status: BatchStatus.completed,
      ),
      TeacherBatch(
        title: 'Testchild Seven (1-on-1)',
        time: '11:15 AM',
        room: 'Online • Violin Advanced',
        students: 1,
        status: BatchStatus.completed,
        oneOnOne: true,
      ),
      TeacherBatch(
        title: 'Vocal Intermediate B',
        time: '04:00 PM',
        room: 'Classroom 3',
        students: 6,
        status: BatchStatus.inProgress,
        today: true,
      ),
      TeacherBatch(
        title: 'Violin Advanced',
        time: '05:30 PM',
        room: 'Violin Room',
        students: 3,
        status: BatchStatus.upcoming,
        today: true,
      ),
      TeacherBatch(
        title: 'Violin Foundation',
        time: '06:45 PM',
        room: 'Classroom 2',
        students: 5,
        status: BatchStatus.upcoming,
      ),
    ],
    attention: <AttentionNote>[
      AttentionNote(
        'Testchild Eight',
        'Missed 3 consecutive Riyaz days',
        '${_a}preview_student_saree.jpg',
      ),
      AttentionNote(
        'Testchild Seven',
        'Swarajathi pitch accuracy drop (72%)',
        '${_a}preview_student_saree.jpg',
      ),
    ],
    students: <TeacherStudent>[
      TeacherStudent('Testchild Five', 'Vocal', 'Intermediate', 94, 'Today'),
      TeacherStudent('Testchild Seven', 'Violin', 'Advanced', 78, 'Today'),
      TeacherStudent('Testchild Eight', 'Vocal', 'Beginner', 65, '3d ago'),
      TeacherStudent('Testchild Nine', 'Violin', 'Foundation', 88, 'Yesterday'),
      TeacherStudent('Testchild Ten', 'Vocal', 'Intermediate', 91, 'Today'),
      TeacherStudent(
        'Testchild Eleven',
        'Violin',
        'Intermediate',
        84,
        '2d ago',
      ),
      TeacherStudent('Testchild Twelve', 'Vocal', 'Beginner', 96, 'Today'),
      TeacherStudent('Testchild Thirteen', 'Violin', 'Advanced', 90, '1w ago'),
      TeacherStudent(
        'Testchild Fourteen',
        'Vocal',
        'Advanced',
        76,
        'Yesterday',
      ),
      TeacherStudent('Testchild Fifteen', 'Violin', 'Foundation', 82, 'Today'),
      TeacherStudent('Testchild Sixteen', 'Violin', 'Beginner', 68, '4d ago'),
      TeacherStudent(
        'Testchild Seventeen',
        'Vocal',
        'Intermediate',
        89,
        'Yesterday',
      ),
    ],
    conversations: <Conversation>[
      Conversation(
        name: 'Testparent Four',
        tag: 'PARENT (TESTCHILD FIVE)',
        group: 'Parents',
        preview: 'typing...',
        when: '2m ago',
        unread: 3,
        avatar: '${_a}preview_parent_mother.jpg',
        online: true,
      ),
      Conversation(
        name: 'Testchild Five',
        tag: 'STUDENT',
        group: 'Students',
        preview: 'Namaste, I recorded the Shankarabharanam phrases.',
        when: '1h ago',
        unread: 2,
        avatar: '${_a}preview_student_young.jpg',
        starred: true,
      ),
      Conversation(
        name: 'Testparent Six',
        tag: 'STAFF',
        group: 'Staff',
        preview: 'The schedule sheet for November is ready to review.',
        when: 'Yesterday',
        avatar: '${_a}preview_student_saree.jpg',
      ),
      Conversation(
        name: 'Testchild Twelve',
        tag: 'STUDENT',
        group: 'Students',
        preview: 'Thank you. I will practice the swaras daily.',
        when: '2d ago',
        avatar: '${_a}preview_student_boy.jpg',
      ),
    ],
    submissions: <PracticeSubmission>[
      PracticeSubmission(
        'Testchild Five',
        '45 min practice • 5/7 days',
        5,
        '12% better',
        '${_a}preview_student_girl.jpg',
      ),
      PracticeSubmission(
        'Testchild Eight',
        '30 min practice • 4/7 days',
        4,
        '8% better',
        '${_a}preview_student_blue.jpg',
      ),
      PracticeSubmission(
        'Testchild Eighteen',
        '50 min practice • 6/7 days',
        5,
        '15% better',
        '${_a}preview_student_boy.jpg',
      ),
      PracticeSubmission(
        'Testchild Seven',
        '20 min practice • 3/7 days',
        3,
        '3% better',
        '${_a}preview_student_saree.jpg',
      ),
    ],
    assignments: <Assignment>[
      Assignment(
        'Vocal Beginner A',
        'Practice Sarali Varisai - Speed 80 BPM',
        'Due Oct 15',
        6,
        8,
      ),
      Assignment(
        'Vocal Intermediate B',
        'Perfecting Shankarabharanam Phrases',
        'Due Oct 18',
        4,
        6,
      ),
      Assignment(
        'Violin Advanced',
        'Adi Tala Varnam Mandra Sthayi Part 1',
        'Due Oct 20',
        2,
        3,
      ),
      Assignment(
        'Vocal Intermediate B',
        'Double-Swara Control Jantai Varisai',
        'Due Oct 22',
        3,
        6,
      ),
    ],
  );
}

enum BatchStatus {
  completed('Completed'),
  inProgress('In Progress'),
  upcoming('Upcoming');

  const BatchStatus(this.label);
  final String label;
}

@immutable
class TeacherBatch {
  const TeacherBatch({
    required this.title,
    required this.time,
    required this.room,
    required this.students,
    required this.status,
    this.today = false,
    this.oneOnOne = false,
  });

  final String title;
  final String time;
  final String room;
  final int students;
  final BatchStatus status;

  /// Shown under "Today's Batches" on the Dashboard.
  final bool today;
  final bool oneOnOne;
}

@immutable
class TeacherStudent {
  const TeacherStudent(
    this.name,
    this.course,
    this.level,
    this.attendance,
    this.lastSeen,
  );

  final String name;
  final String course;
  final String level;
  final int attendance;
  final String lastSeen;
}

@immutable
class AttentionNote {
  const AttentionNote(this.name, this.reason, this.avatar);
  final String name;
  final String reason;
  final String avatar;
}

@immutable
class Conversation {
  const Conversation({
    required this.name,
    required this.tag,
    required this.group,
    required this.preview,
    required this.when,
    required this.avatar,
    this.unread = 0,
    this.online = false,
    this.starred = false,
  });

  final String name;
  final String tag;
  final String group;
  final String preview;
  final String when;
  final String avatar;
  final int unread;
  final bool online;
  final bool starred;
}

@immutable
class PracticeSubmission {
  const PracticeSubmission(
    this.name,
    this.detail,
    this.stars,
    this.trend,
    this.avatar,
  );

  final String name;
  final String detail;
  final int stars;
  final String trend;
  final String avatar;
}

@immutable
class Assignment {
  const Assignment(this.batch, this.title, this.due, this.done, this.total);
  final String batch;
  final String title;
  final String due;
  final int done;
  final int total;
}

/// Sample text printed in the detail frames (student profile tabs, live
/// class, chat, review workspace, profile dashboard). Preview only.
@immutable
class TeacherSample {
  const TeacherSample();

  final List<(String, String)> stats = const <(String, String)>[
    ('94%', 'Attendance'),
    ('78%', 'Riyaz Score'),
    ('12 Days', 'Streak 🔥'),
  ];
  final String syllabusTitle = 'Lesson 12: Shankarabharanam';
  final String syllabusBody =
      'Focused on dynamic pitch matching in speed 2 and 3.';
  final List<String> milestones = const <String>[
    'Jantai Mastered',
    '100% Attendance',
  ];
  final String parentName = 'Testparent Four (Mother)';
  final String parentPhone = '+91 98000 00107';

  final List<(String, String, String, List<String>)> journal =
      const <(String, String, String, List<String>)>[
        (
          'OCTOBER 10, 2023',
          'Excellent Mood',
          'Demonstrated stellar improvement in Laya. Swarajathi speed 2 was '
              'perfectly aligned with the metronome.',
          <String>['Laya', 'Technique'],
        ),
        (
          'OCTOBER 03, 2023',
          'Focussed',
          'Fumbled slightly during the transitions into Speed 3. Reminded her '
              'to anchor the breath at the navel.',
          <String>['Technique'],
        ),
        (
          'SEPTEMBER 28, 2023',
          'Confident',
          'Excellent pitch accuracy today. Vocal resonance is opening up '
              'beautifully. Confident rendering of Sarali Varisai.',
          <String>['Shruti', 'Confidence'],
        ),
        (
          'SEPTEMBER 21, 2023',
          'Shy',
          'Very shy during solo performance. Needs to focus on expression and '
              'project her voice more.',
          <String>['Expression'],
        ),
      ];

  final List<(String, String, String)> journey =
      const <(String, String, String)>[
        (
          'Oct 2023',
          'Enrollment & Swara Basics',
          'Began with pure shruti pitch matching.',
        ),
        ('Dec 2023', 'Sarali Varisai Completed', 'Achieved speed 3 fluency.'),
        (
          'Feb 2024',
          'Jantai Varisai Mastered',
          'Strong control over twin-swara notes.',
        ),
        (
          'Apr 2024',
          'First Academy Workshop',
          'Performed before an external panel.',
        ),
        (
          'Jun 2024',
          'Geetham Commenced',
          'Began Sri Gananatha in Malahari raga.',
        ),
        (
          'Aug 2024',
          'Alankaram Excellence',
          'Mastered Dhruva and Matya tala setups.',
        ),
        (
          'Current',
          'Active: Swarajathi Level B',
          'Presently perfecting pitch stability.',
        ),
      ];

  final List<(String, String)> readiness = const <(String, String)>[
    ('Stage Performance', 'Ready'),
    ('Competition', 'Almost Ready'),
    ('Advanced Workshop', 'Ready'),
  ];
  final List<(String, int)> matrix = const <(String, int)>[
    ('Technical Skills', 85),
    ('Musical Expression', 72),
    ('Confidence', 68),
    ('Practice Consistency', 91),
  ];
  final String recommendation =
      'Ready for Margazhi solo intermediate segment. Needs focused riyaz on '
      'stage confidence.';

  /// Live class roster: short name, present, avatar.
  final List<(String, bool, String)> roster = const <(String, bool, String)>[
    ('Testchild Eight', true, 'assets/teacher/preview_student_girl.jpg'),
    ('Testchild Eighteen', true, 'assets/teacher/preview_student_saree.jpg'),
    ('Testchild Nine', false, 'assets/teacher/preview_guru.jpg'),
    ('Testchild Eleven', true, 'assets/teacher/preview_student_blue.jpg'),
    ('Testchild Ten', true, 'assets/teacher/preview_student_young.jpg'),
    ('Testchild Seven', true, 'assets/teacher/preview_student_saree.jpg'),
  ];
  final List<(String, bool)> objectives = const <(String, bool)>[
    ('Sarali Varisai Speed 3 focus on stability', true),
    ('Pitch alignment checks (Shruti box on G#)', true),
    ('Shankarabharanam introduction phrases', false),
  ];
  final String liveNotesHint =
      'Type real-time observations here... Testchild Seven needs practice in Madhyama '
      'kala.';

  /// Chat with Testparent Four: text, sent by the guru, time.
  final List<(String, bool, String)> chat = const <(String, bool, String)>[
    (
      'Namaste, Testchild Five had a minor vocal sore throat yesterday, '
          'should she rest today?',
      false,
      '09:15 AM',
    ),
    (
      'Pranam, Testparent Four. If her throat is sore, please advise complete vocal '
          'rest today. No practice or humming.',
      true,
      '09:18 AM',
    ),
    (
      'Thank you for the advice. She has logged her previous Riyaz '
          'sessions here.',
      false,
      '09:22 AM',
    ),
    (
      'Dhanyavad, I will review her pitch charts and progress log now.',
      true,
      '09:25 AM',
    ),
  ];

  final String reviewAssignment = 'Raag Shankarabharanam Alankars';
  final String reviewFile = 'shankarabharanam_ananya.mp3';
  final List<(String, int)> ratings = const <(String, int)>[
    ('Technique', 5),
    ('Rhythm', 4),
    ('Expression', 4),
    ('Accuracy', 4),
  ];
  final List<(String, String)> reviewNotes = const <(String, String)>[
    (
      'Observation & Notes',
      'Excellent breath control during the mandra sthayi passages. '
          'Intonation on Rishabham is solid, but watch the gamaka on '
          'Dhaivatam.',
    ),
    ('Strengths', 'Consistent tone quality across the lower register.'),
    (
      'Areas for Improvement',
      'Focus on precise Dhaivatam gamakas in faster passages.',
    ),
    ('Next Learning Goal', 'Mastering Dhaivatam gamakas in the second speed.'),
  ];

  final String guruLine = 'GURU LAKSHMI DEVI';
  final String practiceHealth = '84% Goal met';
  final double practiceHealthValue = 0.84;
  final String reviewStudentLine = 'Vocal • Carnatic • 5 Day Streak';
  final String profileComplete = 'Profile 85% Complete';
  final String profileCompleteHint = 'Add your credentials to reach 100%';
  final double profileCompleteValue = 0.85;

  /// Profile dashboard.
  final List<(String, String)> profileStats = const <(String, String)>[
    ('24', 'Active Students'),
    ('6', 'Total Batches'),
    ('32 hrs', 'Hrs per Week'),
    ('4.8 ★', 'Teacher Rating'),
  ];
  final List<(String, String)> activity = const <(String, String)>[
    ('Marked Attendance for Vocal Intermediate B', 'Today, 4:45 PM'),
    ('Assigned Riyaz Homework to Testchild Seven', 'Yesterday, 6:15 PM'),
  ];
}
