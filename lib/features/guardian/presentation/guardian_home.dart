import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_bottom_nav.dart';
import '../../../core/widgets/brand_page.dart';
import '../../../core/widgets/home_widgets.dart';
import '../../../core/widgets/nav_row.dart';
import '../../../core/widgets/pending_feature_card.dart';
import '../../../core/widgets/role_shell.dart';
import '../../admin/data/academy_records.dart';
import '../../admin/data/academy_repository.dart';
import '../../branches/data/branch_catalog.dart';
import '../../courses/data/course_catalog.dart';
import '../../discover/discover_routes.dart';
import '../../discover/discover_tab.dart';
import '../../identity/domain/session.dart';
import '../../identity/presentation/account_tab.dart';
import 'child_profile_screen.dart';
import 'guardian_widgets.dart';

/// Signed-in parent or guardian: the Family shell (IA › Parent / Guardian).
/// Tabs: Family, Hub, Discover, Account. Reads only what the rules allow a
/// guardian to read (their linked children and their own links).
class GuardianHome extends StatelessWidget {
  const GuardianHome({
    super.key,
    required this.session,
    required this.repository,
    required this.onSignOut,
  });

  final ActiveSession session;
  final AcademyRepository repository;
  final VoidCallback onSignOut;

  static const int familyTab = 0;
  static const int hubTab = 1;
  static const int discoverTab = 2;
  static const int accountTab = 3;

  @override
  Widget build(BuildContext context) {
    final String guardianId = session.guardianId ?? '_';
    return RoleShell(
      destinations: const <AppNavDestination>[
        AppNavDestination(
          label: 'Family',
          icon: Icons.family_restroom_outlined,
        ),
        AppNavDestination(label: 'Hub', icon: Icons.forum_outlined),
        AppNavDestination(label: 'Discover', icon: Icons.explore_outlined),
        AppNavDestination(label: 'Account', icon: Icons.person_outline),
      ],
      tabs: (BuildContext context, ValueChanged<int> select) => <Widget>[
        _FamilyTab(
          children: repository.childrenOf(guardianId),
          links: () => repository.linksOfGuardian(guardianId),
          onOpenHub: () => select(hubTab),
        ),
        _HubTab(onDiscover: () => select(discoverTab)),
        const DiscoverTab(),
        AccountTab(
          session: session,
          roleLabel: 'Parent or guardian',
          signOutMessage:
              'You will return to the public app. Sign in again with your '
              'phone number to see your family.',
          onSignOut: onSignOut,
        ),
      ],
    );
  }
}

// ------------------------------------------------------------------ Family

/// Family landing (Figma "Parent Home — Family"): greeting, the family
/// overview as the one hero, each linked child, then updates and what is
/// still waiting. Only the guardian's own linked children are read.
class _FamilyTab extends StatelessWidget {
  const _FamilyTab({
    required this.children,
    required this.links,
    required this.onOpenHub,
  });

  final Stream<List<StudentRecord>> children;

  /// A fresh query per listener (Firestore streams allow one each).
  final Stream<List<GuardianLink>> Function() links;
  final VoidCallback onOpenHub;

  @override
  Widget build(BuildContext context) => StreamBuilder<List<StudentRecord>>(
    stream: children,
    builder: (BuildContext context, AsyncSnapshot<List<StudentRecord>> snap) {
      final List<StudentRecord>? kids = snap.data;
      return HomeScroll(
        children: <Widget>[
          const HomeGreeting(
            title: 'My Family',
            subtitle: 'Namaste. Your children at SaMaVeDa.',
          ),
          const SizedBox(height: AppSpace.xxl),
          if (snap.hasError)
            const BrandEmptyState(
              icon: Icons.cloud_off_outlined,
              title: "Couldn't load your family",
              message:
                  'Check your connection. Your family will reappear '
                  'when the app reconnects.',
            )
          else if (kids == null)
            const GuardianLoading()
          else if (kids.isEmpty)
            const _NoChildren()
          else
            ..._family(context, kids),
        ],
      );
    },
  );

