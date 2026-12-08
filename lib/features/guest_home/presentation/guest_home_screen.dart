import 'package:material_ui/material_ui.dart';

import '../../../core/content/media_ref.dart';
import '../../../core/content/pending.dart';
import '../../../core/platform/external_links.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/brand_lockup.dart';
import '../../../core/widgets/replaceable_image.dart';
import '../../branches/data/branch_catalog.dart';
import '../../branches/domain/branch.dart';
import '../../courses/data/course_catalog.dart';
import '../../courses/domain/course.dart';
import '../../guest/data/figma_drafts.dart';
import '../../guest/screens/figma_draft_views.dart';
import '../domain/guest_home_content.dart';
import 'widgets/highlight_row.dart';

/// Guest Home (Figma "SaMaVeDa — Guest Home", node `12710:1639`, D77),
/// in the app's ivory/maroon/gold theme.
///
/// Section order follows the frame: header with Portal, hero card, trust
/// strip, ethos quote, Core Disciplines, Why Study, Shruti & Tala Riyaz
/// tool, Our Five Branches, Baithak card, Begin Your Musical Journey.
/// Courses and branches are the confirmed catalogues (3 courses, 5
/// Hyderabad branches), not the frame's Bengaluru samples. Unconfirmed
/// claims render only in content-review builds; everyone else sees the
/// verified facts in the same places.
class GuestHomeScreen extends StatelessWidget {
  const GuestHomeScreen({
    super.key,
    required this.content,
    required this.onBookDemo,
    required this.onViewAllCourses,
    required this.onCourseSelected,
    this.onOpenFaculty,
    this.onSignIn,
    this.onBranchSelected,
    this.onOpenEvents,
  });

  final GuestHomeContent content;
  final VoidCallback onBookDemo;
  final VoidCallback onViewAllCourses;
  final ValueChanged<CourseSummary> onCourseSelected;

  /// Kept for callers; the frame has no faculty section.
  final VoidCallback? onOpenFaculty;

  /// Header "Portal" and profile buttons (sign-in).
  final VoidCallback? onSignIn;
  final ValueChanged<Branch>? onBranchSelected;

  /// Baithak card action (review builds).
  final VoidCallback? onOpenEvents;

  static const String portalLabel = 'Portal';
  static const String heroTitle = _Hero.title;

