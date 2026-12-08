import 'package:flutter/foundation.dart';

import '../../../core/content/media_ref.dart';

/// Figma Guest sample content (page `12215:14251`), copied exactly.
///
/// None of it is confirmed by the academy (owner decision 2026-11-28): it
/// renders only in content-review builds (`CONTENT_REVIEW=true`), shown
/// without a badge (D76), and never in client or store builds.
/// Confirming an item means moving it into the real catalogue data.
abstract final class FigmaDrafts {
  // Store builds compile every value below to empty: the samples are not
  // just hidden there, they are absent from the binary.
  static const MediaRef _none = MediaRef(assetPath: '', semanticLabel: '');

  static MediaRef _img(String name) => MediaRef(
    assetPath: 'assets/reference/figma/$name.jpg',
    semanticLabel: '',
  );

  // Guest Home (`12710:1639`, "SaMaVeDa — Guest Home"). Claims only;
  // courses and branches come from the confirmed catalogues.
  static String get homeEyebrow => kReleaseMode ? '' : 'GURU-SHISHYA PARAMPARA';
  static String get homeBody => kReleaseMode
      ? ''
      : 'Rooted in sacred lineage, rigorous swara sadhana, and structured '
            'pedagogy. Cultivate musical expression under authentic masters.';
  static String get homeNote =>
      kReleaseMode ? '' : '✦ No prior musical training required ✦';
  static List<(String, String)> get homeTrust => kReleaseMode
      ? const <(String, String)>[]
      : const <(String, String)>[
          ('CERTIFIED CLASSICAL', 'Pedagogy'),
          ('FIVE PHYSICAL', 'Campuses'),
          ('VOCAL & STRING', 'Disciplines'),
        ];
  static String get homeEthos => kReleaseMode
      ? ''
      : '“Music is not merely performance; it is a lifelong Sadhana of mind, '
            'breath, and tone.”';

  /// Per course id: (image chip, image label, description, tags).
  static Map<String, (String, String, String, List<String>)> get homeCourses =>
      kReleaseMode
      ? const <String, (String, String, String, List<String>)>{}
      : const <String, (String, String, String, List<String>)>{
          'vocal': (
            'Vocal Stream',
            'FOUNDATIONAL TO ADVANCED',
            'Systematic voice culture focusing on Shruti precision, breath '
                'management, Gamaka execution, and master compositions of '
                'the classical masters.',
            <String>['Shruti Alignment', 'Swara Sadhana', 'Kriti Mastery'],
          ),
          'violin': (
            'String Discipline',
            'SOLO & ACCOMPANIMENT',
            'Rigorous training in the authentic Indian seated posture, bowed '
                'acoustic tone, subtle microtonal intonations, and '
                'spontaneous improvisation.',
            <String>[
              'Seated Bowing Posture',
              'Gamaka Articulation',
              'Laya Precision',
            ],
          ),
        };
  static List<(String, String)> get homeWhy => kReleaseMode
      ? const <(String, String)>[]
      : const <(String, String)>[
          (
            'Authentic Guru-Shishya Lineage',
            'Reverent direct oral transmission coupled with a clearly '
                'articulated term-by-term assessment framework.',
          ),
          (
            'Individualized Micro-Batches',
            'Strictly limited classroom sizes to safeguard real-time acoustic '
                'ear-tuning, correct finger placement, and posture '
                'maintenance.',
          ),
          (
            'Holistic Musical Evolution',
            'Balanced pedagogical focus on Shruti pitch stability, rhythmic '
                'Tala independence, emotional Bhava, and stage presentation.',
          ),
        ];
  static String get homeRiyaz => kReleaseMode
      ? ''
      : 'Experience our digital Riyaz companion utilized across all academy '
            'branches for foundational pitch calibration.';
  static String get homeBaithakBody => kReleaseMode
      ? ''
      : 'Experience intimate, unamplified musical recitals every second '
            'Saturday. Open for aspiring students and families to absorb '
            'traditional chamber music acoustics.';
  static String get homeJourneyBody => kReleaseMode
      ? ''
      : 'Step into an atmosphere of focused scholarship and deep resonance. '
            'Attend an introductory consultation at any of our five campuses.';

