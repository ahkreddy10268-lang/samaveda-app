import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/content/media_ref.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/guest_theme.dart';
import '../../../core/widgets/detail_scaffold.dart';
import '../../../core/widgets/draft_content.dart';
import '../../../core/widgets/replaceable_image.dart';
import '../data/figma_drafts.dart';

/// Figma Guest sample sections, shown only in content-review builds inside a
/// Draft frame (owner decision 2026-11-28). Each screen asks
/// [FigmaDraftViews.on] before using them; client and store builds keep
/// their honest pending states.
abstract final class FigmaDraftViews {
  // `!kReleaseMode` lets the compiler drop the sample content from store
  // builds entirely, not just hide it.
  static bool on(BuildContext context) =>
      !kReleaseMode && DraftContent.visible(context);
}

/// Circular photo that only exists inside draft sections.
class DraftAvatar extends StatelessWidget {
  const DraftAvatar(this.media, {super.key, this.size = 56});

  final MediaRef media;
  final double size;

  @override
  Widget build(BuildContext context) => ClipOval(
    child: SizedBox.square(
      dimension: size,
      child: ReplaceableImage(media: media),
    ),
  );
}

/// Rounded photo tile.
class DraftPhoto extends StatelessWidget {
  const DraftPhoto(this.media, {super.key, this.height, this.radius = 16});

  final MediaRef media;
  final double? height;
  final double radius;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: SizedBox(
      height: height,
      width: double.infinity,
      child: ReplaceableImage(media: media),
    ),
  );
}

/// Maroon quote card used by Faculty, About and Community frames.
class DraftQuoteCard extends StatelessWidget {
  const DraftQuoteCard({
    super.key,
    required this.quote,
    this.name,
    this.role,
    this.avatar,
  });