  @override
  Widget build(BuildContext context) {
    final bool draft = FigmaDraftViews.on(context);
    return CustomScrollView(
      slivers: <Widget>[
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.l,
            AppSpace.s,
            AppSpace.l,
            AppSpace.x4l,
          ),
          sliver: SliverList.list(
            children: <Widget>[
              _Header(brand: content, onSignIn: onSignIn),
              const SizedBox(height: AppSpace.l),
              _Hero(content: content, draft: draft, onBookDemo: onBookDemo),
              const SizedBox(height: AppSpace.l),
              _TrustStrip(draft: draft),
              if (draft) ...<Widget>[
                const SizedBox(height: AppSpace.l),
                const _Ethos(),
              ],
              const SizedBox(height: AppSpace.x3l),
              _Heading(
                key: const ValueKey<String>('section-featured-courses'),
                eyebrow: 'TRADITION & RIGOR',
                title: 'Core Disciplines',
                actionLabel: 'Curriculum',
                onAction: onViewAllCourses,
              ),
              const SizedBox(height: AppSpace.l),
              for (final CourseSummary c in content.featuredCourses)
                _DisciplineCard(
                  summary: c,
                  draft: draft,
                  onTap: () => onCourseSelected(c),
                ),
              const SizedBox(height: AppSpace.xxl),
              _WhyStudy(
                key: const ValueKey<String>('section-highlights'),
                brand: content,
                draft: draft,
              ),
              const SizedBox(height: AppSpace.x3l),
              _RiyazTool(draft: draft),
              const SizedBox(height: AppSpace.x3l),
              const _Heading(
                eyebrow: 'HYDERABAD BRANCHES',
                title: 'Our Five Branches',
                trailing: 'In-Person',
              ),
              const SizedBox(height: AppSpace.l),
              _Branches(onSelected: onBranchSelected),
              if (draft) ...<Widget>[
                const SizedBox(height: AppSpace.xxl),
                _Baithak(onOpen: onOpenEvents),
              ],
              const SizedBox(height: AppSpace.xxl),
              _BeginJourney(
                draft: draft,
                ctaLabel: content.hero.ctaLabel,
                onBookDemo: onBookDemo,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.brand, required this.onSignIn});

  final GuestHomeContent brand;
  final VoidCallback? onSignIn;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final VoidCallback? signIn = onSignIn;
    return Row(
      children: <Widget>[
        Expanded(
          child: BrandLockup(
            name: brand.brandName,
            color: scheme.primary,
            logo: brand.logo,
          ),
        ),
        if (signIn != null) ...<Widget>[
          OutlinedButton.icon(
            onPressed: signIn,
            icon: const Icon(Icons.lock_outline, size: 16),
            label: const Text(GuestHomeScreen.portalLabel),
            style: OutlinedButton.styleFrom(
              foregroundColor: scheme.primary,
              backgroundColor: scheme.surfaceContainer,
              side: BorderSide.none,
              minimumSize: const Size(0, 40),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
          ),
          const SizedBox(width: AppSpace.s),
          IconButton.filled(
            tooltip: 'Sign in',
            onPressed: signIn,
            style: IconButton.styleFrom(backgroundColor: scheme.primary),
            icon: Icon(Icons.person_outline, color: scheme.onPrimary),
          ),
        ],
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.content,
    required this.draft,
    required this.onBookDemo,
  });

  final GuestHomeContent content;
  final bool draft;
  final VoidCallback onBookDemo;

  static const String title =
      'Immerse in the Timeless Discipline of Indian Classical Music';

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final AppTokens tokens = AppTokens.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpace.xl),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            scheme.primary,
            Color.lerp(scheme.primary, Colors.black, 0.35)!,
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (draft) ...<Widget>[
            Align(
              alignment: Alignment.centerLeft,
              child: _Chip(FigmaDrafts.homeEyebrow, onDark: true),
            ),
            const SizedBox(height: AppSpace.l),
          ],
          Semantics(
            header: true,
            child: Text(
              title,
              style: text.displaySmall?.copyWith(
                color: tokens.onHero,
                fontSize: 28,
              ),
            ),
          ),
          if (draft) ...<Widget>[
            const SizedBox(height: AppSpace.m),
            Text(
              FigmaDrafts.homeBody,
              style: text.bodyMedium?.copyWith(color: tokens.onHero),
            ),
          ],
          const SizedBox(height: AppSpace.xl),
          FilledButton.icon(
            onPressed: onBookDemo,
            icon: const Icon(Icons.event_available_outlined, size: 18),
            label: Text(content.hero.ctaLabel),
            style: FilledButton.styleFrom(
              backgroundColor: tokens.ctaBackground,
              foregroundColor: tokens.ctaForeground,
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
          ),
          if (draft) ...<Widget>[
            const SizedBox(height: AppSpace.m),
            Text(
              FigmaDrafts.homeNote,
              textAlign: TextAlign.center,
              style: text.bodySmall?.copyWith(color: tokens.onHero),
            ),
          ],
        ],
      ),
    );
  }
}

/// Three-up strip under the hero.
class _TrustStrip extends StatelessWidget {
  const _TrustStrip({required this.draft});

