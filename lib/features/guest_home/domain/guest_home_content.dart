import 'package:flutter/foundation.dart';

import '../../../core/content/media_ref.dart';

/// Everything Guest Home displays. Widgets receive this; they hold no copy.
///
/// Rule: an item is shown only if it has been verified by the academy.
/// Unverified marketing claims, faculty and credentials are not modelled as
/// "hidden" data — they are simply absent until verified, so they cannot
/// leak into a build.
@immutable
class GuestHomeContent {
  const GuestHomeContent({
    required this.brandName,
    required this.hero,
    required this.featuredCourses,
    this.highlights = const <Highlight>[],
    this.faculty = const <FacultyMember>[],
    this.logo,
  });

  /// Official app name.
  final String brandName;

  /// Final logo; null keeps the placeholder mark in the logo slot.
  final MediaRef? logo;
  final HeroContent hero;
  final List<CourseSummary> featuredCourses;

  /// "Why choose" rows. Empty until each claim is verified.
  final List<Highlight> highlights;

  /// Empty until names, portraits and credentials are verified.
  final List<FacultyMember> faculty;
}

@immutable
class HeroContent {
  const HeroContent({
    required this.eyebrow,
    required this.title,
    required this.ctaLabel,
    this.image,
  });

  final String eyebrow;
  final String title;
  final String ctaLabel;
  final MediaRef? image;
}

@immutable
class CourseSummary {
  const CourseSummary({
    required this.id,
    required this.title,
    this.description,
    this.image,
  });

  final String id;
  final String title;

  /// Null until the owner approves course copy.
  final String? description;
  final MediaRef? image;
}

/// Which icon a highlight uses (mapped to an asset in the widget layer).
enum HighlightIcon { star, curriculum }

@immutable
class Highlight {
  const Highlight({
    required this.title,
    required this.body,
    required this.icon,
  });

  final String title;
  final String body;
  final HighlightIcon icon;
}

@immutable
class FacultyMember {
  const FacultyMember({
    required this.id,
    required this.name,
    required this.role,
    this.portrait,
  });

  final String id;
  final String name;
  final String role;

  /// Null keeps the placeholder in the portrait slot.
  final MediaRef? portrait;
}
