import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';

import '../../../core/widgets/nav_row.dart';
import '../../../core/widgets/pending_feature_card.dart';
import '../../branches/presentation/branches_screen.dart' show callAcademy;
import '../../discover/discover_routes.dart';
import '../../events/events_data.dart';
import '../../events/events_screens.dart';
import '../../family/family_fees.dart';
import '../../family/child_growth.dart';
import '../../family/child_journey.dart';
import '../../family/child_practice.dart';
import '../../family/child_schedule.dart';
import '../../family/family_repository.dart';
import '../../identity/domain/session.dart';
import '../../identity/presentation/account_tab.dart';
import '../blueprint/parent_data.dart';
import '../../student/blueprint/bp_kit.dart' show BpCard, BpPage;
import '../blueprint/parent_stitch_child.dart';
import '../blueprint/parent_stitch_fees.dart';
import '../blueprint/parent_stitch_linking.dart';
import '../blueprint/parent_stitch_me.dart';
import '../blueprint/pp_comms.dart';
import '../blueprint/pp_shell.dart';
import 'child_profile_screen.dart';
import 'guardian_widgets.dart';

/// Family home — Google Stitch `parent-home`: greeting, Your Family with
/// child switching, the selected child's journey, Quick Actions, updates.
/// Filled only from the children the academy linked.
class FamilyTab extends StatelessWidget {
  const FamilyTab({super.key});

