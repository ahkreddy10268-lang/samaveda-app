import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';
import '../../branches/domain/branch.dart';
import '../../engagement/raga_of_week.dart';
import '../domain/guest_home_content.dart';

/// Guest Home — Google Stitch G14, section for section: header with Member
/// Sign-in, hero, tagline, Explore Your Musical Interests (the three
/// courses), Music Finder, Riyaaz, Learn from Gurus, Moments in Music,
/// locations / events / community rows, Planning Your First Visit and the
/// free-demo call to action.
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
    this.onFinder,
    this.onRiyaaz,
    this.onGallery,
    this.onFindBranch,
    this.onCommunity,
    this.onFaq,
    this.onCourseQuestions,
    this.onPrepareVisit,
    this.onContact,
    this.onJourney,
    this.onWatchPractise,
    this.onSwaraTaster,
  });

  final GuestHomeContent content;
  final VoidCallback onBookDemo;
  final VoidCallback onViewAllCourses;
  final ValueChanged<CourseSummary> onCourseSelected;
  final VoidCallback? onOpenFaculty;

  /// Header "Member Sign-in".
  final VoidCallback? onSignIn;

  /// Kept for callers; Stitch lists branches behind "Explore Locations".
  final ValueChanged<Branch>? onBranchSelected;
  final VoidCallback? onOpenEvents;
  final VoidCallback? onFinder;
  final VoidCallback? onRiyaaz;
  final VoidCallback? onGallery;
  final VoidCallback? onFindBranch;
  final VoidCallback? onCommunity;
  final VoidCallback? onFaq;

  /// Stitch GU04; falls back to the FAQ.
  final VoidCallback? onCourseQuestions;
  final VoidCallback? onPrepareVisit;
  final VoidCallback? onContact;
  final VoidCallback? onJourney;

  /// Watch & Practise: YouTube channel and practice sheets (owner brief).
  final VoidCallback? onWatchPractise;

  /// Guest swara taster (engagement feature, 2026-12-19).
  final VoidCallback? onSwaraTaster;

  static const String portalLabel = 'Member Sign-in';
  static const String heroTitle =
      'Discover the Beauty of Indian Classical Music';

  /// Stitch G14 course cards, by catalogue id.
  static const Map<String, (IconData, String)> _courseCopy =
      <String, (IconData, String)>{
        'vocal': (
          Icons.music_note_outlined,
          'Explore the beauty of melody, voice and Indian classical singing.',
        ),
        'violin': (
          Icons.graphic_eq,
          'Discover the expressive voice of the violin through musical '
              'practice.',
        ),
        'keyboard': (
          Icons.piano_outlined,
          'Explore melody, rhythm and musical foundations through keyboard.',
        ),
      };

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final List<CourseSummary> courses = content.featuredCourses;
    final List<Widget> children = <Widget>[
      _Header(onSignIn: onSignIn),
      const SizedBox(height: SvSpace.s16),
      // The one entrance on Home (motion decision: hero only).
      SvEntrance(
        index: 0,
        child: _Hero(
          onFinder: onFinder ?? onViewAllCourses,
          onCourses: onViewAllCourses,
        ),
      ),
      const SizedBox(height: SvSpace.s32),
      Text(
        'Rooted in tradition. Growing through practice.',
        textAlign: TextAlign.center,
        style: SvType.h2.copyWith(
          color: c.primary,
          fontStyle: FontStyle.italic,
        ),
      ),
      const SizedBox(height: SvSpace.s8),
      Text(
        'Discover a space for learning, practice and musical expression.',
        textAlign: TextAlign.center,
        style: SvType.body.copyWith(color: c.textSecondaryAa),
      ),
      const SizedBox(height: SvSpace.s32),
      const _Title(
        'Explore Your Musical Interests',
        subtitle: 'Discover the areas of music you would like to explore.',
      ),
      const SizedBox(height: SvSpace.s12),
      for (int i = 0; i < courses.length; i += 2)
        Padding(
          padding: const EdgeInsets.only(bottom: SvSpace.s12),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (int j = i; j < i + 2; j++) ...<Widget>[
                  if (j > i) const SizedBox(width: SvSpace.s12),
                  Expanded(
                    child: j < courses.length
                        ? _CourseCard(
                            title: courses[j].title,
                            icon:
                                _courseCopy[courses[j].id]?.$1 ??
                                Icons.music_note_outlined,
                            body:
                                _courseCopy[courses[j].id]?.$2 ??
                                courses[j].description ??
                                '',
                            onTap: () => onCourseSelected(courses[j]),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
        ),
      Align(
        alignment: Alignment.centerLeft,
        child: SvTextAction(
          label: 'Explore All Courses →',
          onPressed: onViewAllCourses,
        ),
      ),
      const SizedBox(height: SvSpace.s24),
      _FinderCard(onFinder: onFinder ?? onViewAllCourses),
      const SizedBox(height: SvSpace.s16),
      const RagaOfWeekCard(),
      if (onSwaraTaster != null) ...<Widget>[
        const SizedBox(height: SvSpace.s16),
        _LinkCard(
          icon: Icons.stairs_outlined,
          title: 'Tap Your First Swaras',
          body:
              'Climb Sa Ri Ga Ma Pa Da Ni Sa in a few taps and find the '
              'course that suits you.',
          link: 'Try the Swaras →',
          onTap: onSwaraTaster,
        ),
      ],
      const SizedBox(height: SvSpace.s16),
      _LinkCard(
        icon: Icons.graphic_eq,
        title: 'Make a Little Time for Riyaaz',
        body:
            'Explore a short introduction to rhythm and pitch through a '
            'simple practice experience.',
        link: 'Explore Riyaaz →',
        onTap: onRiyaaz,
      ),
      if (onWatchPractise != null) ...<Widget>[
        const SizedBox(height: SvSpace.s16),
        _LinkCard(
          icon: Icons.smart_display_outlined,
          title: 'Watch, Listen and Practise',
          body:
              'Performances and lessons on our YouTube channel, and '
              'practice sheets to open any time.',
          link: 'Watch & Practise →',
          onTap: onWatchPractise,
        ),
      ],
      const SizedBox(height: SvSpace.s16),
      _GurusCard(onTap: onOpenFaculty),
      const SizedBox(height: SvSpace.s32),
      SvSectionHeader(
        title: 'Moments in Music',
        actionLabel: 'View Gallery',
        onAction: onGallery,
      ),
      Text(
        'Explore selected moments of learning, practice and performance.',
        style: SvType.body.copyWith(color: c.textSecondaryAa),
      ),
      const SizedBox(height: SvSpace.s12),
      Row(
        children: <Widget>[
          for (final String img in <String>[
            'assets/stitch/admin_hero.jpg',
            'assets/stitch/moments_violin.jpg',
          ]) ...<Widget>[
            if (img.contains('violin')) const SizedBox(width: SvSpace.s12),
            Expanded(
              child: Semantics(
                button: onGallery != null,
                label: 'Open the gallery',
                excludeSemantics: true,
                child: SvPressScale(
                  enabled: onGallery != null,
                  child: InkWell(
                    onTap: onGallery,
                    borderRadius: BorderRadius.circular(SvRadius.lg),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(SvRadius.lg),
                      child: AspectRatio(
                        aspectRatio: 1.5,
                        child: Image.asset(img, fit: BoxFit.cover),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
      const SizedBox(height: SvSpace.s24),
      SvNavRow(
        iconData: Icons.location_on_outlined,
        title: 'Find a SaMaVeDa Location',
        subtitle: 'Explore Locations',
        onTap: onFindBranch,
      ),
      const SizedBox(height: SvSpace.s8),
      SvNavRow(
        iconData: Icons.event_outlined,
        title: 'Music, Learning & Events',
        subtitle: 'Events will appear here when new dates are announced.',
        onTap: onOpenEvents,
      ),
      const SizedBox(height: SvSpace.s8),
      SvNavRow(
        iconData: Icons.groups_outlined,
        title: 'A Community Connected Through Music',
        subtitle: 'Explore Community',
        onTap: onCommunity,
      ),
      const SizedBox(height: SvSpace.s32),
      const _Title(
        'Planning Your First Visit?',
        subtitle: 'Find answers to common questions and learn what to expect.',
      ),
      const SizedBox(height: SvSpace.s12),
      _ButtonGrid(
        items: <(String, VoidCallback?)>[
          ('Frequently Asked Questions', onFaq),
          ('Prepare for Your First Visit', onPrepareVisit ?? onFaq),
          ('Course Questions', onCourseQuestions ?? onFaq),
          ('Contact the Academy', onContact),
        ],
      ),
      const SizedBox(height: SvSpace.s32),
      _DemoCard(onBookDemo: onBookDemo),
      const SizedBox(height: SvSpace.s16),
      Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: <Widget>[
          Text(
            'Already requested a demo?',
            style: SvType.body.copyWith(color: c.textSecondaryAa),
          ),
          SvTextAction(label: 'View My Journey', onPressed: onJourney),
        ],
      ),
    ];
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          SvSpace.screen,
          SvSpace.s8,
          SvSpace.screen,
          SvSpace.s48,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onSignIn});

  final VoidCallback? onSignIn;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    // Wraps under large text instead of squeezing the logo and chip.
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: SvSpace.s8,
      runSpacing: SvSpace.s8,
      children: <Widget>[
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const SvLogo(),
            const SizedBox(width: SvSpace.s8),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: SvSpace.s8,
                vertical: SvSpace.s4,
              ),
              decoration: ShapeDecoration(
                color: c.surface,
                shape: const StadiumBorder(),
              ),
              child: Text(
                'Guest',
                style: SvType.caption.copyWith(color: c.textPrimary),
              ),
            ),
          ],
        ),
        if (onSignIn != null)
          OutlinedButton(
            onPressed: onSignIn,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, SvTarget.min),
              padding: const EdgeInsets.symmetric(horizontal: SvSpace.s12),
              backgroundColor: c.white,
              side: BorderSide(color: c.divider),
              shape: const StadiumBorder(),
            ),
            child: Text(
              GuestHomeScreen.portalLabel,
              style: SvType.buttonSmall.copyWith(color: c.textPrimary),
            ),
          ),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.onFinder, required this.onCourses});

  final VoidCallback onFinder;
  final VoidCallback onCourses;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: c.brandFill,
        borderRadius: BorderRadius.circular(SvRadius.xl),
        boxShadow: SvShadow.elevated,
      ),
      child: Stack(
        children: <Widget>[
          // Photo band fades to solid maroon before the text, so the text
          // stays above 4.5:1 at any text size.
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 160,
            child: Image.asset(
              'assets/stitch/guest_hero.jpg',
              fit: BoxFit.cover,
              excludeFromSemantics: true,
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 161,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    c.brandFill.withValues(alpha: 0.1),
                    c.brandFill,
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              SvSpace.s20,
              150,
              SvSpace.s20,
              SvSpace.s20,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Semantics(
                  header: true,
                  child: Text(
                    GuestHomeScreen.heroTitle,
                    style: SvType.h1.copyWith(color: c.onBrand),
                  ),
                ),
                const SizedBox(height: SvSpace.s8),
                Text(
                  'Explore music, learn from tradition and begin a journey '
                  'that grows with you.',
                  style: SvType.body.copyWith(color: c.onBrand),
                ),
                const SizedBox(height: SvSpace.s16),
                SvPill(
                  label: 'Find Your Learning Path →',
                  onPressed: onFinder,
                  style: SvPillStyle.gold,
                  expand: false,
                ),
                const SizedBox(height: SvSpace.s12),
                SvPill(
                  label: 'Explore Courses',
                  onPressed: onCourses,
                  style: SvPillStyle.ghost,
                  expand: false,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.title, {required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(title, style: SvType.h2.copyWith(color: c.textPrimary)),
        ),
        const SizedBox(height: SvSpace.s4),
        Text(subtitle, style: SvType.body.copyWith(color: c.textSecondaryAa)),
      ],
    );
  }
}

