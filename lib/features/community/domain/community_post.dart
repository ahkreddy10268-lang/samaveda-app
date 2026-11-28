import 'package:flutter/foundation.dart';

import '../../../core/content/audience.dart';
import '../../../core/content/media_ref.dart';

/// Kinds of community content, each a Community Hub section.
enum CommunityPostKind { announcement, recital, moment, testimonial }

/// One piece of community content. Publishing needs [verified] (and, for
/// anything naming a student or quoting someone, their documented consent).
@immutable
class CommunityPost {
  const CommunityPost({
    required this.id,
    required this.kind,
    required this.title,
    this.body,
    this.attribution,
    this.audience = Audience.public,
    this.verified = false,
    this.image,
    this.eventId,
  });

  final String id;
  final CommunityPostKind kind;
  final String title;
  final String? body;

  /// Who said or performed it, e.g. "Vocal Student • 2 Years".
  final String? attribution;
  final Audience audience;
  final bool verified;
  final MediaRef? image;

  /// Related public event, linked from the post.
  final String? eventId;
}
