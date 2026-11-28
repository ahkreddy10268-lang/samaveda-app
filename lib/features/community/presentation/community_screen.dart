import 'package:material_ui/material_ui.dart';

import '../../../core/content/media_ref.dart';
import '../../guest/screens/figma_draft_views.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/async_content.dart';
import '../../../core/widgets/brand_backdrop.dart';
import '../../../core/widgets/brand_page.dart';
import '../../../core/widgets/draft_content.dart';
import '../../../core/widgets/replaceable_image.dart';
import '../../../core/widgets/section_header.dart';
import '../../events/data/event_repository.dart';
import '../../events/domain/academy_event.dart';
import '../../events/presentation/widgets/event_card.dart';
import '../data/community_repository.dart';
import '../domain/community_post.dart';

/// Public Community Hub (Figma `screen-community`, node 12652:21543).
///
/// Sections: announcements, featured recitals, upcoming public events and
/// testimonials — each built from PUBLIC, published content only. Nothing
/// is published yet, so client builds show the empty state plus the
/// members-only card that points students and alumni to sign-in.
class CommunityScreen extends StatelessWidget {
  const CommunityScreen({
    super.key,
    this.onBookDemo,
    this.onEventSelected,
    this.onViewEvents,
    this.onOpenMoments,
    this.repository = const BundledCommunityRepository(),
    this.events = const BundledEventRepository(),
    this.today,
  });

  final VoidCallback? onBookDemo;
  final ValueChanged<AcademyEvent>? onEventSelected;
  final VoidCallback? onViewEvents;

  /// Figma "Academy Moments" tile → `screen-gallery` (D74).
  final VoidCallback? onOpenMoments;
  final PublicCommunityRepository repository;
  final EventRepository events;
  final DateTime? today;

  static const String membersTitle = 'Student & alumni groups';

  Future<(List<CommunityPost>, List<AcademyEvent>)> _load() async =>
      (await repository.publicFeed(), await events.publicEvents());