  @override
  Widget build(BuildContext context) {
    final ParentScope scope = ParentScope.of(context);
    final SvColors c = SvColors.of(context);
    final List<ParentChild> kids = scope.data.children;
    final String? name = scope.data.parentName?.split(' ').first;
    final ParentChild? cur = scope.current;
    void openProfile() => ppOpen(context, const ParentChildProfile());

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          SvSpace.s20,
          SvSpace.s12,
          SvSpace.s20,
          SvSpace.s48,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SvEntrance(
              index: 0,
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Wrap(
                          spacing: SvSpace.s8,
                          runSpacing: SvSpace.s4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: <Widget>[
                            const SvLogo(height: SvLogo.compact),
                            Text(
                              'PARENT SPACE',
                              style: SvType.overline.copyWith(
                                color: c.accent,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ],
                        ),
                        Semantics(
                          header: true,
                          child: Text(
                            name == null ? 'Namaste' : 'Namaste, $name',
                            style: SvType.h1.copyWith(color: c.textPrimary),
                          ),
                        ),
                      ],
                    ),
                  ),
                  _RoundButton(
                    icon: Icons.search,
                    label: 'Search',
                    onTap: () => scope.selectTab(ParentShell.discover),
                  ),
                  const SizedBox(width: SvSpace.s8),
                  _RoundButton(
                    icon: Icons.notifications_none_outlined,
                    label: 'Notifications',
                    onTap: () => ppOpen(context, const ParentNotifications()),
                  ),
                ],
              ),
            ),
            if (scope.data.synthetic) ...<Widget>[
              const SizedBox(height: SvSpace.s16),
              const TestRecordNotice(),
            ],
            const SizedBox(height: SvSpace.s20),
            if (cur == null)
              _NoChildYet(
                onContact: () => ppOpen(context, const ParentSupport()),
              )
            else ...<Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const SvSectionHeader(title: 'Your Family'),
                        Text(
                          "Your family's SaMaVeDa journey.",
                          style: SvType.meta.copyWith(color: c.textSecondaryAa),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: SvSpace.s12),
              for (int i = 0; i < kids.length; i++)
                _ChildCard(
                  child: kids[i],
                  selected: i == scope.childIndex,
                  onTap: () => i == scope.childIndex
                      ? openProfile()
                      : scope.selectChild(i),
                ),
              const ParentMeOnFamily(),
              SvNavRow(
                title: 'Enrol Another Learner',
                subtitle: 'Another child, or yourself',
                iconData: Icons.person_add_alt_outlined,
                onTap: () => ppOpen(context, const ParentEnrolAnother()),
              ),
              SvNavRow(
                title: 'How Child Linking Works',
                subtitle: 'Linked by SaMaVeDa Academy',
                iconData: Icons.link_outlined,
                onTap: () => ppOpen(context, const ParentLinkingGuide()),
              ),
              const SizedBox(height: SvSpace.s16),
              SvSectionHeader(title: "${cur.firstName}'s Learning Journey"),
              Text(
                'Currently viewing · ${cur.course} · ${cur.branch}',
                style: SvType.meta.copyWith(color: c.textSecondaryAa),
              ),
              const SizedBox(height: SvSpace.s12),
              SvBlushCard(
                onTap: () => openChildSchedule(context),
                semanticLabel:
                    'Next Class. No class scheduled yet. Full Schedule',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 16,
                          color: c.accent,
                        ),
                        const SizedBox(width: SvSpace.s8),
                        Expanded(
                          child: Text(
                            'Next Class',
                            style: SvType.h3.copyWith(color: c.textPrimary),
                          ),
                        ),
                        Text(
                          'SCHEDULE',
                          style: SvType.overline.copyWith(
                            color: c.accent,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: SvSpace.s12),
                    Text(
                      'No class scheduled yet',
                      style: SvType.title.copyWith(color: c.textPrimary),
                    ),
                    const SizedBox(height: SvSpace.s4),
                    Text(
                      "Your child's class schedule will appear here once the "
                      'academy confirms it.',
                      style: SvType.meta.copyWith(color: c.textSecondaryAa),
                    ),
                    Divider(height: SvSpace.s24, color: c.divider),
                    Text(
                      'Full Schedule →',
                      style: SvType.label.copyWith(color: c.primary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: SvSpace.s24),
              const SvSectionHeader(title: 'Quick Actions'),
              const SizedBox(height: SvSpace.s8),
              SvShortcutGrid(
                items: <SvShortcut>[
                  (
                    icon: Icons.badge_outlined,
                    label: 'Child Profile',
                    onTap: openProfile,
                  ),
                  (
                    icon: Icons.event_available_outlined,
                    label: 'Attendance',
                    onTap: () => openChildSchedule(context),
                  ),
                  (
                    icon: Icons.auto_graph_outlined,
                    label: 'Learning Progress',
                    onTap: () => openChildGrowth(context),
                  ),
                  (
                    icon: Icons.music_note_outlined,
                    label: 'Riyaz & Practice',
                    onTap: () => openChildPractice(context),
                  ),
                ],
              ),
              const SizedBox(height: SvSpace.s12),
              _InfoBlock(
                title: 'Musical Journey',
                body:
                    'Milestones from ${cur.firstName}’s classes, riyaz and '
                    'teacher notes, ready to share with family.',
                onTap: () => openChildJourney(context),
              ),
              _InfoBlock(
                title: 'Academy Announcements',
                tag: 'FAMILY-WIDE',
                body: 'No academy-wide announcements at the moment.',
                onTap: () => scope.selectTab(ParentShell.hub),
              ),
              _InfoBlock(
                title: 'Child Updates',
                tag: cur.name.toUpperCase(),
                body: 'No teacher-shared updates for ${cur.name} yet.',
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Ivory circle icon button (search, bell).
class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: IconButton(
        onPressed: onTap,
        style: IconButton.styleFrom(
          backgroundColor: c.white,
          side: BorderSide(color: c.divider),
        ),
        icon: Icon(icon, size: 18, color: c.textPrimary),
      ),
    );
  }
}

/// Stitch "Active Parent Account": what happens before a child is linked.
class _NoChildYet extends StatelessWidget {
  const _NoChildYet({required this.onContact});

