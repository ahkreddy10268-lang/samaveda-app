/// Event concepts from Google Stitch G30 (directory) and G31 (details),
/// used as-is. Stitch gives no dates or venues: every card says "Event
/// information to be announced", so nothing here is a real booking.
typedef EventStitch = ({
  String id,
  String category,
  String title,
  String image,
  String description,
  String about,
  List<String> explore,
  List<String> courseIds,
});

abstract final class EventStitchContent {
  static const List<String> categories = <String>[
    'All',
    'Music Showcases',
    'Workshops',
    'Learning Experiences',
  ];

  static const List<EventStitch> all = <EventStitch>[
    (
      id: 'showcase',
      category: 'Music Showcases',
      title: 'Student Music Showcase',
      image: 'assets/stitch/event_showcase.jpg',
      description:
          'A celebration of musical learning through vocal and instrumental '
          'expression.',
      about:
          'Explore the spirit of musical performance through an illustrative '
          'showcase concept featuring vocal and instrumental traditions.',
      explore: <String>[
        'Vocal music',
        'Violin',
        'Keyboard',
        'Musical expression',
        'Learning through performance',
      ],
      courseIds: <String>['vocal', 'violin', 'keyboard'],
    ),
    (
      id: 'violin-keyboard',
      category: 'Workshops',
      title: 'Violin & Keyboard Exploration',
      image: 'assets/stitch/story_instruments.jpg',
      description:
          'Discover the expressive possibilities of string and keyboard '
          'instruments.',
      about:
          'An illustrative workshop concept introducing visitors to the '
          'musical character of violin and keyboard.',
      explore: <String>[
        'Violin',
        'Keyboard',
        'Instrument familiarity',
        'Musical listening',
      ],
      courseIds: <String>['violin', 'keyboard'],
    ),
    (
      id: 'vocal-intro',
      category: 'Learning Experiences',
      title: 'Introduction to Vocal Music',
      image: 'assets/stitch/course_vocal.jpg',
      description:
          'Discover musical foundations through voice, listening and '
          'expression.',
      about:
          'An illustrative learning experience introducing visitors to vocal '
          'music and musical expression.',
      explore: <String>[
        'Vocal music',
        'Listening',
        'Melody',
        'Musical foundations',
      ],
      courseIds: <String>['vocal'],
    ),
    (
      id: 'classical-journey',
      category: 'Learning Experiences',
      title: 'A Journey Through Indian Classical Music',
      image: 'assets/stitch/riyaaz_intro.jpg',
      description:
          'Explore instruments, musical traditions and the joy of learning.',
      about:
          'An illustrative cultural learning experience introducing visitors '
          'to different musical traditions and instruments.',
      explore: <String>[
        'Vocal',
        'Violin',
        'Keyboard',
        'Indian classical music',
        'Telugu musical heritage',
      ],
      courseIds: <String>['vocal', 'violin', 'keyboard'],
    ),
  ];
}