  final String quote;
  final String? name;
  final String? role;
  final MediaRef? avatar;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSpace.xl),
      decoration: BoxDecoration(
        color: scheme.primary,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            quote,
            style: text.titleMedium?.copyWith(
              color: scheme.secondary,
              fontStyle: FontStyle.italic,
              height: 1.4,
            ),
          ),
          if (name != null) ...<Widget>[
            const SizedBox(height: AppSpace.l),
            Row(
              children: <Widget>[
                if (avatar case final MediaRef a) ...<Widget>[
                  DraftAvatar(a, size: 36),
                  const SizedBox(width: AppSpace.m),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        name!,
                        style: text.labelLarge?.copyWith(
                          color: scheme.onPrimary,
                        ),
                      ),
                      if (role != null)
                        Text(
                          role!.toUpperCase(),
                          style: text.labelSmall?.copyWith(
                            color: scheme.secondary,
                            letterSpacing: 0.8,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Sand stat tile ("500+ / Devoted Students").
class DraftStat extends StatelessWidget {
  const DraftStat(this.value, this.label, {super.key});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: AppSpace.l,
        horizontal: AppSpace.s,
      ),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppTokens.of(context).cardBorder),
      ),
      child: Column(
        children: <Widget>[
          Text(value, style: text.titleLarge?.copyWith(color: scheme.primary)),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

/// Figma `screen-faculty`: quote card and the four guru rows.
class FacultyDraftList extends StatelessWidget {
  const FacultyDraftList({super.key});

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final DraftGuru lead = FigmaDrafts.faculty.first;
    return DraftContent(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          DraftQuoteCard(
            quote: FigmaDrafts.facultyQuote,
            name: lead.name,
            role: lead.shortRole,
            avatar: lead.photo,
          ),
          const SizedBox(height: AppSpace.l),
          for (final DraftGuru g in FigmaDrafts.faculty)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.m),
              child: Material(
                color: scheme.surfaceContainer,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => Navigator.of(context).push(
                    guestRoute<void>(
                      builder: (_) => FacultyProfileScreen(guru: g),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpace.l),
                    child: Row(
                      children: <Widget>[
                        DraftAvatar(g.photo),
                        const SizedBox(width: AppSpace.l),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(g.name, style: text.titleMedium),
                              Text(
                                g.role,
                                style: text.bodySmall?.copyWith(
                                  color: AppTokens.of(context).link,
                                ),
                              ),
                              Text(
                                g.years,
                                style: text.labelSmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.chevron_right, color: scheme.primary),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Figma `screen-faculty-profile` (`12652:21304`). Only Vocal teacher 2 (VT-02)
/// has profile copy in Figma; the others show their row details.
class FacultyProfileScreen extends StatelessWidget {
  const FacultyProfileScreen({super.key, required this.guru});

  final DraftGuru guru;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final DraftProfile? p = guru.profile;
    Widget section(String title) => Padding(
      padding: const EdgeInsets.only(top: AppSpace.xl, bottom: AppSpace.s),
      child: Text(title, style: text.titleLarge),
    );
    return Scaffold(
      // Keeps the back button clear of the status bar.
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: <Widget>[
            SliverToBoxAdapter(
              child: DetailHero(
                media: FigmaDrafts.profileHero,
                label: 'Teacher',
                title: guru.name,
                height: 260,
                backTooltip: 'Back',
                onBack: () => Navigator.of(context).maybePop(),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(AppSpace.l),
              sliver: SliverToBoxAdapter(
                child: DraftContent(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        '${guru.role}  •  ${p?.years ?? guru.years}',
                        style: text.bodyMedium?.copyWith(
                          color: AppTokens.of(context).link,
                        ),
                      ),
                      if (p != null) ...<Widget>[
                        const SizedBox(height: AppSpace.l),
                        DraftQuoteCard(quote: p.quote),
                        section('About'),
                        Text(p.about, style: text.bodyMedium),
                        section('Specializations'),
                        Wrap(
                          spacing: AppSpace.s,
                          runSpacing: AppSpace.s,
                          children: <Widget>[
                            for (final String s in p.specializations)
                              Chip(label: Text(s)),
                          ],
                        ),
                        section('Courses Taught'),
                        for (final (String name, String level, String weeks)
                            in p.courses)
                          Container(
                            margin: const EdgeInsets.only(bottom: AppSpace.s),
                            padding: const EdgeInsets.all(AppSpace.l),
                            decoration: BoxDecoration(
                              color: scheme.surfaceContainer,
                              borderRadius: BorderRadius.circular(AppRadius.lg),
                            ),
                            child: Row(
                              children: <Widget>[
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(name, style: text.titleMedium),
                                      Text(
                                        level,
                                        style: text.bodySmall?.copyWith(
                                          color: scheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  weeks,
                                  style: text.labelMedium?.copyWith(
                                    color: AppTokens.of(context).link,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Figma `screen-testimonials` body.
class TestimonialsDraft extends StatelessWidget {
  const TestimonialsDraft({super.key});

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final (String q, String n, String r) = FigmaDrafts.featuredTestimonial;
    return DraftContent(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          DraftQuoteCard(
            quote: q,
            name: n,
            role: r,
            avatar: FigmaDrafts.avatarTestimonial,
          ),
          const SizedBox(height: AppSpace.l),
          for (final (String quote, String name, String meta)
              in FigmaDrafts.testimonials)
            Container(
              margin: const EdgeInsets.only(bottom: AppSpace.m),
              padding: const EdgeInsets.all(AppSpace.l),
              decoration: BoxDecoration(
                color: scheme.surfaceContainer,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(quote, style: text.bodyMedium),
                  const SizedBox(height: AppSpace.s),
                  Text.rich(
                    TextSpan(
                      children: <InlineSpan>[
                        TextSpan(
                          text: '• $name',
                          style: text.labelLarge?.copyWith(
                            color: scheme.primary,
                          ),
                        ),
                        TextSpan(
                          text: '  • $meta',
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
          Row(
            children: <Widget>[
              for (final (String v, String l) in FigmaDrafts.testimonialStats)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: DraftStat(v, l),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Figma `screen-gallery` photo grid for the selected category.
class GalleryDraftGrid extends StatelessWidget {
  const GalleryDraftGrid({super.key, required this.category});

  /// 'All' or a chip label.
  final String category;

  @override
  Widget build(BuildContext context) {
    final List<MediaRef> photos = <MediaRef>[
      for (final (MediaRef m, String c) in FigmaDrafts.gallery)
        if (category == 'All' || c == category) m,
    ];
    if (photos.isEmpty) return const SizedBox.shrink();
    return DraftContent(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.xs),
        child: GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: AppSpace.s,
          crossAxisSpacing: AppSpace.s,
          childAspectRatio: 0.9,
          children: <Widget>[for (final MediaRef m in photos) DraftPhoto(m)],
        ),
      ),
    );
  }
}

/// Figma `screen-community` "Academy Moments" 3×2 photo grid.
class MomentsDraftGrid extends StatelessWidget {
  const MomentsDraftGrid({super.key, required this.onOpen});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) => DraftContent(
    child: InkWell(
      onTap: onOpen,
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.xs),
        child: GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 6,
          crossAxisSpacing: 6,
          childAspectRatio: 1.45,
          children: <Widget>[
            for (final MediaRef m in FigmaDrafts.moments)
              DraftPhoto(m, radius: 10),
          ],
        ),
      ),
    ),
  );
}

/// Figma `screen-contact-academy` details: photo, phone, email, gurukul
/// rows and office hours, exactly as drawn (they conflict with other
/// frames; see the Guest audit).
class ContactDraft extends StatelessWidget {
  const ContactDraft({super.key});

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final Color gold = AppTokens.of(context).link;
    Widget card(IconData icon, String label, String value) => Container(
      margin: const EdgeInsets.only(bottom: AppSpace.m),
      padding: const EdgeInsets.all(AppSpace.l),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(icon, size: 18, color: scheme.primary),
          ),
          const SizedBox(width: AppSpace.m),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label.toUpperCase(),
                style: text.labelSmall?.copyWith(color: gold),
              ),
              Text(value, style: text.titleSmall),
            ],
          ),
        ],
      ),
    );
    return DraftContent(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          DraftPhoto(FigmaDrafts.contactEntrance, height: 130),
          const SizedBox(height: AppSpace.l),
          card(Icons.call_outlined, 'Phone Support', FigmaDrafts.phone),
          card(Icons.mail_outline, 'Email Address', FigmaDrafts.email),
          const SizedBox(height: AppSpace.s),
          Text('Our branches', style: text.titleLarge),
          const SizedBox(height: AppSpace.m),
          for (final (String name, String address) in FigmaDrafts.gurukuls)
            Container(
              margin: const EdgeInsets.only(bottom: AppSpace.s),
              padding: const EdgeInsets.all(AppSpace.l),
              decoration: BoxDecoration(
                color: scheme.surfaceContainer,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(name, style: text.titleMedium),
                        Text(
                          address,
                          style: text.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: scheme.primary),
                ],
              ),
            ),
          const SizedBox(height: AppSpace.m),
          Container(
            padding: const EdgeInsets.all(AppSpace.l),
            decoration: BoxDecoration(
              color: scheme.surfaceContainer,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Column(
              children: <Widget>[
                Text(
                  'ACADEMY OFFICE HOURS',
                  style: text.labelSmall?.copyWith(color: gold),
                ),
                const SizedBox(height: AppSpace.xs),
                Text(FigmaDrafts.officeHours.$1, style: text.titleLarge),
                Text(FigmaDrafts.officeHours.$2, style: text.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Figma `screen-privacy-terms` Privacy Policy text.
class PrivacyDraft extends StatelessWidget {
  const PrivacyDraft({super.key});

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return DraftContent(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.s),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('Privacy Policy', style: text.headlineSmall),
            Text(
              FigmaDrafts.privacyUpdated,
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
            for (final (String h, String b) in FigmaDrafts.privacy) ...<Widget>[
              const SizedBox(height: AppSpace.l),
              Text(h, style: text.titleLarge),
              const SizedBox(height: AppSpace.xs),
              Text(b, style: text.bodyMedium),
            ],
          ],
        ),
      ),
    );
  }
}
