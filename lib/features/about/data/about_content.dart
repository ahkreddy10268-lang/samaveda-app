import 'package:flutter/foundation.dart';

import '../../../core/content/pending.dart';

/// About Academy content (Figma `screen-about-academy`, node 12652:21727).
///
/// Verified: the courses and branches (shown from their catalogues). All
/// Figma copy below is UNVERIFIED and appears only in content-review builds:
/// founding year, story, mission, student counts, years, awards. Figma also
/// spells the name "Saamaveda Academy"; the approved name is used instead.
abstract final class AboutContent {
  // Unverified copy is compiled out of release builds (kReleaseMode), not
  // only hidden. Award claims, counts and the Figma phone and email were
  // removed (owner, 2026-12-09): nothing shows until the academy confirms.
  static const Pending<String> story = Pending(
    kReleaseMode
        ? ''
        : 'Founded in 2011, SaMaVeDa Music Academy was established to preserve '
              'the pristine purity of Vedic-lineage Indian Classical Music. Our '
              'curriculum links the rigorous gurukul system with a progressive '
              'performance hierarchy.',
  );

  static const Pending<String> mission = Pending(
    kReleaseMode
        ? ''
        : 'To inspire spiritual resonance and technical excellence in every '
              'performer, holding lineage above compromise.',
  );

  static const Pending<String> officeHours = Pending(
    kReleaseMode ? '' : 'Monday - Saturday, 9:00 AM - 8:00 PM',
  );
}
