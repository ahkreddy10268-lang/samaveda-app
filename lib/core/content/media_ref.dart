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
@immutable
class ContentPolicy {
  const ContentPolicy({required this.showReferenceImagery});

  /// Release: approved assets only.
  static const ContentPolicy release = ContentPolicy(
    showReferenceImagery: false,
  );

  /// Design review: Figma reference imagery is shown so the screen can be
  /// compared with the design. Never used for a store build.
  static const ContentPolicy review = ContentPolicy(showReferenceImagery: true);

  /// Debug builds review against Figma; profile/release builds do not.
  static const ContentPolicy platformDefault = kReleaseMode || kProfileMode
      ? release
      : review;

  final bool showReferenceImagery;

  /// Figma copy awaiting owner verification follows the same rule as
  /// reference imagery: shown for design review, hidden in release.
  bool get showPendingCopy => showReferenceImagery;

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
      policy.showReferenceImagery != oldWidget.policy.showReferenceImagery;
}
