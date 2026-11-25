import '../../../core/content/media_ref.dart';
import '../domain/guest_home_content.dart';

/// Approved Guest Home content.
///
/// Owner decisions applied (this file is the single place to change them):
/// - App name "SaMaVeDa Music Academy".
/// - Courses: only the confirmed names Vocal, Violin, Keyboard. The detailed
///   Figma titles and descriptions wait for approval.
/// - CTA wording exactly "Book a Free Demo Class".
/// - No faculty, no "Why choose" claims until verified.
/// - Hero and course images are the Figma references, not yet cleared for
///   release (`approvedForRelease: false`).
///
/// The hero eyebrow and title are the Figma copy, kept as brand taglines.
/// They make no factual claim, but confirm them with the owner before release.
abstract final class GuestHomeContentSource {
  static const GuestHomeContent approved = GuestHomeContent(
    brandName: 'SaMaVeDa Music Academy',
    hero: HeroContent(
      eyebrow: 'Founded on devotion',
      title: 'Where Tradition Meets Excellence',
      ctaLabel: 'Book a Free Demo Class',
      image: MediaRef(
        assetPath: 'assets/reference/hero_banner.png',
        semanticLabel: '',
      ),
    ),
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
