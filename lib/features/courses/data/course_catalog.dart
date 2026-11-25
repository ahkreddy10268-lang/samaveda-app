import '../../../core/content/media_ref.dart';
import '../domain/course.dart';

/// The three confirmed courses, in the approved order.
///
/// Approved: names and order. Everything in `draft` is verbatim Figma copy
/// (Guest › 03 — Course Discovery & Details) and is NOT verified: titles,
/// levels, durations, curriculum, outcomes, study mode and ages.
/// Images are Figma references (`approvedForRelease: false`); their usage
/// rights have not been confirmed.
///
/// Figma's Violin and Keyboard detail heroes reuse the Vocal and Violin
/// card photos, so each detail hero here uses that course's own card photo;
/// only Vocal has a dedicated hero image in Figma.
abstract final class CourseCatalog {
  static const List<Course> courses = <Course>[vocal, violin, keyboard];

  static Course? byId(String id) {
    for (final Course c in courses) {
      if (c.id == id) return c;
    }
    return null;
  }

  static const Course vocal = Course(
    id: 'vocal',
    name: 'Vocal',
    cardImage: MediaRef(
      assetPath: 'assets/reference/course_card_vocal.png',
      semanticLabel: '',
    ),
    heroImage: MediaRef(
      assetPath: 'assets/reference/course_hero_vocal.png',
      semanticLabel: '',
    ),
    draft: CourseDraft(
      heroLabel: 'Vocal Sector',
      title: 'Carnatic Vocal Mastery',
      level: 'All Levels',
      summary:
          'Our core curriculum guiding you through raga architecture, sacred '
          'sangeetham history, and precise pitch development.',
      duration: 'Duration: 12 Weeks',
      overview:
          'Immerse yourself deeply in the lineage-pure foundations of '
          'classical Carnatic music. Master exact microtonal shruti '
          'alignments, expand your raga rhapsody capabilities, and gain a '
          'profound understanding of standard rhythmic talam structures.',
      outcomes: <String>[
        'Command pure, unwavering shruti placement across 3 full octaves.',
        'Improvise fluidly within 10 major classical ragas.',
        'Confidently execute fundamental Sarali, Jantai, and Alankaram '
            'cycles.',
      ],
      modules: <CourseModule>[
        CourseModule(
          'Foundation Module',
          'Weeks 1-4',
          'Sarali & Jantai Varisas, pure pitch alignment & talam basics.',
        ),
        CourseModule(
          'Intermediate Module',
          'Weeks 5-8',
          'Alankarams, introductory Geethams, and initial simple '
              'Swarajathis.',
        ),
        CourseModule(
          'Advanced Module',
          'Weeks 9-12',
          'Detailed Varnams, basic raga alapana improvisation & stage '
              'presence.',
        ),
      ],
      facts: <CourseFact>[
        CourseFact('Class Duration', '60 mins'),
        CourseFact('Study Mode', 'Online / Offline'),
        CourseFact('Target Age', '6+ Years'),
      ],
    ),
  );

  static const Course violin = Course(
    id: 'violin',
    name: 'Violin',
    cardImage: MediaRef(
      assetPath: 'assets/reference/course_card_violin.png',
      semanticLabel: '',
    ),
    heroImage: MediaRef(
      assetPath: 'assets/reference/course_card_violin.png',
      semanticLabel: '',
    ),
    draft: CourseDraft(
      heroLabel: 'Violin Section',
      title: 'Divine Carnatic Violin',
      level: 'Intermediate',
      summary:
          'Unlock complex gamakas and fingering structures, specifically '
          'optimized for the traditional vocal accompaniment system.',
      duration: 'Duration: 8 Weeks',
      overview:
          'Unlock complex gamakas and fingering structures, specifically '
          'optimized for the traditional vocal accompaniment system. Learn '
          'core bowing techniques, posture alignment, and structural raga '
          'execution.',
      outcomes: <String>[
        'Master intricate gamaka techniques across 3 octaves',
        'Develop authentic Carnatic bowing and fingering styles',
        'Perform confidently in solo and accompanying roles',
      ],
      modules: <CourseModule>[
        CourseModule(
          'Foundation Module',
          'Weeks 1-4',
          'Basic positions, bow control, sarali varisai on violin.',
        ),
        CourseModule(
          'Intermediate Module',
          'Weeks 5-8',
          'Gamakas, varnam, and raga exploration.',
        ),
        CourseModule(
          'Advanced Module',
          'Weeks 9-12',
          'Concert pieces, accompaniment skills, and stage readiness.',
        ),
      ],
      facts: <CourseFact>[
        CourseFact('Class Duration', '8 Weeks'),
        CourseFact('Study Mode', 'Online/Offline'),
        CourseFact('Target Age', '8+ Years'),
      ],
    ),
  );

  static const Course keyboard = Course(
    id: 'keyboard',
    name: 'Keyboard',
    cardImage: MediaRef(
      assetPath: 'assets/reference/course_card_keyboard.png',
      semanticLabel: '',
    ),
    heroImage: MediaRef(
      assetPath: 'assets/reference/course_card_keyboard.png',
      semanticLabel: '',
    ),
    draft: CourseDraft(
      heroLabel: 'Keyboard Section',
      title: 'Raga Chords for Keyboard',
      level: 'Advanced',
      summary:
          'Synthesizing ancient microtonal inflections on modern tempered '
          'keys without compromising traditional lineage purity.',
      duration: 'Duration: 10 Weeks',
      overview:
          'Synthesizing ancient microtonal inflections on modern tempered '
          'keys without compromising traditional lineage purity. Translate '
          'complex vocal ragas into elegant keyboard arrangements and '
          'polyphonic structures.',
      outcomes: <String>[
        'Navigate microtonal shrutis on tempered keyboard layout',
        'Arrange traditional ragas for modern keyboard voicings',
        'Perform live raga-based improvisations with authentic expression',
      ],
      modules: <CourseModule>[
        CourseModule(
          'Foundation Module',
          'Weeks 1-4',
          'Keyboard mapping of 12 swarasthanas and shruti positions.',
        ),
        CourseModule(
          'Intermediate Module',
          'Weeks 5-7',
          'Raga-based chord voicings and arpeggio patterns.',
        ),
        CourseModule(
          'Advanced Module',
          'Weeks 8-10',
          'Live improvisation, concert arrangement, and fusion techniques.',
        ),
      ],
      facts: <CourseFact>[
        CourseFact('Class Duration', '10 Weeks'),
        CourseFact('Study Mode', 'Online/Offline'),
        CourseFact('Target Age', '10+ Years'),
      ],
    ),
  );
}
