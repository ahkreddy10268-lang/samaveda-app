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

  /// Figma body copy. It makes claims the owner has not verified yet, so it
  /// renders only where [ContentPolicy.showPendingCopy] allows (debug/review),
  /// never in profile/release builds.
  final String body;
  final MediaRef image;
}

/// Onboarding copy, verbatim from Figma (Guest › 01 — Splash & Onboarding).
///
/// Owner decision (2026-11-25): eyebrows and titles ship; body sentences are
/// review-only until verified. Artwork is Figma reference imagery, not yet
/// cleared for release.
abstract final class OnboardingContent {
  static const List<OnboardingPage> pages = <OnboardingPage>[
    OnboardingPage(
      eyebrow: 'Discovery',
      title: 'Discover the Beauty of Indian Classical Music',
      body:
          'Experience the timeless tradition of Carnatic music through guided '
          'learning from esteemed musical masters.',
      image: MediaRef(
        assetPath: 'assets/reference/onboarding_1.png',
        semanticLabel: '',
      ),
    ),
    OnboardingPage(
      eyebrow: 'Lineage & Teachers',
      title: 'Learn from Experienced Teachers',
      body:
          'Our esteemed faculty brings decades of rigorous stage performance '
          'and heritage teaching excellence directly to you.',
      image: MediaRef(
        assetPath: 'assets/reference/onboarding_2.png',
        semanticLabel: '',
      ),
    ),
    OnboardingPage(
      eyebrow: 'Join us',
      title: 'Begin Your Musical Journey',
      body:
          'Join a prestigious community of passionate traditional learners and '
          'world-class concert performers.',
      image: MediaRef(
        assetPath: 'assets/reference/onboarding_3.png',
        semanticLabel: '',
      ),
    ),
  ];

  /// Final-page actions. Figma reads "Book FREE Demo Class"; the approved
  /// wording (see GuestHomeContentSource) is used instead.
  static const String bookDemo = 'Book a Free Demo Class';
  static const String explore = 'Explore Academy';
  static const String next = 'Next';
  static const String skip = 'Skip';

  /// Splash mandala tile (Figma `mandala-watermark`).
  static const MediaRef splashMandala = MediaRef(
    assetPath: 'assets/reference/splash_mandala.png',
    semanticLabel: '',
  );
}