  final bool draft;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final List<(IconData, String, String)> items = draft
        ? <(IconData, String, String)>[
            for (final (int i, (String a, String b))
                in FigmaDrafts.homeTrust.indexed)
              (
                <IconData>[
                  Icons.verified_outlined,
                  Icons.location_city_outlined,
                  Icons.music_note_outlined,
                ][i],
                a,
                b,
              ),
          ]
        : <(IconData, String, String)>[
            (
              Icons.library_music_outlined,
              '3 COURSES',
              'Vocal, Violin, Keyboard',
            ),
            (Icons.location_city_outlined, '5 BRANCHES', 'Across Hyderabad'),
            (Icons.event_available_outlined, 'FREE DEMO', 'Class'),
          ];
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: AppSpace.l,
        horizontal: AppSpace.s,
      ),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          for (final (IconData icon, String a, String b) in items)
            Expanded(
              child: Column(
                children: <Widget>[
                  Icon(icon, color: scheme.secondary, size: 22),
                  const SizedBox(height: AppSpace.xs),
                  Text(
                    a,
                    textAlign: TextAlign.center,
                    style: text.labelSmall?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                  Text(
                    b,
                    textAlign: TextAlign.center,
                    style: text.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Ethos extends StatelessWidget {
  const _Ethos();

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSpace.xl),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppTokens.of(context).cardBorder),
      ),
      child: Column(
        children: <Widget>[
          Icon(Icons.auto_stories_outlined, color: scheme.secondary),
          const SizedBox(height: AppSpace.m),
          Text(
            FigmaDrafts.homeEthos,
            textAlign: TextAlign.center,
            style: text.titleLarge?.copyWith(
              color: scheme.primary,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: AppSpace.m),
          Text(
            'SaMaVeDa Music Academy ethos',
            style: text.labelSmall?.copyWith(
              color: AppTokens.of(context).link,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }
}

/// Eyebrow + Cormorant title, with an optional link or trailing caption.
class _Heading extends StatelessWidget {
  const _Heading({
    super.key,
    required this.eyebrow,
    required this.title,
    this.actionLabel,
    this.onAction,
    this.trailing,
  });

  final String eyebrow;
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final Color gold = AppTokens.of(context).link;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Decorative kicker; screen readers hear the title alone.
              ExcludeSemantics(
                child: Text(
                  eyebrow,
                  style: text.labelSmall?.copyWith(
                    color: gold,
                    letterSpacing: 1,
                  ),
                ),
              ),
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: text.displaySmall?.copyWith(
                    fontSize: 28,
                    color: scheme.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (onAction case final VoidCallback go)
          TextButton.icon(
            onPressed: go,
            iconAlignment: IconAlignment.end,
            icon: const Icon(Icons.north_east, size: 14),
            label: Text(actionLabel ?? ''),
            style: TextButton.styleFrom(
              foregroundColor: gold,
              minimumSize: const Size(48, 48),
            ),
          )
        else if (trailing case final String t)
          // Own node so the heading is announced on its own.
          Semantics(
            container: true,
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.s),
              child: Text(
                t,
                style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ),
          ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.label, {this.onDark = false});

  final String label;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s, vertical: 3),
      decoration: BoxDecoration(
        color: onDark
            ? scheme.secondary.withValues(alpha: 0.25)
            : scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: onDark ? scheme.secondary : scheme.primary,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

/// Figma "Core Disciplines" card: photo with labels, title, description,
/// tags and an Explore button.
class _DisciplineCard extends StatelessWidget {
  const _DisciplineCard({
    required this.summary,
    required this.draft,
    required this.onTap,
  });

  final CourseSummary summary;
  final bool draft;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final Course? course = CourseCatalog.byId(summary.id);
    final (String, String, String, List<String>)? figma = draft
        ? FigmaDrafts.homeCourses[summary.id]
        : null;
    final String? description = draft
        ? (figma?.$3 ?? course?.draft?.summary)
        : null;
    final MediaRef? image = summary.image ?? course?.cardImage;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.l),
      child: Material(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SizedBox(
                height: 150,
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    ReplaceableImage(media: image),
                    if (figma != null)
                      Positioned(
                        left: AppSpace.m,
                        right: AppSpace.m,
                        bottom: AppSpace.m,
                        child: Row(
                          children: <Widget>[
                            Flexible(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpace.s,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: Text(
                                  figma.$1,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: text.labelSmall?.copyWith(
                                    color: scheme.primary,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpace.s),
                            Expanded(
                              child: Text(
                                figma.$2,
                                textAlign: TextAlign.end,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: text.labelSmall?.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpace.l),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      summary.title,
                      style: text.titleLarge?.copyWith(
                        fontSize: 24,
                        color: scheme.primary,
                      ),
                    ),
                    if (description != null) ...<Widget>[
                      const SizedBox(height: AppSpace.s),
                      Text(
                        description,
                        style: text.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    if (figma != null && figma.$4.isNotEmpty) ...<Widget>[
                      const SizedBox(height: AppSpace.m),
                      Wrap(
                        spacing: AppSpace.s,
                        runSpacing: AppSpace.s,
                        children: <Widget>[
                          for (final String t in figma.$4)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpace.s,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.sm,
                                ),
                              ),
                              child: Text(
                                t,
                                style: text.labelSmall?.copyWith(
                                  color: scheme.primary,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                    const SizedBox(height: AppSpace.l),
                    SizedBox(
                      width: double.infinity,
                      child: TextButton.icon(
                        onPressed: onTap,
                        iconAlignment: IconAlignment.end,
                        icon: const Icon(Icons.arrow_forward, size: 16),
                        label: Text('Explore ${summary.title}'),
                        style: TextButton.styleFrom(
                          foregroundColor: scheme.primary,
                          backgroundColor: scheme.surface,
                          minimumSize: const Size.fromHeight(44),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                        ),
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

/// "Why Study at SaMaVeDa": the frame's three points in review builds; the
/// verified highlights everywhere else.
class _WhyStudy extends StatelessWidget {
  const _WhyStudy({super.key, required this.brand, required this.draft});

  final GuestHomeContent brand;
  final bool draft;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final List<IconData> icons = <IconData>[
      Icons.school_outlined,
      Icons.groups_outlined,
      Icons.self_improvement_outlined,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const _Heading(
          eyebrow: 'UNCOMPROMISING QUALITY',
          title: 'Why Study at SaMaVeDa',
        ),
        const SizedBox(height: AppSpace.l),
        if (draft)
          for (final (int i, (String t, String b))
              in FigmaDrafts.homeWhy.indexed)
            Container(
              margin: const EdgeInsets.only(bottom: AppSpace.m),
              padding: const EdgeInsets.all(AppSpace.l),
              decoration: BoxDecoration(
                color: scheme.surfaceContainer,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: scheme.primary,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Icon(icons[i % 3], color: scheme.onPrimary),
                  ),
                  const SizedBox(width: AppSpace.l),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          t,
                          style: text.titleLarge?.copyWith(
                            color: scheme.primary,
                          ),
                        ),
                        const SizedBox(height: AppSpace.xs),
                        Text(
                          b,
                          style: text.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
        else
          for (final Highlight h in brand.highlights)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.m),
              child: HighlightRow(highlight: h),
            ),
      ],
    );
  }
}

/// Figma "Shruti & Tala Riyaz Tool": pick a tonic (with its kattai) and tap
/// through the eight beats of Adi Tala (laghu 1–4, dhrutam 5–6 and 7–8).
class _RiyazTool extends StatefulWidget {
  const _RiyazTool({required this.draft});

  final bool draft;

  @override
  State<_RiyazTool> createState() => _RiyazToolState();
}

class _RiyazToolState extends State<_RiyazTool> {
  static const List<(String, String)> _pitches = <(String, String)>[
    ('C', '1'),
    ('C#', '1.5'),
    ('D', '2'),
    ('D#', '2.5'),
    ('G', '5'),
  ];
  int _pitch = 1;
  int _beat = 0;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final (String note, String kattai) = _pitches[_pitch];
    Widget panel(Widget child) => Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpace.l),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: child,
    );
    return Container(
      padding: const EdgeInsets.all(AppSpace.l),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.graphic_eq, color: scheme.primary),
              const SizedBox(width: AppSpace.s),
              Expanded(
                child: Text(
                  'Shruti & Tala Riyaz Tool',
                  style: text.titleLarge?.copyWith(color: scheme.primary),
                ),
              ),
              const _Chip('INTERACTIVE'),
            ],
          ),
          if (widget.draft) ...<Widget>[
            const SizedBox(height: AppSpace.s),
            Text(
              FigmaDrafts.homeRiyaz,
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
          const SizedBox(height: AppSpace.l),
          panel(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'Tonic Pitch (Adhara Shadjam)',
                        style: text.bodySmall,
                      ),
                    ),
                    const SizedBox(width: AppSpace.s),
                    Flexible(
                      child: Text(
                        '$note (Kattai $kattai)',
                        textAlign: TextAlign.end,
                        style: text.titleLarge?.copyWith(color: scheme.primary),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.m),
                Row(
                  children: <Widget>[
                    for (int i = 0; i < _pitches.length; i++)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: ChoiceChip(
                            label: Center(child: Text(_pitches[i].$1)),
                            selected: i == _pitch,
                            showCheckmark: false,
                            onSelected: (_) => setState(() => _pitch = i),
                            labelStyle: text.labelMedium?.copyWith(
                              color: i == _pitch
                                  ? scheme.onPrimary
                                  : scheme.primary,
                            ),
                            selectedColor: scheme.primary,
                            backgroundColor: scheme.surfaceContainer,
                            side: BorderSide.none,
                            padding: EdgeInsets.zero,
                            labelPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.m),
          panel(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: AppSpace.s,
                  children: <Widget>[
                    Text('Adi Tala Cycle (8 Aksharas)', style: text.bodySmall),
                    Text(
                      'Chatusra Nadai',
                      style: text.labelSmall?.copyWith(
                        color: AppTokens.of(context).link,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.m),
                Row(
                  children: <Widget>[
                    for (int b = 0; b < 8; b++)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: Semantics(
                            button: true,
                            selected: b == _beat,
                            label: 'Beat ${b + 1}',
                            child: InkWell(
                              onTap: () => setState(() => _beat = b),
                              borderRadius: BorderRadius.circular(6),
                              child: Container(
                                height: 36,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: b == _beat
                                      ? scheme.primary
                                      : b >= 4 && b.isEven
                                      ? scheme.secondary.withValues(alpha: 0.35)
                                      : scheme.surfaceContainer,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: ExcludeSemantics(
                                  child: Text(
                                    '${b + 1}',
                                    style: text.labelMedium?.copyWith(
                                      color: b == _beat
                                          ? scheme.onPrimary
                                          : scheme.primary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpace.s),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: AppSpace.s,
                  children: <Widget>[
                    for (final String l in const <String>[
                      'Laghu (1-4)',
                      'Dhrutam (5-6)',
                      'Dhrutam (7-8)',
                    ])
                      Text(
                        l,
                        style: text.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The five confirmed branches: three full cards, then two half cards.
class _Branches extends StatelessWidget {
  const _Branches({required this.onSelected});

  final ValueChanged<Branch>? onSelected;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final List<Branch> all = BranchCatalog.listingOrder;
    final bool review = FigmaDraftViews.on(context);
    String? line(Branch b) {
      final Pending<String>? a = b.shortAddress;
      if (a == null) return null;
      return a.verified || review ? a.value : null;
    }

    Widget open(Branch b, String label, {bool compact = false}) => SizedBox(
      width: double.infinity,
      child: TextButton(
        onPressed: onSelected == null ? null : () => onSelected!(b),
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          backgroundColor: scheme.surface,
          minimumSize: Size.fromHeight(compact ? 40 : 44),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
        child: Text(label),
      ),
    );

    Widget card(Widget child) => Container(
      padding: const EdgeInsets.all(AppSpace.l),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: child,
    );

    return Column(
      children: <Widget>[
        for (final Branch b in all.take(3))
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.m),
            child: card(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          b.title,
                          style: text.titleLarge?.copyWith(
                            fontSize: 24,
                            color: scheme.primary,
                          ),
                        ),
                      ),
                      Icon(Icons.location_on_outlined, color: scheme.secondary),
                    ],
                  ),
                  if (line(b) case final String l) ...<Widget>[
                    const SizedBox(height: AppSpace.xs),
                    Text(
                      l,
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpace.l),
                  open(b, 'View Branch Details  ›'),
                ],
              ),
            ),
          ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            for (final (int i, Branch b) in all.skip(3).indexed) ...<Widget>[
              if (i > 0) const SizedBox(width: AppSpace.m),
              Expanded(
                child: card(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'BRANCH ${i + 4}',
                        style: text.labelSmall?.copyWith(
                          color: AppTokens.of(context).link,
                        ),
                      ),
                      Text(
                        b.title,
                        style: text.titleLarge?.copyWith(color: scheme.primary),
                      ),
                      if (line(b) case final String l)
                        Text(
                          l,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      const SizedBox(height: AppSpace.m),
                      open(b, 'Details', compact: true),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// Figma "Monthly Classical Baithak Series" (review builds only).
class _Baithak extends StatelessWidget {
  const _Baithak({required this.onOpen});

  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final AppTokens tokens = AppTokens.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpace.xl),
      decoration: BoxDecoration(
        color: scheme.primary,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'OPEN PUBLIC GATHERINGS',
            style: text.labelSmall?.copyWith(
              color: scheme.secondary,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: AppSpace.s),
          Text(
            'Monthly Classical Baithak Series',
            style: text.displaySmall?.copyWith(
              fontSize: 28,
              color: tokens.onHero,
            ),
          ),
          const SizedBox(height: AppSpace.s),
          Text(
            FigmaDrafts.homeBaithakBody,
            style: text.bodyMedium?.copyWith(color: tokens.onHero),
          ),
          const SizedBox(height: AppSpace.l),
          Container(
            padding: const EdgeInsets.all(AppSpace.m),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'NEXT BAITHAK',
                        style: text.labelSmall?.copyWith(
                          color: scheme.secondary,
                        ),
                      ),
                      Text(
                        'Saturday, 6:00 PM',
                        style: text.titleLarge?.copyWith(color: tokens.onHero),
                      ),
                    ],
                  ),
                ),
                const _Chip('Free Entry', onDark: true),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.l),
          FilledButton.icon(
            onPressed: onOpen,
            icon: const Icon(Icons.notifications_none, size: 18),
            label: const Text('RSVP for Next Baithak'),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: scheme.primary,
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BeginJourney extends StatelessWidget {
  const _BeginJourney({
    required this.draft,
    required this.ctaLabel,
    required this.onBookDemo,
  });

  final bool draft;
  final String ctaLabel;
  final VoidCallback onBookDemo;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final AppTokens tokens = AppTokens.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpace.xl),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: tokens.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Center(
            child: CircleAvatar(
              radius: 24,
              backgroundColor: scheme.secondary.withValues(alpha: 0.2),
              child: Icon(Icons.music_note, color: scheme.primary),
            ),
          ),
          const SizedBox(height: AppSpace.l),
          Text(
            'Begin Your Musical Journey',
            textAlign: TextAlign.center,
            style: text.displaySmall?.copyWith(
              fontSize: 28,
              color: scheme.primary,
            ),
          ),
          if (draft) ...<Widget>[
            const SizedBox(height: AppSpace.s),
            Text(
              FigmaDrafts.homeJourneyBody,
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
          const SizedBox(height: AppSpace.xl),
          FilledButton.icon(
            onPressed: onBookDemo,
            icon: const Icon(Icons.event_available_outlined, size: 18),
            label: Text(ctaLabel),
            style: FilledButton.styleFrom(
              backgroundColor: tokens.ctaBackground,
              foregroundColor: tokens.ctaForeground,
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
          ),
          if (draft) ...<Widget>[
            const SizedBox(height: AppSpace.m),
            TextButton.icon(
              onPressed: () => ExternalLinks.open(
                context,
                ExternalLinks.phone(FigmaDrafts.phone),
                failure: "Couldn't open the phone app.",
              ),
              icon: const Icon(Icons.call_outlined, size: 18),
              label: const Text('Call Admissions Desk'),
              style: TextButton.styleFrom(
                foregroundColor: scheme.primary,
                backgroundColor: scheme.surfaceContainer,
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
            ),
            const SizedBox(height: AppSpace.m),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: AppSpace.l,
              children: <Widget>[
                for (final String t in const <String>[
                  'Zero Obligation',
                  'All Age Groups Welcome',
                ])
                  // Inline icon so long labels wrap at large text sizes.
                  Text.rich(
                    TextSpan(
                      children: <InlineSpan>[
                        WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: Padding(
                            padding: const EdgeInsets.only(right: 4),
                            child: Icon(
                              Icons.check_circle_outline,
                              size: 14,
                              color: scheme.secondary,
                            ),
                          ),
                        ),
                        TextSpan(text: t),
                      ],
                    ),
                    textAlign: TextAlign.center,
                    style: text.bodySmall,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
