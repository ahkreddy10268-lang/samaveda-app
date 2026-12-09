import '../../../core/content/media_ref.dart';
import '../domain/guest_home_content.dart';

/// Approved Guest Home content.
///
/// Owner decisions applied (this file is the single place to change them):
/// - App name "SaMaVeDa Music Academy".
/// - Courses: only the confirmed names Vocal, Violin, Keyboard. The detailed
///   Figma titles and descriptions wait for approval.
/// - CTA wording exactly "Book a Free Demo Class".
/// - No faculty until verified. "Why choose" keeps the Figma rows but holds
///   only verified facts (D74): the Figma claims (lineage gurus, Vedic
///   curriculum, sabha performances) await approval.
/// - Hero and course images are the Figma references, not yet cleared for
///   release (`approvedForRelease: false`).
///
/// The hero eyebrow and title are the Figma copy, kept as brand taglines.
/// They make no factual claim, but confirm them with the owner before release.
abstract final class GuestHomeContentSource {
  static const GuestHomeContent approved = GuestHomeContent(
    brandName: 'SaMaVeDa Music Academy',
    // Supplied by the academy owner; background removed for use on any colour.
    logo: MediaRef(
      assetPath: 'assets/brand/saamaveda_logo.png',
      semanticLabel: 'SaMaVeDa Music Academy logo',
      approvedForRelease: true,
    ),
    hero: HeroContent(
      eyebrow: 'Founded on devotion',
      title: 'Where Tradition Meets Excellence',
      ctaLabel: 'Book a Free Demo Class',
      image: MediaRef(
        assetPath: 'assets/reference/hero_banner.png',
        semanticLabel: '',
      ),
    ),
    highlights: <Highlight>[
      Highlight(
        title: 'Three courses',
        body: 'Vocal, Violin and Keyboard, taught by the academy’s teachers.',
        icon: HighlightIcon.curriculum,
      ),
      Highlight(
        title: 'Five branches',
        body: 'Gachibowli, Kondapur, Nallagandla, Miyapur and Madinaguda.',
        icon: HighlightIcon.star,
      ),
      Highlight(
        title: 'A free demo class',
        body: 'Hear a class for yourself before you decide.',
        icon: HighlightIcon.star,
      ),
    ],
    featuredCourses: <CourseSummary>[
      CourseSummary(
        id: 'vocal',
        title: 'Vocal',
        image: MediaRef(
          assetPath: 'assets/reference/course_vocal.png',
          semanticLabel: '',
        ),
      ),
      CourseSummary(
        id: 'violin',
        title: 'Violin',
        image: MediaRef(
          assetPath: 'assets/reference/course_violin.png',
          semanticLabel: '',
        ),
      ),
      CourseSummary(
        id: 'keyboard',
        title: 'Keyboard',
        image: MediaRef(
          assetPath: 'assets/reference/course_keyboard.png',
          semanticLabel: '',
        ),
      ),
    ],
  );
}