  @override
  Widget build(BuildContext context) => BrandPage(
    title: 'Community Hub',
    subtitle: 'Explore life, performance & student devotion.',
    children: <Widget>[
      if (onOpenMoments case final VoidCallback moments
          when FigmaDraftViews.on(context)) ...<Widget>[
        // Content-review builds: the Figma photo grid as a Draft.
        const SizedBox(height: AppSpace.xl),
        const SectionHeader(title: 'Academy Moments'),
        const SizedBox(height: AppSpace.m),
        MomentsDraftGrid(onOpen: moments),
      ] else if (onOpenMoments case final VoidCallback moments) ...<Widget>[
        const SizedBox(height: AppSpace.xl),
        Material(
          color: Theme.of(context).colorScheme.primary,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            onTap: moments,
            child: Padding(
              padding: const EdgeInsets.all(AppSpace.xl),
              child: Row(
                children: <Widget>[
                  Icon(
                    Icons.photo_library_outlined,
                    color: AppTokens.of(context).onHero,
                  ),
                  const SizedBox(width: AppSpace.m),
                  Expanded(
                    child: Text(
                      'Academy Moments',
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(color: AppTokens.of(context).onHero),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    color: AppTokens.of(context).onHero,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
      AsyncContent<(List<CommunityPost>, List<AcademyEvent>)>(
        load: _load,
        builder: _content,
      ),
      const _MembersCard(),
    ],
  );

  Widget _content(
    BuildContext context,
    (List<CommunityPost>, List<AcademyEvent>) data,
  ) {
    final (List<CommunityPost> feed, List<AcademyEvent> allEvents) = data;
    List<CommunityPost> of(CommunityPostKind k) => <CommunityPost>[
      for (final CommunityPost p in feed)
        if (p.kind == k && DraftContent.visible(context, verified: p.verified))
          p,
    ];
    final DateTime now = today ?? DateTime.now();
    final List<AcademyEvent> upcoming = <AcademyEvent>[
      for (final AcademyEvent e in allEvents)
        if (e.isUpcoming(now) &&
            DraftContent.visible(context, verified: e.verified))
          e,
    ].take(2).toList();
    final List<CommunityPost> news = of(CommunityPostKind.announcement);
    final List<CommunityPost> recitals = of(CommunityPostKind.recital);
    final List<CommunityPost> quotes = of(CommunityPostKind.testimonial);

    if (news.isEmpty &&
        recitals.isEmpty &&
        quotes.isEmpty &&
        upcoming.isEmpty) {
      return BrandEmptyState(
        icon: Icons.groups_outlined,
        title: 'Community highlights coming soon',
        message:
            'Public highlights from SaMaVeDa Music Academy will be shared '
            'here.',
        actionLabel: onBookDemo == null ? null : 'Book a Free Demo Class',
        onAction: onBookDemo,
        demoAction: true,
        secondaryLabel: onViewEvents == null ? null : 'See Events',
        onSecondary: onViewEvents,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (news.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpace.xxl),
          const SectionHeader(title: 'Announcements'),
          for (final CommunityPost p in news) _Announcement(post: p),
        ],
        if (recitals.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpace.xxl),
          const SectionHeader(title: 'Featured Recitals'),
          const SizedBox(height: AppSpace.m),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                for (int i = 0; i < recitals.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpace.m),
                    child: _Recital(post: recitals[i], seed: i),
                  ),
              ],
            ),
          ),
        ],
        // With "SEE ALL" wired the section always shows, so past events
        // stay reachable when none are upcoming.
        if (upcoming.isNotEmpty || onViewEvents != null) ...<Widget>[
          const SizedBox(height: AppSpace.xxl),
          SectionHeader(
            title: 'Upcoming Sabhas & Events',
            action: onViewEvents == null
                ? null
                : TextButton(
                    onPressed: onViewEvents,
                    style: TextButton.styleFrom(
                      foregroundColor: AppTokens.of(context).link,
                      minimumSize: const Size(48, 48),
                    ),
                    child: const Text(
                      'SEE ALL',
                      semanticsLabel: 'See all events',
                    ),
                  ),
          ),
          for (final AcademyEvent e in upcoming)
            EventCard(event: e, onTap: () => onEventSelected?.call(e)),
          if (upcoming.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpace.s),
              child: Text(
                'No upcoming events yet. See all for past sabhas and events.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
        for (final CommunityPost q in quotes) ...<Widget>[
          const SizedBox(height: AppSpace.xxl),
          _Testimonial(post: q),
        ],
      ],
    );
  }
}

class _Announcement extends StatelessWidget {
  const _Announcement({required this.post});

  final CommunityPost post;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final String? body = post.body;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.m),
      child: DraftContent(
        verified: post.verified,
        child: Container(
          padding: const EdgeInsets.all(AppSpace.l),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainer,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(post.title, style: text.titleMedium?.copyWith(fontSize: 18)),
              if (body != null) ...<Widget>[
                const SizedBox(height: AppSpace.xs),
                Text(body, style: text.bodySmall),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Figma "Featured Student Recitals" card: visual, title, raga line.
class _Recital extends StatelessWidget {
  const _Recital({required this.post, required this.seed});

  final CommunityPost post;
  final int seed;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final String? body = post.body;
    // Fixed width outside the Draft frame: the row scrolls horizontally.
    return SizedBox(
      width: 180,
      child: DraftContent(
        verified: post.verified,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: ColoredBox(
            color: Theme.of(context).colorScheme.surfaceContainer,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SizedBox(
                  height: 110,
                  child: post.image == null
                      ? BrandBackdrop(seed: seed + 3)
                      : ReplaceableImage(media: post.image),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppSpace.m),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(post.title, style: text.titleMedium),
                      if (body != null)
                        Text(
                          body,
                          style: text.bodySmall?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Figma maroon quote card.
class _Testimonial extends StatelessWidget {
  const _Testimonial({required this.post});

  final CommunityPost post;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final AppTokens tokens = AppTokens.of(context);
    final String? attribution = post.attribution;
    return DraftContent(
      verified: post.verified,
      child: Container(
        padding: const EdgeInsets.all(AppSpace.xl),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary,
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              '"${post.body}"',
              style: text.titleMedium?.copyWith(
                color: tokens.iconOnBrand,
                fontStyle: FontStyle.italic,
                fontWeight: FontWeight.w600,
                fontSize: 17,
              ),
            ),
            const SizedBox(height: AppSpace.l),
            Row(
              children: <Widget>[
                if (post.image case final MediaRef avatar) ...<Widget>[
                  ClipOval(
                    child: SizedBox.square(
                      dimension: 36,
                      child: ReplaceableImage(media: avatar),
                    ),
                  ),
                  const SizedBox(width: AppSpace.m),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        post.title,
                        style: text.labelLarge?.copyWith(color: tokens.onHero),
                      ),
                      if (attribution != null)
                        Text(
                          attribution.toUpperCase(),
                          style: text.labelSmall?.copyWith(
                            color: tokens.iconOnBrand,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Restricted areas, named but never shown to guests.
class _MembersCard extends StatelessWidget {
  const _MembersCard();

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.xl),
      child: Semantics(
        container: true,
        child: Container(
          padding: const EdgeInsets.all(AppSpace.l),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: scheme.surfaceContainer, width: 1.5),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(Icons.lock_outline, color: scheme.secondary),
              const SizedBox(width: AppSpace.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(CommunityScreen.membersTitle, style: text.titleMedium),
                    const SizedBox(height: AppSpace.xs),
                    Text(
                      'Groups for enrolled students and alumni are '
                      'available to members after sign-in.',
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