  final VoidCallback onContact;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    const List<String> steps = <String>[
      'Connect with the Academy.',
      'The academy verifies the parent or guardian relationship.',
      "Your child's profile appears in your Family Overview after successful "
          'linking.',
    ];
    return SvBlushCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'ACTIVE PARENT ACCOUNT',
            style: SvType.overline.copyWith(
              color: c.accent,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: SvSpace.s8),
          Text(
            'Welcome to your SaMaVeDa family.',
            style: SvType.h2.copyWith(color: c.textPrimary),
          ),
          const SizedBox(height: SvSpace.s8),
          Text(
            "Your parent account is ready. Your child's musical journey will "
            'appear here once the academy links their student profile to your '
            'account.',
            style: SvType.body.copyWith(color: c.textSecondaryAa),
          ),
          const SizedBox(height: SvSpace.s16),
          Text(
            'What happens next?',
            style: SvType.title.copyWith(color: c.textPrimary),
          ),
          const SizedBox(height: SvSpace.s8),
          for (int i = 0; i < steps.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: SvSpace.s8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    width: 24,
                    height: 24,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: c.brandFill,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${i + 1}',
                      style: SvType.label.copyWith(color: c.onBrand),
                    ),
                  ),
                  const SizedBox(width: SvSpace.s12),
                  Expanded(
                    child: Text(
                      steps[i],
                      style: SvType.body.copyWith(color: c.textPrimary),
                    ),
                  ),
                ],
              ),
            ),
          Text(
            'Only verified linked children appear in your Family Overview to '
            'protect student privacy.',
            style: SvType.meta.copyWith(color: c.textSecondaryAa),
          ),
          const SizedBox(height: SvSpace.s12),
          SvPill(
            label: 'Contact the Academy',
            height: 48,
            icon: Icons.support_agent_outlined,
            onPressed: onContact,
          ),
          SvTextAction(
            label: 'How Child Linking Works',
            onPressed: () => ppOpen(context, const ParentLinkingGuide()),
          ),
        ],
      ),
    );
  }
}

/// Heading with an optional gold tag, then one quiet line.
class _InfoBlock extends StatelessWidget {
  const _InfoBlock({
    required this.title,
    required this.body,
    this.tag,
    this.onTap,
  });

  final String title;
  final String body;
  final String? tag;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final String? t = tag;
    final Widget content = Padding(
      padding: const EdgeInsets.symmetric(vertical: SvSpace.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Wrap, not Row: the tag drops below a long title at large text.
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: SvSpace.s8,
              children: <Widget>[
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: SvType.h2.copyWith(color: c.textPrimary),
                  ),
                ),
                if (t != null)
                  Text(
                    t,
                    style: SvType.overline.copyWith(
                      color: c.accent,
                      letterSpacing: 1.2,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: SvSpace.s4),
          Text(body, style: SvType.body.copyWith(color: c.textSecondaryAa)),
        ],
      ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: c.divider)),
      ),
      child: onTap == null ? content : InkWell(onTap: onTap, child: content),
    );
  }
}

/// One linked child; the selected one carries a maroon border and chip.
class _ChildCard extends StatelessWidget {
  const _ChildCard({
    required this.child,
    required this.selected,
    required this.onTap,
  });