  List<Widget> _family(BuildContext context, List<StudentRecord> kids) {
    final List<String> branches = <String>{
      for (final StudentRecord k in kids)
        BranchCatalog.byId(k.branchId)?.name ?? k.branchId,
    }.toList();
    final List<String> courses = <String>{
      for (final StudentRecord k in kids)
        for (final String c in k.courseIds) ?CourseCatalog.byId(c)?.name,
    }.toList();
    return <Widget>[
      if (kids.any((StudentRecord k) => k.synthetic)) ...<Widget>[
        const TestRecordNotice(),
        const SizedBox(height: AppSpace.l),
      ],
      // The count sits in the Manrope line, not the Cormorant title (D16).
      HomeHeroCard(
        eyebrow: 'FAMILY CONNECTION',
        title: 'Your family at SaMaVeDa',
        message:
            '${kids.length == 1 ? '1 child' : '${kids.length} children'} '
            'linked, learning at the '
            '${branches.length == 1 ? '${branches.single} branch' : '${_and(branches)} branches'}.',
        footer: courses.isEmpty
            ? null
            : Wrap(
                spacing: AppSpace.s,
                runSpacing: AppSpace.s,
                children: <Widget>[
                  for (final String c in courses) HomeTag(c, onDark: true),
                ],
              ),
      ),
      StreamBuilder<List<GuardianLink>>(
        stream: links(),
        builder: (BuildContext context, AsyncSnapshot<List<GuardianLink>> s) {
          final List<GuardianLink> all = s.data ?? const <GuardianLink>[];
          return HomeSection(
            title: 'Your children',
            children: <Widget>[
              for (final StudentRecord k in kids)
                _ChildCard(
                  student: k,
                  link: all
                      .where((GuardianLink l) => l.studentId == k.id)
                      .firstOrNull,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          ChildProfileScreen(student: k, links: links()),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
      HomeSection(
        title: 'Academy updates',
        children: <Widget>[
          NavRow(
            icon: Icons.campaign_outlined,
            title: 'Announcements and recitals',
            subtitle: 'Public news from the academy, newest first',
            onTap: () => DiscoverRoutes.community(context),
          ),
          NavRow(
            icon: Icons.forum_outlined,
            title: 'Family Engagement Hub',
            subtitle: 'Messages from teachers open soon',
            onTap: onOpenHub,
          ),
        ],
      ),
      const HomeSection(
        title: 'Musical Growth and practice',
        children: <Widget>[
          PendingFeatureCard(
            icon: Icons.auto_graph_outlined,
            title: 'Observations from teachers',
            message:
                "Each child's practice and Musical Growth notes appear here "
                'once their teachers share them.',
            waitingFor: 'Opens when teachers are assigned to classes.',
          ),
        ],
      ),
      const HomeSection(
        title: 'Waiting on the academy',
        children: <Widget>[
          PendingFeatureCard(
            icon: Icons.privacy_tip_outlined,
            title: 'Consent and privacy',
            message:
                'The academy will ask for your consent here once its consent '
                'form is approved.',
            waitingFor: "Waits for the academy's approved wording.",
          ),
        ],
      ),
      const SizedBox(height: AppSpace.l),
      NavRow(
        icon: Icons.storefront_outlined,
        title: 'Visit a branch',
        subtitle: 'Find the branch your child attends',
        onTap: () => DiscoverRoutes.branches(context),
      ),
    ];
  }

  static String _and(List<String> items) => items.length <= 1
      ? items.join()
      : '${items.sublist(0, items.length - 1).join(', ')} and ${items.last}';
}

/// No children linked yet: say what happens and offer what a parent can do
/// meanwhile, instead of an empty page.
class _NoChildren extends StatelessWidget {
  const _NoChildren();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      const HomeHeroCard(
        eyebrow: 'FAMILY CONNECTION',
        title: 'No children linked yet',
        message:
            'The academy links your children to your account at admission. '
            'Once linked, they appear here with their branch and courses.',
      ),
      HomeSection(
        title: 'While you wait',
        children: <Widget>[
          NavRow(
            icon: Icons.music_note_outlined,
            title: 'Explore the courses',
            subtitle: 'Vocal, Violin and Keyboard',
            onTap: () => DiscoverRoutes.courses(context),
          ),
          NavRow(
            icon: Icons.campaign_outlined,
            title: 'Announcements and recitals',
            subtitle: 'Public news from the academy',
            onTap: () => DiscoverRoutes.community(context),
          ),
          NavRow(
            icon: Icons.storefront_outlined,
            title: 'Visit a branch',
            subtitle: 'Ask the academy to link your children',
            onTap: () => DiscoverRoutes.branches(context),
          ),
        ],
      ),
    ],
  );
}

class _ChildCard extends StatelessWidget {
  const _ChildCard({required this.student, required this.onTap, this.link});

  final StudentRecord student;
  final GuardianLink? link;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final String branch =
        BranchCatalog.byId(student.branchId)?.title ?? 'Branch not set';
    final String courses = <String>[
      for (final String c in student.courseIds) ?CourseCatalog.byId(c)?.name,
    ].join(', ');
    final GuardianLink? l = link;
    final String? consent = l == null
        ? null
        : l.consentVersion == null
        ? 'Consent not requested yet'
        : 'Consent given';
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.m),
      child: Semantics(
        button: true,
        label:
            '${student.fullName}, $branch'
            '${courses.isEmpty ? '' : ', $courses'}'
            '${consent == null ? '' : ', $consent'}. Open profile',
        excludeSemantics: true,
        child: Material(
          color: scheme.surfaceContainer,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.xl),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(AppSpace.l),
              child: Row(
                children: <Widget>[
                  InitialsDisc(name: student.firstName, size: 52),
                  const SizedBox(width: AppSpace.l),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          student.fullName,
                          style: text.titleMedium?.copyWith(fontSize: 20),
                        ),
                        const SizedBox(height: AppSpace.xs),
                        Text(
                          courses.isEmpty ? branch : '$branch · $courses',
                          style: text.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        if (consent != null) ...<Widget>[
                          const SizedBox(height: AppSpace.s),
                          HomeTag(consent),
                        ],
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
    );
  }
}

// --------------------------------------------------------------------- Hub

class _HubTab extends StatelessWidget {
  const _HubTab({required this.onDiscover});

  final VoidCallback onDiscover;

  @override
  Widget build(BuildContext context) => BrandPage(
    title: 'Family Engagement Hub',
    subtitle: 'Messages and updates between your family and the academy',
    children: <Widget>[
      BrandEmptyState(
        icon: Icons.forum_outlined,
        title: 'The Hub opens soon',
        message:
            "Messages from your child's teacher and class updates will "
            'appear here. Until then, academy news is in Discover.',
        actionLabel: 'Open Discover',
        onAction: onDiscover,
      ),
    ],
  );
}
