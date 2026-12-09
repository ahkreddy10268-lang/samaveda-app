import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';

import '../../../core/widgets/detail_page.dart';
import '../../../core/widgets/nav_row.dart';
import '../../../core/widgets/pending_feature_card.dart';
import '../../../core/widgets/section_header.dart';
import '../../discover/discover_routes.dart';
import '../../events/events_data.dart';
import '../../events/events_screens.dart';
import '../../family/family_fees.dart';
import '../../family/child_growth.dart';
import '../../family/child_practice.dart';
import '../../family/child_schedule.dart';
import '../../family/family_repository.dart';
import '../../identity/domain/session.dart';
import '../../identity/presentation/account_tab.dart';
import '../blueprint/parent_data.dart';
import '../blueprint/pp_child.dart';
import '../blueprint/pp_comms.dart';
import '../blueprint/pp_learning.dart';
import '../blueprint/pp_schedule.dart';
import '../blueprint/pp_shell.dart';
import 'child_profile_screen.dart';
import 'guardian_widgets.dart';

/// Family home (Figma "Parent / Guardian Home" `12868:24391`, D99): brand
/// bar, greeting, hero, Your Children, Family Engagement Hub, updates and
/// Quick Shortcuts — filled only from the children the academy linked.
class FamilyTab extends StatelessWidget {
  const FamilyTab({super.key});

  @override
  Widget build(BuildContext context) {
    final ParentScope scope = ParentScope.of(context);
    final List<ParentChild> kids = scope.data.children;
    final String? name = scope.data.parentName?.split(' ').first;
    final String count = switch (kids.length) {
      0 => 'No children linked yet',
      1 => '1 linked child',
      final int n => '$n linked children',
    };
    void open(int i) {
      // The pages read the selected child from the shell scope, so open the
      // profile once the shell has rebuilt.
      scope.selectChild(i);
      SchedulerBinding.instance.addPostFrameCallback(
        (_) => ppOpen(context, const ParentChildProfile()),
      );
    }

    return SvHomePage(
      bar: SvHomeBar(
        roleLabel: 'Parent or guardian',
        initial: name ?? 'P',
        onAvatar: () => scope.selectTab(ParentShell.account),
      ),
      children: <Widget>[
        if (scope.data.synthetic) ...<Widget>[
          const TestRecordNotice(),
          const SizedBox(height: SvSpace.s16),
        ],
        SvGreeting(name: name, subtitle: 'Guardian · $count'),
        const SizedBox(height: SvSpace.s20),
        SvHeroCard(
          eyebrow: 'Family academy connection',
          title: kids.isEmpty ? 'Your family at SaMaVeDa' : count,
          body: kids.isEmpty
              ? 'The academy links your children to your account at '
                    'admission. Messages from the academy arrive in the Hub.'
              : 'Classes, practice and growth for '
                    '${kids.map((ParentChild k) => k.firstName).join(' and ')}.',
          actionLabel: 'Open Family Hub',
          onAction: () => scope.selectTab(ParentShell.hub),
        ),
        const SizedBox(height: SvSpace.s24),
        SvSectionHeader(title: 'Your Children'),
        const SizedBox(height: SvSpace.s8),
        if (kids.isEmpty)
          const SvPendingCard(
            feature: 'No children linked yet',
            purpose:
                'Each child linked to you shows here with their course, '
                'branch and teacher.',
            opensWhen: 'The academy links them at admission.',
          )
        else
          for (int i = 0; i < kids.length; i++)
            _ChildCard(child: kids[i], onTap: () => open(i)),
        const SizedBox(height: SvSpace.s12),
        SvBlushCard(
          onTap: () => scope.selectTab(ParentShell.hub),
          semanticLabel:
              'Family Engagement Hub. Messages and circulars from the '
              'academy. Visit Hub',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Family Engagement Hub',
                      style: SvType.personName.copyWith(
                        color: SvColors.of(context).primary,
                      ),
                    ),
                  ),
                  const SvIconTile(Icons.forum_outlined, gold: true),
                ],
              ),
              const SizedBox(height: SvSpace.s8),
              Text(
                'Messages from teachers and circulars from the academy, '
                'in one place.',
                style: SvType.support.copyWith(
                  color: SvColors.of(context).textSecondaryAa,
                ),
              ),
              const SizedBox(height: SvSpace.s12),
              Text(
                'Visit Hub ›',
                style: SvType.action.copyWith(
                  color: SvColors.of(context).primary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: SvSpace.s24),
        SvSectionHeader(title: 'Academy & Family Updates'),
        const SizedBox(height: SvSpace.s8),
        SvUpdateRow(
          icon: Icons.event_outlined,
          title: 'Academy events',
          subtitle: 'Recitals and workshops at the five branches',
          onTap: () => scope.selectTab(ParentShell.discover),
        ),
        SvUpdateRow(
          icon: Icons.notifications_none_outlined,
          title: 'Notifications',
          subtitle: 'Reminders, fee alerts and the weekly digest',
          gold: true,
          onTap: () => ppOpen(context, const ParentNotifications()),
        ),
        const SizedBox(height: SvSpace.s12),
        SvSectionHeader(title: 'Quick Shortcuts'),
        const SizedBox(height: SvSpace.s8),
        SvShortcutGrid(
          items: <SvShortcut>[
            (
              icon: Icons.manage_accounts_outlined,
              label: 'Guardian Account',
              onTap: () => scope.selectTab(ParentShell.account),
            ),
            (
              icon: Icons.location_on_outlined,
              label: 'Branches & Timings',
              onTap: () => DiscoverRoutes.branches(context),
            ),
            (
              icon: Icons.music_note_outlined,
              label: 'Courses',
              onTap: () => DiscoverRoutes.courses(context),
            ),
            (
              icon: Icons.support_agent_outlined,
              label: 'Academy Desk',
              onTap: () => ppOpen(context, const ParentSupport()),
            ),
          ],
        ),
      ],
    );
  }
}

