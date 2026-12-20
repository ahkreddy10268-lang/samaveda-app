/// Course copy and photos from Google Stitch G22 (directory) and G23
/// (details), used as-is.
typedef CourseStitch = ({
  String category,
  String image,
  String blurb,
  String intro,
  String about,
  List<String> explore,
  List<(String, String)> branches,
});

abstract final class CourseStitchContent {
  static CourseStitch? of(String id) => _all[id];

  static const Map<String, CourseStitch> _all = <String, CourseStitch>{
    'vocal': (
      category: 'Vocal',
      image: 'assets/stitch/course_vocal.jpg',
      blurb:
          'Develop your voice through guided musical practice, listening and '
          'musical expression.',
      intro:
          'Discover the joy of musical expression through voice, listening '
          'and guided practice.',
      about:
          'Explore vocal learning through musical foundations, melody, '
          'listening and regular practice. Build familiarity with musical '
          'expression through a gradual learning journey.',
      explore: <String>[
        'Voice and listening practice',
        'Musical foundations',
        'Melody and expression',
        'Guided practice',
      ],
      branches: <(String, String)>[
        ('Nallagandla', 'Saturday 11:00 AM, alongside Keyboard'),
        (
          'Kondapur',
          'Saturday 6:45 PM and Sunday 10:15 AM, alongside Violin and '
              'Keyboard',
        ),
        (
          'Madinaguda',
          'Saturday 5:00 PM and Sunday 11:30 AM, alongside Violin and '
              'Keyboard',
        ),
        (
          'Miyapur (Mayuri Nagar)',
          'Thursday 6:30 PM and Sunday 4:30 PM, alongside Violin and '
              'Keyboard',
        ),
        (
          'Gachibowli',
          'Saturday 3:00 PM and Sunday 9:00 AM, alongside Keyboard',
        ),
      ],
    ),
    'violin': (
      category: 'Instrumental',
      image: 'assets/stitch/course_violin.jpg',
      blurb:
          'Explore violin playing through foundational technique, listening '
          'and expressive musical practice.',
      intro:
          'Explore the violin and develop familiarity with its expressive '
          'musical voice.',
      about:
          'Discover violin learning through foundational playing technique, '
          'listening and regular guided practice.',
      explore: <String>[
        'Instrument familiarity',
        'Foundational technique',
        'Listening and musical expression',
        'Regular practice',
      ],
      branches: <(String, String)>[
        ('Nallagandla', 'Saturday 12:00 PM'),
        (
          'Kondapur',
          'Saturday 6:45 PM and Sunday 10:15 AM (with Vocal and Keyboard)',
        ),
        (
          'Madinaguda',
          'Saturday 5:00 PM and Sunday 11:30 AM (with Vocal and Keyboard)',
        ),
        (
          'Miyapur (Mayuri Nagar)',
          'Thursday 6:30 PM and Sunday 4:30 PM (with Vocal and Keyboard)',
        ),
        ('Gachibowli', 'Saturday 2:00 PM and Sunday 8:30 AM'),
      ],
    ),
    'keyboard': (
      category: 'Instrumental',
      image: 'assets/stitch/course_keyboard.jpg',
      blurb:
          'Discover keyboard playing through musical foundations, melody and '
          'regular practice.',
      intro:
          'Discover melody and musical foundations through keyboard learning.',
      about:
          'Explore keyboard playing through foundational musical practice, '
          'listening and the development of melody.',
      explore: <String>[
        'Keyboard familiarity',
        'Musical foundations',
        'Melody and expression',
        'Guided practice',
      ],
      branches: <(String, String)>[
        ('Nallagandla', 'Saturday 11:00 AM'),
        (
          'Kondapur',
          'Saturday 6:45 PM and Sunday 10:15 AM (with Vocal and Violin)',
        ),
        (
          'Madinaguda',
          'Saturday 5:00 PM and Sunday 11:30 AM (with Vocal and Violin)',
        ),
        (
          'Miyapur (Mayuri Nagar)',
          'Thursday 6:30 PM and Sunday 4:30 PM (with Vocal and Violin)',
        ),
        ('Gachibowli', 'Saturday 3:00 PM and Sunday 9:00 AM'),
      ],
    ),
  };
}