  final ParentChild child;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final String line = '${child.course} · ${child.branch}';
    final BorderRadius r = BorderRadius.circular(SvRadius.xl);
    return Padding(
      padding: const EdgeInsets.only(bottom: SvSpace.s12),
      child: Semantics(
        button: true,
        selected: selected,
        label: selected
            ? '${child.name}, $line. Selected. Open child profile'
            : '${child.name}, $line. Switch to this child',
        excludeSemantics: true,
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(borderRadius: r, boxShadow: SvShadow.card),
          child: Material(
            color: c.white,
            shape: RoundedRectangleBorder(
              borderRadius: r,
              side: BorderSide(
                color: selected ? c.primary : c.divider,
                width: selected ? 1.5 : 1,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.all(SvSpace.s12),
                child: Row(
                  children: <Widget>[
                    InitialsDisc(name: child.firstName, size: 48),
                    const SizedBox(width: SvSpace.s12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            child.name,
                            style: SvType.title.copyWith(color: c.textPrimary),
                          ),
                          const SizedBox(height: SvSpace.s4),
                          Text(
                            line,
                            style: SvType.meta.copyWith(
                              color: c.textSecondaryAa,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (selected)
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: SvSpace.s8,
                            vertical: SvSpace.s4,
                          ),
                          decoration: BoxDecoration(
                            color: c.brandFill,
                            borderRadius: BorderRadius.circular(SvRadius.full),
                          ),
                          child: Text(
                            '✓ Selected',
                            style: SvType.overline.copyWith(color: c.onBrand),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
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

String _first(BuildContext context) =>
    ParentScope.of(context).current?.firstName ?? '';

/// Schedule and attendance for the selected child.
void openChildSchedule(BuildContext context) => ppOpen(
  context,
  _real(
        context,
        (String id, FamilyRepository f) => ChildSchedule(
          studentId: id,
          firstName: _first(context),
          repository: f,
        ),
      ) ??
      const ParentScheduleScreen(),
);

/// Musical growth for the selected child.
void openChildGrowth(BuildContext context) => ppOpen(
  context,
  _real(
        context,
        (String id, FamilyRepository f) => ChildGrowth(
          studentId: id,
          firstName: _first(context),
          repository: f,
        ),
      ) ??
      const ParentLearningProgress(),
);

/// Practice from the teacher for the selected child.
void openChildPractice(BuildContext context) => ppOpen(
  context,
  _real(
        context,
        (String id, FamilyRepository f) => ChildPractice(
          studentId: id,
          firstName: _first(context),
          repository: f,
        ),
      ) ??
      const ParentRiyaz(),
);

/// Family journey timeline for the selected child (sample in previews).
void openChildJourney(BuildContext context) => ppOpen(
  context,
  _real(
        context,
        (String id, FamilyRepository f) => ChildJourney(
          studentId: id,
          firstName: _first(context),
          repository: f,
        ),
      ) ??
      JourneyTimeline(
        firstName: _first(context),
        body: JourneyList(
          firstName: _first(context),
          sample: true,
          milestones: const <Milestone>[
            (
              date: '2026-12-12',
              title: 'Seven days of riyaz in a row',
              detail: 'Practised every day for a week',
              icon: Icons.local_florist,
            ),
            (
              date: '2026-11-28',
              title: '10 classes attended',
              detail: 'Vocal Beginners',
              icon: Icons.event_available_outlined,
            ),
            (
              date: '2026-10-03',
              title: 'First class attended',
              detail: 'Vocal Beginners',
              icon: Icons.event_available_outlined,
            ),
          ],
        ),
      ),
);

/// Google Stitch parent-child-profile: enrolment, teacher, progress,
/// branch, online context, consent and links to the child's pages.
class ParentChildProfile extends StatelessWidget {
  const ParentChildProfile({super.key});

  @override
  Widget build(BuildContext context) {
    final ParentScope scope = ParentScope.of(context);
    final ParentChild c = scope.current!;
    final bool sample = parentHasSample(context);
    final String? address = parentBranchAddress(c.branch);
    return BpPage(
      title: 'Child Profile',
      gap: 16,
      children: <Widget>[
        const ParentViewing(page: ParentChildProfile()),
        BpCard(
          sand: true,
          child: Row(
            children: <Widget>[
              SvInitialsDisc(c.name.characters.first),
              const SizedBox(width: SvSpace.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      c.name,
                      style: SvType.h3.copyWith(
                        color: SvColors.of(context).textPrimary,
                      ),
                    ),
                    Text(
                      '${c.course} · ${c.branch}',
                      style: SvType.caption.copyWith(
                        color: SvColors.of(context).textSecondaryAa,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SvSectionHeader(title: 'Enrollment Details'),
        BpCard(
          child: Column(
            children: <Widget>[
              SvInfoRow(label: 'Course', value: c.course),
              if (c.level != null) SvInfoRow(label: 'Level', value: c.level!),
              if (c.batch != null) SvInfoRow(label: 'Batch', value: c.batch!),
              if (c.slot != null)
                SvInfoRow(label: 'Class slot', value: c.slot!),
            ],
          ),
        ),
        const SvSectionHeader(title: 'Teacher Information (Preview)'),
        SvNavRow(
          iconData: Icons.person_outline,
          title: sample ? 'Ananya Lakshmi (Sample)' : (c.teacher ?? 'Teacher'),
          subtitle: sample || c.teacher != null
              ? c.course
              : 'Assigned by the academy · Pending',
          onTap: null,
        ),
        const SvSectionHeader(title: 'Academic Progress'),
        SvNavRow(
          iconData: Icons.auto_graph_outlined,
          title: sample ? '68% · 24 of 36 lessons' : 'Learning progress',
          subtitle: sample
              ? 'Sample progress'
              : "The teacher's observations on each part of growth",
          onTap: () => openChildGrowth(context),
        ),
        const SvSectionHeader(title: 'Branch Information'),
        BpCard(
          child: Column(
            children: <Widget>[
              SvInfoRow(label: 'Branch', value: '${c.branch} Branch'),
              if (address != null) SvInfoRow(label: 'Address', value: address),
            ],
          ),
        ),
        const SvSectionHeader(title: 'Online Learning Context'),
        const SvNavRow(
          iconData: Icons.videocam_outlined,
          title: 'Online class access',
          subtitle: 'Awaiting access from the academy',
          onTap: null,
        ),
        const SvSectionHeader(title: 'Consent & Guardian Status'),
        _Consent(child: c),
        const SvSectionHeader(title: 'Explore Learning'),
        SvNavRow(
          iconData: Icons.calendar_month_outlined,
          title: 'Schedule & Attendance',
          onTap: () => openChildSchedule(context),
        ),
        SvNavRow(
          iconData: Icons.auto_graph_outlined,
          title: 'Learning Progress',
          onTap: () => openChildGrowth(context),
        ),
        SvNavRow(
          iconData: Icons.music_note_outlined,
          title: 'Riyaz & Practice',
          onTap: () => openChildPractice(context),
        ),
        if (sample) ...<Widget>[
          SvNavRow(
            iconData: Icons.history_outlined,
            title: 'Class History',
            onTap: () => ppOpen(context, const ParentClassHistory()),
          ),
          SvNavRow(
            iconData: Icons.update_outlined,
            title: 'Schedule Updates',
            onTap: () => ppOpen(context, const ParentScheduleUpdates()),
          ),
        ],
        SvNavRow(
          iconData: Icons.library_music_outlined,
          title: 'Course details',
          subtitle: c.course,
          onTap: () => DiscoverRoutes.courses(context),
        ),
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
        icon: Icons.family_restroom_outlined,
        title: 'Family & Linked Children',
        subtitle: switch (ParentScope.of(context).data.children.length) {
          0 => 'No linked children yet',
          1 => '1 linked child · Open Family Overview',
          final int n => '$n linked children · Open Family Overview',
        },
        onTap: () => ParentScope.of(context).selectTab(ParentShell.family),
      ),
      NavRow(
        icon: Icons.badge_outlined,
        title: 'Personal Details',
        subtitle: 'Academy-managed profile information',
        onTap: () async {
          final bool call = await showSvDialog(
            context,
            title: 'Personal Details',
            message:
                'Your guardian name, registered mobile number, and '
                'linked-child records are managed by SaMaVeDa Academy and '
                'cannot be edited directly in the app.',
            actionLabel: 'Contact Academy',
            cancelLabel: 'Close',
          );
          if (call && context.mounted) await callAcademy(context);
        },
      ),
      NavRow(
        icon: Icons.notifications_none_outlined,
        title: 'Notifications',
        subtitle: 'Alerts, messages and event notices',
        onTap: () => ppOpen(context, const ParentNotifications()),
      ),
      NavRow(
        icon: Icons.receipt_long_outlined,
        title: 'Fees & Financials',
        subtitle: 'Fee status and payment history',
        onTap: () {
          final ParentScope scope = ParentScope.of(context);
          final FamilyRepository? family = FamilyScope.of(context);
          final String? gid = scope.data.guardianId;
          ppOpen(
            context,
            family == null || gid == null || scope.data.synthetic
                ? const ParentFeesScreen()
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
        icon: Icons.settings_outlined,
        title: 'Settings',
        subtitle: 'Preferences, notifications, and app info',
        onTap: () => ppOpen(context, const ParentSettings()),
      ),
      NavRow(
        icon: Icons.support_agent_outlined,
        title: 'Help & Support',
        subtitle: 'Guidance and direct academy contact',
        onTap: () => ppOpen(context, const ParentSupport()),
      ),
      NavRow(
        icon: Icons.privacy_tip_outlined,
        title: 'Privacy & Terms',
        subtitle: 'Data protection, family linking, and terms',
        onTap: () => parentPrivacy(context),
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
