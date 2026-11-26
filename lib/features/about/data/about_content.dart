import '../../../core/content/pending.dart';

/// About Academy content (Figma `screen-about-academy`, node 12652:21727).
///
/// Verified: the courses and branches (shown from their catalogues). All
/// Figma copy below is UNVERIFIED and appears only in content-review builds:
/// founding year, story, mission, student counts, years, awards. Figma also
/// spells the name "Saamaveda Academy"; the approved name is used instead.
abstract final class AboutContent {
  static const Pending<String> story = Pending(
    'Founded in 2011, SaMaVeDa Music Academy was established to preserve '
    'the pristine purity of Vedic-lineage Indian Classical Music. Our '
    'curriculum links the rigorous gurukul system with a progressive '
    'performance hierarchy.',
  );

  static const Pending<String> mission = Pending(
    'To inspire spiritual resonance and technical excellence in every '
    'performer, holding lineage above compromise.',
  );

  /// (value, label) tiles beyond the verified course/branch counts.
  static const Pending<List<(String, String)>> stats = Pending(
    <(String, String)>[
      ('500+', 'Devoted Students'),
      ('15+ Yrs', 'Teaching Excellence'),
      ('100+', 'National Awards'),
    ],
  );

  static const Pending<List<String>> awards = Pending(<String>[
    'Best Traditional Academy - Sangeet Natak Akademi',
    'Heritage Protection Excellence Award 2024',
  ]);

  /// Contact details from Figma `screen-contact-academy` (they conflict
  /// with the branch screens' phone and addresses).
  static const Pending<String> phone = Pending('+91 98480 22358');
  static const Pending<String> email = Pending('info@saamaveda.com');
  static const Pending<String> officeHours = Pending(
    'Monday - Saturday, 9:00 AM - 8:00 PM',
  );
}