class _CourseCard extends StatelessWidget {
  const _CourseCard({
    required this.title,
    required this.icon,
    required this.body,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final String body;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return SvBlushCard(
      onTap: onTap,
      semanticLabel: 'Explore $title',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SvIconTile(icon),
          const SizedBox(height: SvSpace.s16),
          Text(title, style: SvType.title.copyWith(color: c.textPrimary)),
          const SizedBox(height: SvSpace.s4),
          Text(body, style: SvType.caption.copyWith(color: c.textSecondaryAa)),
        ],
      ),
    );
  }
}

class _FinderCard extends StatelessWidget {
  const _FinderCard({required this.onFinder});

  final VoidCallback onFinder;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return SvBlushCard(
      padding: const EdgeInsets.all(SvSpace.s20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    'Not Sure Where to Begin?',
                    style: SvType.h2.copyWith(color: c.textPrimary),
                  ),
                ),
              ),
              const SizedBox(width: SvSpace.s8),
              const SvIconTile(Icons.explore_outlined),
            ],
          ),
          const SizedBox(height: SvSpace.s8),
          Text(
            'Answer a few simple questions and explore a learning path that '
            'may suit your interests.',
            style: SvType.body.copyWith(color: c.textSecondaryAa),
          ),
          const SizedBox(height: SvSpace.s16),
          SvPill(
            label: 'Try the Music Finder →',
            onPressed: onFinder,
            expand: false,
            height: SvTarget.min,
          ),
        ],
      ),
    );
  }
}

