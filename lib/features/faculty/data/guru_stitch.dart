/// Guru profiles from Google Stitch G26 (directory) and G27 (editorial
/// profile), used as-is. Stitch marks every one "Illustrative Profile";
/// portraits are monograms until photos are approved.
typedef GuruStitch = ({
  String id,
  String name,
  String shortName,
  String focus,
  String blurb,
  String about,
  String approach,
  List<String> pillars,
  String courseId,
});

abstract final class GuruStitchContent {
  /// Gold initials on the monogram portrait: "Smt. Ananya Lakshmi" → "AL".
  static String initials(GuruStitch g) => g.name
      .split(' ')
      .skip(1)
      .where((String w) => w.isNotEmpty)
      .map((String w) => w[0])
      .take(2)
      .join();

  static const List<GuruStitch> all = <GuruStitch>[
    (
      id: 'ananya',
      name: 'Smt. Ananya Lakshmi',
      shortName: 'Smt. Ananya',
      focus: 'Vocal',
      blurb:
          'An approachable musical guide focused on voice, listening and '
          'expressive practice.',
      about:
          'An illustrative profile representing a warm and approachable '
          'approach to vocal learning.',
      approach:
          'Encourages careful listening, musical foundations and expressive '
          'practice.',
      pillars: <String>[
        'Careful Listening',
        'Voice Foundations',
        'Expressive Practice',
      ],
      courseId: 'vocal',
    ),
    (
      id: 'karthik',
      name: 'Sri Karthik Varma',
      shortName: 'Sri Karthik',
      focus: 'Violin',
      blurb:
          'A thoughtful instrumental learning profile centred on foundational '
          'violin practice and musical expression.',
      about:
          'An illustrative profile centred on instrumental learning and '
          'musical expression.',
      approach:
          'Emphasises familiarity with the instrument, foundational practice '
          'and listening.',
      pillars: <String>[
        'Instrument Familiarity',
        'Foundational Practice',
        'Active Listening',
      ],
      courseId: 'violin',
    ),
    (
      id: 'sravani',
      name: 'Smt. Sravani Reddy',
      shortName: 'Smt. Sravani',
      focus: 'Vocal',
      blurb:
          'Encourages musical appreciation and a steady foundation in vocal '
          'learning.',
      about:
          'An illustrative profile representing an encouraging approach to '
          'musical learning.',
      approach:
          'Focuses on listening, voice development and a steady learning '
          'foundation.',
      pillars: <String>[
        'Voice Development',
        'Steady Foundation',
        'Musical Appreciation',
      ],
      courseId: 'vocal',
    ),
    (
      id: 'saicharan',
      name: 'Sri Sai Charan',
      shortName: 'Sri Sai Charan',
      focus: 'Keyboard',
      blurb:
          'Introduces keyboard learning through musical foundations, melody '
          'and guided practice.',
      about:
          'An illustrative profile representing a friendly introduction to '
          'keyboard learning.',
      approach:
          'Explores musical foundations, melody and guided keyboard practice.',
      pillars: <String>['Musical Foundations', 'Melody', 'Guided Practice'],
      courseId: 'keyboard',
    ),
    (
      id: 'harika',
      name: 'Smt. Harika Rao',
      shortName: 'Smt. Harika',
      focus: 'Vocal',
      blurb:
          'An illustrative profile exploring devotional compositions and '
          'Telugu musical heritage.',
      about:
          'An illustrative profile inspired by Telugu devotional musical '
          'traditions.',
      approach:
          'Introduces devotional compositions through listening and musical '
          'appreciation.',
      pillars: <String>[
        'Devotional Songs',
        'Compositions',
        'Musical Appreciation',
      ],
      courseId: 'vocal',
    ),
    (
      id: 'venkataramana',
      name: 'Sri Venkata Ramana',
      shortName: 'Sri Ramana',
      focus: 'Vocal',
      blurb:
          'An illustrative profile centred on devotional musical appreciation '
          'and vocal expression.',
      about:
          'An illustrative profile representing an interest in vocal '
          'expression and devotional music.',
      approach: 'Focuses on musical appreciation and devotional expression.',
      pillars: <String>['Vocal Expression', 'Devotional Songs', 'Listening'],
      courseId: 'vocal',
    ),
  ];
}
