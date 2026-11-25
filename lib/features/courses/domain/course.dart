import 'package:flutter/foundation.dart';

import '../../../core/content/media_ref.dart';

/// An approved course. Only [id], [name] and the image slots are verified;
/// everything the Figma designs add is held in [draft] until the owner
/// approves it, and renders only in review builds inside a "Draft" frame.
@immutable
class Course {
  const Course({
    required this.id,
    required this.name,
    required this.cardImage,
    required this.heroImage,
    this.draft,
  });

  /// Stable id shared with Guest Home's featured courses.
  final String id;

  /// Approved course name: "Vocal", "Violin" or "Keyboard".
  final String name;
  final MediaRef cardImage;
  final MediaRef heroImage;
  final CourseDraft? draft;
}

/// Unverified Figma copy for one course. Not academy fact.
@immutable
class CourseDraft {
  const CourseDraft({
    required this.heroLabel,
    required this.title,
    required this.level,
    required this.summary,
    required this.duration,
    required this.overview,
    required this.outcomes,
    required this.modules,
    required this.facts,
    this.verified = false,
  });

  /// Set true once the academy confirms this copy; it then renders as
  /// normal content in every build.
  final bool verified;

  final String heroLabel;
  final String title;
  final String level;
  final String summary;
  final String duration;
  final String overview;
  final List<String> outcomes;
  final List<CourseModule> modules;
  final List<CourseFact> facts;
}

@immutable
class CourseModule {
  const CourseModule(this.name, this.weeks, this.summary);

  final String name;
  final String weeks;
  final String summary;
}

@immutable
class CourseFact {
  const CourseFact(this.label, this.value);

  final String label;
  final String value;
}
