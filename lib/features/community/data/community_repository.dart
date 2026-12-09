import 'package:flutter/foundation.dart';

import '../../../core/content/audience.dart';
import '../../../core/content/media_ref.dart';
import '../domain/community_post.dart';

/// Guest-facing community feed: PUBLIC posts only.
///
/// Student-only and alumni-only groups, member profiles and conversations
/// are deliberately not part of this interface; they belong to a separate
/// authenticated source for the future Student and Parent experiences.
abstract interface class PublicCommunityRepository {
  Future<List<CommunityPost>> publicFeed();
}

/// Community content bundled with the app (no backend yet).
class BundledCommunityRepository implements PublicCommunityRepository {
  const BundledCommunityRepository([this.posts = CommunityCatalog.posts]);

  final List<CommunityPost> posts;

  @override
  Future<List<CommunityPost>> publicFeed() async => <CommunityPost>[
    for (final CommunityPost p in posts)
      if (p.audience == Audience.public) p,
  ];
}

/// Community content. Nothing is approved yet, so client builds show the
/// Community empty state. These are Figma samples (Guest › Community Hub)
/// kept unverified for design review only: the named students, recital and
/// quote are not academy records, and publishing any real equivalent needs
/// the person's (or a guardian's) consent.
abstract final class CommunityCatalog {
  // Samples are compiled out of release builds, not only hidden.
  static const List<CommunityPost> posts = kReleaseMode
      ? <CommunityPost>[]
      : <CommunityPost>[
          CommunityPost(
            id: 'figma-recital-violin',
            kind: CommunityPostKind.recital,
            title: "Testchild Five's Violin Solo",
            body: 'Raaga Kalyani • Talam Adi',
            // Figma reference photo: review builds only (unverified post).
            image: MediaRef(
              assetPath: 'assets/reference/figma/recital_violin.jpg',
              semanticLabel: '',
            ),
          ),
          CommunityPost(
            id: 'figma-recital-vocal',
            kind: CommunityPostKind.recital,
            title: "Testparent Nine's Vocal Debut",
            body: 'Raaga Bhairavi • Varnam',
            // Figma reference photo: review builds only (unverified post).
            image: MediaRef(
              assetPath: 'assets/reference/figma/recital_vocal.jpg',
              semanticLabel: '',
            ),
          ),
          CommunityPost(
            id: 'figma-testimonial-vocal',
            kind: CommunityPostKind.testimonial,
            title: 'Testchild Twenty',
            body:
                "Under my Vocal teacher's instruction, my understanding of classical "
                'raaga structures transformed completely. Truly a sacred '
                'experience.',
            attribution: 'Vocal Student • 2 Years',
            // Figma reference photo: review builds only (unverified post).
            image: MediaRef(
              assetPath: 'assets/reference/figma/avatar_harika.jpg',
              semanticLabel: '',
            ),
          ),
        ];
}
