import 'package:flutter/foundation.dart';

import '../../../core/content/media_ref.dart';

/// One onboarding page (Figma `screen-onboarding-1..3`, nodes 12652:20650,
/// 12652:20676, 12652:20702).
@immutable
class OnboardingPage {
  const OnboardingPage({
    required this.eyebrow,
    required this.title,
    required this.body,
    required this.image,
  });

  final String eyebrow;
  final String title;

  final String body;
  final MediaRef image;
}

/// Onboarding copy and photos, verbatim from Google Stitch G02–G04.
/// Stitch content ships as-is in the Stitch app (owner, 2026-12-15).
abstract final class OnboardingContent {
  static const List<OnboardingPage> pages = <OnboardingPage>[
    OnboardingPage(
      eyebrow: 'Indian Classical Heritage',
      title: 'Discover the Beauty of Indian Classical Music',
      body:
          'Explore a timeless musical tradition through voice, rhythm and '
          'instruments, guided by a learning experience designed for every '
          'beginning.',
      image: MediaRef(
        assetPath: 'assets/stitch/onboarding_1.jpg',
        semanticLabel:
            'Indian classical vocalist performing in warm heritage lighting',
        approvedForRelease: true,
      ),
    ),
    OnboardingPage(
      eyebrow: 'Guru–Shishya Parampara',
      title: 'Learn from the Wisdom of Our Gurus',
      body:
          'Build your musical foundation through guided learning, thoughtful '
          'practice and the inspiration of experienced teachers.',
      image: MediaRef(
        assetPath: 'assets/stitch/onboarding_2.jpg',
        semanticLabel:
            'A guru guiding a young student in a sunlit heritage studio',
        approvedForRelease: true,
      ),
    ),
    OnboardingPage(
      eyebrow: 'Begin Your Sadhana',
      title: 'Your Musical Journey Begins Here',
      body:
          'Whether you are discovering music for the first time or continuing '
          'a lifelong passion, find your place at SaMaVeDa.',
      image: MediaRef(
        assetPath: 'assets/stitch/onboarding_3.jpg',
        semanticLabel: 'A violinist practising in morning light',
        approvedForRelease: true,
      ),
    ),
  ];

  static const String bookDemo = 'Book a Free Demo';
  static const String explore = 'Explore SaMaVeDa';
  static const String next = 'Next';
  static const String skip = 'Skip';
  static const String ready = 'Ready';

  /// Splash mandala tile (Figma `mandala-watermark`).
  static const MediaRef splashMandala = MediaRef(
    assetPath: 'assets/reference/splash_mandala.png',
    semanticLabel: '',
  );
}