class _LinkCard extends StatelessWidget {
  const _LinkCard({
    required this.icon,
    required this.title,
    required this.body,
    required this.link,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String body;
  final String link;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return SvBlushCard(
      onTap: onTap,
      semanticLabel: '$title. $link',
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SvIconTile(icon),
          const SizedBox(width: SvSpace.s16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: SvType.h3.copyWith(color: c.textPrimary)),
                const SizedBox(height: SvSpace.s4),
                Text(
                  body,
                  style: SvType.body.copyWith(color: c.textSecondaryAa),
                ),
                const SizedBox(height: SvSpace.s8),
                Text(link, style: SvType.bodyBold.copyWith(color: c.gold700)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GurusCard extends StatelessWidget {
  const _GurusCard({required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return SvBlushCard(
      onTap: onTap,
      semanticLabel: 'Learn from Gurus. Meet Our Gurus',
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AspectRatio(
            aspectRatio: 2.2,
            child: Image.asset(
              'assets/stitch/teacher_hero.jpg',
              fit: BoxFit.cover,
              excludeFromSemantics: true,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(SvSpace.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Learn from Gurus',
                  style: SvType.h2.copyWith(color: c.textPrimary),
                ),
                const SizedBox(height: SvSpace.s4),
                Text(
                  'Discover the teachers and musical guidance available '
                  'through SaMaVeDa.',
                  style: SvType.body.copyWith(color: c.textSecondaryAa),
                ),
                const SizedBox(height: SvSpace.s8),
                Text(
                  'Meet Our Gurus →',
                  style: SvType.bodyBold.copyWith(color: c.gold700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ButtonGrid extends StatelessWidget {
  const _ButtonGrid({required this.items});

  final List<(String, VoidCallback?)> items;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    Widget button((String, VoidCallback?) it) => OutlinedButton(
      onPressed: it.$2,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(SvTarget.min),
        padding: const EdgeInsets.symmetric(
          horizontal: SvSpace.s8,
          vertical: SvSpace.s12,
        ),
        backgroundColor: c.white,
        side: BorderSide(color: c.divider),
        shape: const StadiumBorder(),
      ),
      child: Text(
        it.$1,
        textAlign: TextAlign.center,
        style: SvType.buttonSmall.copyWith(color: c.primary),
      ),
    );
    return Column(
      children: <Widget>[
        for (int i = 0; i < items.length; i += 2)
          Padding(
            padding: const EdgeInsets.only(bottom: SvSpace.s8),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Expanded(child: button(items[i])),
                  const SizedBox(width: SvSpace.s8),
                  Expanded(child: button(items[i + 1])),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _DemoCard extends StatelessWidget {
  const _DemoCard({required this.onBookDemo});

  final VoidCallback onBookDemo;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Container(
      padding: const EdgeInsets.all(SvSpace.s20),
      decoration: BoxDecoration(
        color: c.brandFill,
        borderRadius: BorderRadius.circular(SvRadius.xl),
        boxShadow: SvShadow.elevated,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(
              'Take Your First Step with SaMaVeDa',
              style: SvType.h1.copyWith(color: c.onBrand),
            ),
          ),
          const SizedBox(height: SvSpace.s8),
          Text(
            'Tell us what you are interested in and request a free demo.',
            style: SvType.body.copyWith(color: c.onBrand),
          ),
          const SizedBox(height: SvSpace.s16),
          SvPill(
            label: 'Request a Free Demo →',
            onPressed: onBookDemo,
            style: SvPillStyle.gold,
          ),
          const SizedBox(height: SvSpace.s12),
          Text(
            'Submitting a request does not confirm a visit. The academy will '
            'need to review and respond to your request.',
            style: SvType.caption.copyWith(color: c.onBrand),
          ),
        ],
      ),
    );
  }
}
