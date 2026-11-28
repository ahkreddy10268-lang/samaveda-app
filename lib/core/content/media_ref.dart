import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// A replaceable image slot's source.
///
/// [approvedForRelease] stays false until the owner has verified the asset
/// and its usage rights. Unapproved assets are *references*: they render
/// only where [ContentPolicy.showReferenceImagery] allows it (debug and
/// design review), and the slot shows a neutral placeholder everywhere else.
@immutable
class MediaRef {
  const MediaRef({
    required this.assetPath,
    required this.semanticLabel,
    this.approvedForRelease = false,
  });

  final String assetPath;

  /// Describes the image for screen readers; empty means decorative.
  final String semanticLabel;
  final bool approvedForRelease;
}

/// What a build may show while content is still being verified.
///
/// | policy        | unapproved images | unverified copy (framed "Draft") |
/// |---------------|-------------------|----------------------------------|
/// | presentation  | shown             | hidden                           |
/// | review        | shown             | shown                            |
/// | release       | placeholders      | hidden                           |
///
/// Debug and profile builds present to the client; internal content review
/// is opt-in with `--dart-define=CONTENT_REVIEW=true`; store builds
/// (release mode) never show unapproved material.
@immutable
class ContentPolicy {
  const ContentPolicy({
    required this.showReferenceImagery,
    required this.showPendingCopy,
  });

  /// Client demonstrations: finished-looking screens, no draft content.
  static const ContentPolicy presentation = ContentPolicy(
    showReferenceImagery: true,
    showPendingCopy: false,
  );

  /// Internal design/content review: unverified Figma copy is shown inside
  /// a clearly marked Draft frame. Never shown to clients.
  static const ContentPolicy review = ContentPolicy(
    showReferenceImagery: true,
    showPendingCopy: true,
  );

  /// Store build: approved assets and verified copy only.
  static const ContentPolicy release = ContentPolicy(
    showReferenceImagery: false,
    showPendingCopy: false,
  );

  static const bool _reviewRequested = bool.fromEnvironment('CONTENT_REVIEW');

  static const ContentPolicy platformDefault = kReleaseMode
      ? release
      : _reviewRequested
      ? review
      : presentation;

  final bool showReferenceImagery;

  /// Whether unverified copy renders (always inside a Draft frame).
  final bool showPendingCopy;

  bool allows(MediaRef media) =>
      media.approvedForRelease || showReferenceImagery;
}

/// Provides a [ContentPolicy] to the widget tree.
class ContentPolicyScope extends InheritedWidget {
  const ContentPolicyScope({
    super.key,
    required this.policy,
    required super.child,
  });

  final ContentPolicy policy;

  static ContentPolicy of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<ContentPolicyScope>()
          ?.policy ??
      ContentPolicy.platformDefault;

  @override
  bool updateShouldNotify(ContentPolicyScope oldWidget) =>
      policy.showReferenceImagery != oldWidget.policy.showReferenceImagery ||
      policy.showPendingCopy != oldWidget.policy.showPendingCopy;
}