  // 04 — Faculty (`12652:21241`, `12652:21304`).
  static String get facultyTitle => kReleaseMode ? '' : 'Our Faculty';
  static String get facultySubtitle => kReleaseMode
      ? ''
      : 'Generations of musical mastery committed to pristine instruction.';
  static String get facultyQuote => kReleaseMode
      ? ''
      : '"Indian classical music is more than structural rules — it is a '
            'pathway of intense personal meditation and divine spiritual '
            'resonance."';
  static List<DraftGuru> get faculty => kReleaseMode
      ? const <DraftGuru>[]
      : <DraftGuru>[
          DraftGuru(
            name: 'Vocal teacher 1 (VT-01)',
            role: 'Chitravina & Vocalist',
            shortRole: 'Chitravina Master',
            years: '40+ Years Experience',
            photo: _img('faculty_ravikiran'),
          ),
          DraftGuru(
            name: 'Vocal teacher 2 (VT-02)',
            role: 'Senior Carnatic Vocalist',
            shortRole: 'Senior Vocalist',
            years: '25+ Years Experience',
            photo: _img('faculty_gayatri'),
            profile: const DraftProfile(
              years: '20+ Years Experience',
              quote:
                  '"Teaching music is not merely imparting swaras, but igniting a '
                  'lifetime devotion to microtonal purity and classical spiritual '
                  'resonance."',
              about:
                  'Vocal teacher 2 (VT-02) is an acclaimed Carnatic vocalist. '
                  'Known for her impeccable raga alapana and pristine '
                  'pronunciation, she has mentored hundreds of disciples globally.',
              specializations: <String>[
                'Carnatic Vocal',
                'Raga Theory',
                'Stage Performance',
              ],
              courses: <(String, String, String)>[
                ('Carnatic Vocal', 'Advanced level', '12 Weeks'),
                ('Raga Rhapsody', 'Improv class', '8 Weeks'),
              ],
            ),
          ),
          DraftGuru(
            name: 'Mridangam teacher 1 (MT-01)',
            role: 'Mridangam Percussionist',
            shortRole: 'Mridangam Percussionist',
            years: '20+ Years Experience',
            photo: _img('faculty_vignesh'),
          ),
          DraftGuru(
            name: 'Violin teacher 1 (VN-01)',
            role: 'Classical Violinist',
            shortRole: 'Classical Violinist',
            years: '15+ Years Experience',
            photo: _img('faculty_srividya'),
          ),
        ];
  static MediaRef get profileHero =>
      kReleaseMode ? _none : _img('faculty_profile_hero');

  // 05 — Gallery (`12652:21501`): (photo, category).
  static List<(MediaRef, String)> get gallery => kReleaseMode
      ? const <(MediaRef, String)>[]
      : <(MediaRef, String)>[
          (_img('gallery_1'), 'Students'),
          (_img('gallery_2'), 'Students'),
          (_img('gallery_3'), 'Performances'),
          (_img('gallery_4'), 'Performances'),
          (_img('gallery_5'), 'Campus'),
          (_img('gallery_6'), 'Students'),
        ];

  // 06 — Community (`12652:21543`).
  static List<MediaRef> get moments => kReleaseMode
      ? const <MediaRef>[]
      : <MediaRef>[for (int i = 1; i <= 6; i++) _img('moment_$i')];
  static MediaRef get recitalViolin =>
      kReleaseMode ? _none : _img('recital_violin');
  static MediaRef get recitalVocal =>
      kReleaseMode ? _none : _img('recital_vocal');
  static MediaRef get avatarTestimonial =>
      kReleaseMode ? _none : _img('avatar_harika');
  static MediaRef get eventAradhana =>
      kReleaseMode ? _none : _img('event_aradhana');

  // 07 — About (`12652:21727`).
  static MediaRef get aboutHero => kReleaseMode ? _none : _img('about_hero');

