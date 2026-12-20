/// Gallery stories from Google Stitch G28 (Moments in Music) and G29
/// (story detail), used as-is. [blurb] is the G28 card line, [intro] the
/// G29 lead; [courseIds] empty means "Explore Courses" (the directory).
typedef StoryStitch = ({
  String id,
  String category,
  String title,
  String image,
  String blurb,
  String intro,
  String body,
  List<String> courseIds,

  /// Takes the full row in the G28 grid.
  bool wide,
});

abstract final class StoryStitchContent {
  static StoryStitch? of(String id) {
    for (final StoryStitch s in <StoryStitch>[featured, ...stories]) {
      if (s.id == id) return s;
    }
    return null;
  }

  static const StoryStitch featured = (
    id: 'featured',
    category: 'Learning Moments',
    title: 'The Beauty of Indian Classical Music',
    image: 'assets/stitch/story_featured.jpg',
    blurb:
        'Discover the instruments, voices and traditions that bring music to '
        'life.',
    intro:
        'Discover the instruments, voices and traditions that bring Indian '
        'classical music to life.',
    body:
        'Indian classical music brings together melody, rhythm, listening and '
        'expression. From vocal traditions to instruments such as violin and '
        'keyboard, each musical journey offers opportunities to explore sound '
        'and develop appreciation through practice.',
    courseIds: <String>['vocal', 'violin', 'keyboard'],
    wide: true,
  );

  /// G28 grid order.
  static const List<StoryStitch> stories = <StoryStitch>[
    (
      id: 'vocal',
      category: 'Vocal',
      title: 'The Joy of Vocal Music',
      image: 'assets/stitch/course_vocal.jpg',
      blurb: 'Discover the beauty of voice, melody and musical expression.',
      intro: 'Discover the beauty of voice, melody and musical expression.',
      body:
          'Vocal music offers a meaningful way to explore melody, listening '
          'and expression. A musical journey develops through curiosity, '
          'regular practice and appreciation of sound.',
      courseIds: <String>['vocal'],
      wide: true,
    ),
    (
      id: 'violin',
      category: 'Violin',
      title: 'A Journey with the Violin',
      image: 'assets/stitch/course_violin.jpg',
      blurb:
          'Explore the expressive voice of the violin through musical '
          'practice.',
      intro: 'Discover the expressive voice of the violin.',
      body:
          'The violin invites learners to explore tone, listening and musical '
          'expression. Each practice session becomes an opportunity to become '
          'more familiar with the instrument.',
      courseIds: <String>['violin'],
      wide: false,
    ),
    (
      id: 'keyboard',
      category: 'Keyboard',
      title: 'Discovering the Keyboard',
      image: 'assets/stitch/course_keyboard.jpg',
      blurb:
          'Explore melody and musical foundations through keyboard learning.',
      intro: 'Explore melody and musical foundations.',
      body:
          'Keyboard learning offers a welcoming introduction to musical ideas '
          'through melody, listening and regular practice.',
      courseIds: <String>['keyboard'],
      wide: false,
    ),
    (
      id: 'togetherness',
      category: 'Learning Moments',
      title: 'Music in Togetherness',
      image: 'assets/stitch/story_togetherness.jpg',
      blurb: 'Experience the joy of learning and making music together.',
      intro:
          'Music creates opportunities for people to learn and express '
          'themselves together.',
      body:
          'Group musical experiences encourage listening, collaboration and a '
          'shared appreciation of music.',
      courseIds: <String>[],
      wide: false,
    ),
    (
      id: 'instruments',
      category: 'Learning Moments',
      title: 'Instruments of Indian Classical Music',
      image: 'assets/stitch/story_instruments.jpg',
      blurb: 'Discover the musical character of traditional instruments.',
      intro: 'Discover the musical character of traditional instruments.',
      body:
          'Indian musical traditions offer a rich world of instrumental '
          'expression. Explore the violin, keyboard and the wider musical '
          'landscape through learning.',
      courseIds: <String>['violin', 'keyboard'],
      wide: true,
    ),
    (
      id: 'practice',
      category: 'Learning Moments',
      title: 'Practice and Progress',
      image: 'assets/stitch/story_practice.jpg',
      blurb:
          'Every musical journey begins with curiosity, patience and practice.',
      intro:
          'Every musical journey grows through curiosity and consistent '
          'practice.',
      body:
          'Musical learning is a gradual journey. Listening, exploration and '
          'regular practice help learners become more familiar with music.',
      courseIds: <String>[],
      wide: false,
    ),
    (
      id: 'spirit',
      category: 'Learning Moments',
      title: 'The Spirit of Musical Expression',
      image: 'assets/stitch/story_spirit.jpg',
      blurb: 'Celebrate the many ways music brings people together.',
      intro: 'Celebrate the many ways music brings people together.',
      body:
          'Music creates opportunities to listen, learn, practise and express '
          'ideas through sound.',
      courseIds: <String>[],
      wide: false,
    ),
  ];
}