/// One linked child (Figma "Your Children" card).
class _ChildCard extends StatelessWidget {
  const _ChildCard({required this.child, required this.onTap});

  final ParentChild child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final String line = '${child.branch} Branch · ${child.course}';
    return Padding(
      padding: const EdgeInsets.only(bottom: SvSpace.s12),
      child: SvBlushCard(
        onTap: onTap,
        semanticLabel: '${child.name}, $line. View child journey',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                InitialsDisc(name: child.firstName, size: 52),
                const SizedBox(width: SvSpace.s16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        child.name,
                        style: SvType.personName.copyWith(color: c.primary),
                      ),
                      const SizedBox(height: SvSpace.s4),
                      Text(
                        child.level ?? child.course,
                        style: SvType.meta.copyWith(color: c.textSecondaryAa),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: SvSpace.s12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(SvSpace.s12),
              decoration: BoxDecoration(
                color: c.background,
                borderRadius: BorderRadius.circular(SvRadius.md),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _Fact(Icons.location_on_outlined, '${child.branch} Branch'),
                  _Fact(Icons.music_note_outlined, child.course),
                  _Fact(
                    Icons.person_outline,
                    child.teacher ?? 'Teacher not assigned yet',
                  ),
                ],
              ),
            ),
            const SizedBox(height: SvSpace.s12),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                'View Child Journey ›',
                style: SvType.action.copyWith(color: c.primary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: SvSpace.s4),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 16, color: c.accent),
          const SizedBox(width: SvSpace.s8),
          Expanded(
            child: Text(
              text,
              style: SvType.meta.copyWith(color: c.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

/// The real-records page for the selected child, or null in preview builds
/// and without a backend (the archived Figma screens open instead).
Widget? _real(
  BuildContext context,
  Widget Function(String studentId, FamilyRepository repository) page,
) {
  final ParentScope scope = ParentScope.of(context);
  final FamilyRepository? family = FamilyScope.of(context);
  final String? id = scope.current?.record?.id;
  if (family == null || id == null || scope.data.synthetic) return null;
  return page(id, family);
}

/// Figma P03/P04 "Child profile" (`12704:1927`, `12704:1988`). The archived
/// Schedule and Progress tabs now open from here (D85).
class ParentChildProfile extends StatelessWidget {
  const ParentChildProfile({super.key});

  @override
  Widget build(BuildContext context) {
    final ParentScope scope = ParentScope.of(context);
    final ParentChild c = scope.current!;
    return DetailPage(
      title: c.name,
      subtitle: '${c.branch} Branch',
      children: <Widget>[
        if (scope.data.synthetic) ...<Widget>[
          const SizedBox(height: SvSpace.s16),
          const TestRecordNotice(),
        ],
        const SizedBox(height: SvSpace.s24),
        const SectionHeader(title: 'Classes'),
        const SizedBox(height: SvSpace.s12),
        NavRow(
          icon: Icons.music_note_outlined,
          title: c.course,
          subtitle: 'Course',
          onTap: () => DiscoverRoutes.courses(context),
        ),
        NavRow(
          icon: Icons.calendar_month_outlined,
          title: 'Schedule and attendance',
          subtitle: 'Class times and attendance',
          onTap: () => ppOpen(
            context,
            _real(
                  context,
                  (String id, FamilyRepository f) => ChildSchedule(
                    studentId: id,
                    firstName: c.firstName,
                    repository: f,
                  ),
                ) ??
                const AttendanceScreen(),
          ),
        ),
        const SizedBox(height: SvSpace.s24),
        const SectionHeader(title: 'Musical Growth'),
        const SizedBox(height: SvSpace.s12),
        NavRow(
          icon: Icons.auto_graph_outlined,
          title: "${c.firstName}'s progress",
          subtitle: "The teacher's observations on each part of growth",
          onTap: () => ppOpen(
            context,
            _real(
                  context,
                  (String id, FamilyRepository f) => ChildGrowth(
                    studentId: id,
                    firstName: c.firstName,
                    repository: f,
                  ),
                ) ??
                const LearningProgress(),
          ),
        ),
        const SizedBox(height: SvSpace.s24),
        const SectionHeader(title: 'Practice'),
        const SizedBox(height: SvSpace.s12),
        NavRow(
          icon: Icons.library_music_outlined,
          title: 'Practice from the teacher',
          subtitle: 'What ${c.firstName} should practise between classes',
          onTap: () => ppOpen(
            context,
            _real(
                  context,
                  (String id, FamilyRepository f) => ChildPractice(
                    studentId: id,
                    firstName: c.firstName,
                    repository: f,
                  ),
                ) ??
                const PracticeOverview(),
          ),
        ),
        const SizedBox(height: SvSpace.s24),
        const SectionHeader(title: 'Your consent'),
        const SizedBox(height: SvSpace.s12),
        _Consent(child: c),
      ],
    );
  }
}

class _Consent extends StatelessWidget {
  const _Consent({required this.child});

  final ParentChild child;

  @override
  Widget build(BuildContext context) {
    final String? r = child.relationship;
    final String? version = child.consentVersion;
    if (r == null) {
      return const PendingFeatureCard(
        icon: Icons.link_off_outlined,
        title: 'Link details unavailable',
        message: 'Ask the academy to check how you are linked to this child.',
      );
    }
    if (version != null) {
      return PendingFeatureCard(
        icon: Icons.check_circle_outline,
        title: 'Consent given',
        message: 'Linked as $r. Form version $version.',
      );
    }
    return NavRow(
      icon: Icons.pending_outlined,
      title: 'Not requested yet',
      subtitle:
          'Linked as $r. The academy will ask for your consent here once its '
          'consent form is approved.',
      onTap: () => ppOpen(
        context,
        ConsentLayoutScreen(childName: child.firstName, relationship: r),
      ),
    );
  }
}

/// Figma P07 "Account" (`12704:2211`) with P08 sign-out confirm.
class ParentAccountTab extends StatelessWidget {
  const ParentAccountTab({super.key, required this.session});

  final ActiveSession session;

  @override
  Widget build(BuildContext context) => AccountTab(
    session: session,
    roleLabel: 'Parent or guardian',
    signOutMessage:
        'You will return to the public app. Sign in again with your phone '
        'number to see your family.',
    onSignOut: ParentScope.of(context).onSignOut,
    extra: <Widget>[
      NavRow(
        icon: Icons.notifications_none_outlined,
        title: 'Notifications',
        subtitle: 'Reminders, fee alerts, weekly digest',
        onTap: () => ppOpen(context, const ParentNotifications()),
      ),
      NavRow(
        icon: Icons.receipt_long_outlined,
        title: 'Fees and receipts',
        subtitle: 'What’s due and what you’ve paid',
        onTap: () {
          final ParentScope scope = ParentScope.of(context);
          final FamilyRepository? family = FamilyScope.of(context);
          final String? gid = scope.data.guardianId;
          ppOpen(
            context,
            family == null || gid == null || scope.data.synthetic
                ? const ParentFees()
                : FamilyFees(guardianId: gid, repository: family),
          );
        },
      ),
      if (_events(context) case (
        final EventsRepository ev,
        final String gid,
      )) ...<Widget>[
        NavRow(
          icon: Icons.event_outlined,
          title: 'Events',
          subtitle: 'Recitals and workshops, and who is coming',
          onTap: () => ppOpen(
            context,
            FamilyEvents(
              guardianId: gid,
              children: <(String, String)>[
                for (final ParentChild c in ParentScope.of(
                  context,
                ).data.children)
                  if (c.record?.id case final String id) (id, c.firstName),
              ],
              repository: ev,
            ),
          ),
        ),
        NavRow(
          icon: Icons.hourglass_empty_outlined,
          title: 'Waiting list',
          subtitle: 'Your place, and any offer to answer',
          onTap: () => ppOpen(context, FamilyWaitlist(repository: ev)),
        ),
      ],
      NavRow(
        icon: Icons.support_agent_outlined,
        title: 'Help and support',
        subtitle: 'Questions about classes or the app',
        onTap: () => ppOpen(context, const ParentSupport()),
      ),
    ],
  );
}

/// Real events for a signed-in family; null in preview and sample builds.
(EventsRepository, String)? _events(BuildContext context) {
  final ParentScope scope = ParentScope.of(context);
  final EventsRepository? ev = EventsScope.active;
  final String? gid = scope.data.guardianId;
  return ev == null || gid == null || scope.data.synthetic ? null : (ev, gid);
}