  // 07 — Testimonials (`12652:21776`).
  static String get testimonialsSubtitle => kReleaseMode
      ? ''
      : 'Discover how the lineage, precise pedagogy, and spiritual environment '
            'of SaMaVeDa Music Academy inspire mastery.';
  static (String, String, String) get featuredTestimonial => kReleaseMode
      ? ('', '', '')
      : (
          '"Finding SaMaVeDa Music Academy was like returning home. The depth of instruction in '
              'Carnatic music has completely transformed my perspective on '
              'sangeetham."',
          'Testchild Twenty',
          'Vocal Student • 2 Years',
        );
  static List<(String, String, String)> get testimonials => kReleaseMode
      ? const <(String, String, String)>[]
      : <(String, String, String)>[
          (
            '"Learning the intricate gamakas on the Veena seemed daunting, but '
                'the structured syllabus here makes it natural and divine."',
            'Testchild Nineteen',
            'Veena • 1 Year',
          ),
          (
            '"The focus on voice culture and rigorous Sruti alignment has '
                'completely elevated my performance range."',
            'Testparent Nine',
            'Vocal • 3 Years',
          ),
          (
            '"Even as a beginner, the personal attention to fingering and '
                'bowing techniques has built an incredibly solid foundation."',
            'Testparent Four',
            'Violin • 6 Months',
          ),
        ];
  static List<(String, String)> get testimonialStats => kReleaseMode
      ? const <(String, String)>[]
      : <(String, String)>[
          ('500+', 'Active Students'),
          ('4.9', 'Google Rating'),
          ('15+', 'Years of Legacy'),
        ];

  // 07 — Contact (`12652:21834`). Addresses conflict with other frames.
  static MediaRef get contactEntrance =>
      kReleaseMode ? _none : _img('contact_entrance');
  static String get phone => kReleaseMode ? '' : '+91 98480 22358';
  static String get email => kReleaseMode ? '' : 'info@saamaveda.com';
  static List<(String, String)> get gurukuls => kReleaseMode
      ? const <(String, String)>[]
      : <(String, String)>[
          ('Gachibowli Gurukul', 'Plot 42, Telecom Nagar, Gachibowli'),
          ('Kondapur Center', 'Silicon Valley Road, Kondapur'),
          ('Miyapur Sabha', 'Metro Station Complex, Miyapur'),
        ];
  static (String, String) get officeHours =>
      kReleaseMode ? ('', '') : ('Monday - Saturday', '9:00 AM - 8:00 PM');

  // 07 — FAQ (`12652:21903`): Figma writes out only the first answer.
  static String get faqDemoAnswer => kReleaseMode
      ? ''
      : "You'll meet one of our teachers for a 30-minute session. We'll "
            'assess your vocal/instrumental register, introduce basic swaras, and '
            'discuss your custom learning pathway.';

  // 07 — Privacy (`12652:21976`).
  static String get privacyUpdated =>
      kReleaseMode ? '' : 'Last updated: October 2024';
  static List<(String, String)> get privacy => kReleaseMode
      ? const <(String, String)>[]
      : <(String, String)>[
          (
            'Information We Collect',
            'We collect personal data you provide directly to SaMaVeDa Music Academy, '
                'including registration details, contact information, and musical '
                'experience logs to personalize your traditional gurukul learning '
                'pathway.',
          ),
          (
            'How We Use Your Information',
            'Your details help us manage class bookings, coordinate customized '
                'teacher evaluations, maintain attendance, and send program schedules. '
                'We hold heritage preservation and learner journey tracking above '
                'administrative compromises.',
          ),
          (
            'Data Protection',
            'We implement state-of-the-art security measures to prevent '
                'unauthorized access or disclosure of student files. Our servers '
                'are secured and restricted strictly to authorized administrative '
                'staff.',
          ),
          (
            'Your Rights',
            'Under our traditional framework, you maintain the right to review, '
                'update, or completely purge your student information files. '
                'Simply contact the support desk for swift assistance.',
          ),
          (
            'Contact Admissions',
            'For privacy requests or curriculum feedback, write to: '
                'admissions@saamaveda.edu',
          ),
        ];

  // 06 — Event detail (`12652:21607`): guest performers.
  static List<DraftGuru> get performers => <DraftGuru>[faculty[0], faculty[1]];
}

/// A Figma sample guru (draft only).
class DraftGuru {
  const DraftGuru({
    required this.name,
    required this.role,
    required this.shortRole,
    required this.years,
    required this.photo,
    this.profile,
  });

  final String name;
  final String role;
  final String shortRole;
  final String years;
  final MediaRef photo;
  final DraftProfile? profile;
}

/// The Figma profile frame's content (only Vocal teacher 2 (VT-02) has one).
class DraftProfile {
  const DraftProfile({
    required this.years,
    required this.quote,
    required this.about,
    required this.specializations,
    required this.courses,
  });

  final String years;
  final String quote;
  final String about;
  final List<String> specializations;
  final List<(String, String, String)> courses;
}
