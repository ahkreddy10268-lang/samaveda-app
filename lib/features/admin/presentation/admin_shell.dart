import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';

import '../../../core/widgets/app_bottom_nav.dart';
import '../../../core/widgets/brand_button.dart';
import '../../../core/widgets/brand_page.dart';
import '../../../core/widgets/pending_feature_card.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/home_widgets.dart';
import '../../../core/widgets/nav_row.dart';
import '../../../core/widgets/pill_button.dart';
import '../../identity/data/identity_service.dart';
import '../../identity/presentation/notifications_screen.dart';
import '../../identity/domain/session.dart';
import '../data/academy_records.dart';
import '../data/academy_repository.dart';
import 'admin_admissions.dart';
import 'admin_common.dart';
import 'admin_fees.dart';
import 'admin_makeups.dart';
import 'admin_people.dart';
import 'admin_setup.dart';
import 'admin_staff.dart';
import '../../events/events_data.dart';
import '../../events/events_screens.dart';
import '../../messages/messages.dart';
import '../../messages/role_messages.dart';

/// Academy administration for admins (all branches) and branch staff.
/// Figma has only the admin tab-bar component; these screens are new,
/// built from the shared design system. Every action is re-checked by the
/// server; the UI only hides what a role can never do.
class AdminShell extends StatefulWidget {
  const AdminShell({
    super.key,
    required this.session,
    required this.repository,
    required this.service,
  }) : assert(session.role == AppRole.admin);

  final ActiveSession session;
  final AcademyRepository repository;
  final IdentityService service;

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final AdminContext ctx = AdminContext(
      session: widget.session,
      repository: widget.repository,
      identity: widget.service,
    );
    final List<(AppNavDestination, Widget)>
    tabs = <(AppNavDestination, Widget)>[
      (
        const AppNavDestination(label: 'Home', icon: Icons.dashboard_outlined),
        _HomeTab(ctx: ctx, onOpenTab: (int i) => setState(() => _index = i)),
      ),
      (
        const AppNavDestination(
          label: 'Admissions',
          icon: Icons.how_to_reg_outlined,
        ),
        AdmissionsTab(ctx: ctx),
      ),
      (
        const AppNavDestination(label: 'People', icon: Icons.groups_outlined),
        PeopleTab(ctx: ctx),
      ),
      (
        const AppNavDestination(label: 'Staff', icon: Icons.badge_outlined),
        StaffScreen(ctx: ctx),
      ),
      (
        const AppNavDestination(label: 'More', icon: Icons.more_horiz),
        _MoreTab(ctx: ctx),
      ),
    ];
    final int index = _index.clamp(0, tabs.length - 1);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SvTheme.systemBars(Brightness.light),
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: IndexedStack(
            index: index,
            children: <Widget>[for (final (_, Widget t) in tabs) t],
          ),
        ),
        bottomNavigationBar: AppBottomNav(
          destinations: <AppNavDestination>[
            for (final (AppNavDestination d, _) in tabs) d,
          ],
          selectedIndex: index,
          onSelected: (int i) => setState(() => _index = i),
        ),
      ),
    );
  }
}

/// Restricted four-tab operations shell for branch staff.
/// It reuses the established operations screens while keeping Admin-only
/// destinations out of the Branch Staff navigation surface.
class BranchStaffShell extends StatefulWidget {
  const BranchStaffShell({
    super.key,
    required this.session,
    required this.repository,
    required this.service,
  }) : assert(session.role == AppRole.staff);

  final ActiveSession session;
  final AcademyRepository repository;
  final IdentityService service;

  @override
  State<BranchStaffShell> createState() => _BranchStaffShellState();
}

class _BranchStaffShellState extends State<BranchStaffShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final AdminContext ctx = AdminContext(
      session: widget.session,
      repository: widget.repository,
      identity: widget.service,
    );
    final List<(AppNavDestination, Widget)> tabs =
        <(AppNavDestination, Widget)>[
          (
            const AppNavDestination(
              label: 'Home',
              icon: Icons.dashboard_outlined,
            ),
            _HomeTab(ctx: ctx, onOpenTab: (int i) => setState(() => _index = i)),
          ),
          (
            const AppNavDestination(
              label: 'Admissions',
              icon: Icons.how_to_reg_outlined,
            ),
            AdmissionsTab(ctx: ctx),
          ),
          (
            const AppNavDestination(
              label: 'People',
              icon: Icons.groups_outlined,
            ),
            PeopleTab(ctx: ctx),
          ),
          (
            const AppNavDestination(
              label: 'More',
              icon: Icons.more_horiz,
            ),
            _MoreTab(ctx: ctx),
          ),
        ];
    final int index = _index.clamp(0, tabs.length - 1);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SvTheme.systemBars(Brightness.light),
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: IndexedStack(
            index: index,
            children: <Widget>[for (final (_, Widget tab) in tabs) tab],
          ),
        ),
        bottomNavigationBar: AppBottomNav(
          destinations: <AppNavDestination>[
            for (final (AppNavDestination destination, _) in tabs) destination,
          ],
          selectedIndex: index,
          onSelected: (int i) => setState(() => _index = i),
        ),
      ),
    );
  }
}

/// What every admin screen needs.
class AdminContext {
  const AdminContext({
    required this.session,
    required this.repository,
    required this.identity,
  });

  final ActiveSession session;
  final AcademyRepository repository;
  final IdentityService identity;

  bool get isAdmin => session.role == AppRole.admin;
}

/// Academy operations centre (Figma "Admin Home" `12868:24932`, D99).
/// Everything shown is a live count or record from the existing queries;
/// nothing financial, no attendance and no invented trend.
class _HomeTab extends StatelessWidget {
  const _HomeTab({required this.ctx, required this.onOpenTab});

  final AdminContext ctx;
  final ValueChanged<int> onOpenTab;

  static const int admissionsTab = 1;
  static const int peopleTab = 2;
  static const int moreTab = 4;

  @override
  Widget build(BuildContext context) {
    final AcademyRepository repo = ctx.repository;
    final ActiveSession s = ctx.session;
    final String scope = ctx.isAdmin
        ? 'Owner / Admin · all branches'
        : 'Branch staff · ${s.branches.map(branchName).join(', ')}';
    // A fresh query per consumer: Firestore snapshot streams allow one
    // listener each.
    Stream<List<EnquiryRecord>> enquiries() => repo.enquiries(s);
    Stream<List<AdmissionRecord>> admissions() => repo.admissions(s);
    return SvHomePage(
      bar: SvHomeBar(
        roleLabel: ctx.isAdmin ? 'Academy operations' : 'Branch desk',
        initial: s.label ?? 'A',
        onAvatar: () => onOpenTab(moreTab),
      ),
      children: <Widget>[
        SvGreeting(subtitle: scope),
        const SizedBox(height: SvSpace.s16),
        const SyntheticDataBanner(),
        const SizedBox(height: SvSpace.s16),
        // The one hero (D15): what needs the admin's attention first.
        StreamBuilder<List<EnquiryRecord>>(
          stream: enquiries(),
          builder: (BuildContext context, AsyncSnapshot<List<EnquiryRecord>> e) {
            final int fresh = (e.data ?? const <EnquiryRecord>[])
                .where((EnquiryRecord r) => r.status == 'new')
                .length;
            return SvHeroCard(
              eyebrow: 'Central operations desk',
              title: fresh == 0 ? 'Admissions' : 'New enquiries waiting',
              body: e.data == null
                  ? 'Checking demo requests…'
                  : fresh == 0
                  ? 'No new demo requests. Admissions in progress are one tap '
                        'away.'
                  : fresh == 1
                  ? '1 demo request is waiting for review. Move it forward '
                        'from Admissions.'
                  : '$fresh demo requests are waiting for review. Move them '
                        'forward from Admissions.',
              actionLabel: fresh == 0 ? 'Open admissions' : 'Review enquiries',
              onAction: () => onOpenTab(admissionsTab),
            );
          },
        ),
        HomeSection(
          title: 'Academy Network Status',
          children: <Widget>[
            // Two columns that flex with the screen (review V-1, V-2; D16).
            _CountRow(
              left: _Count<StudentRecord>(
                stream: repo.students(s),
                label: 'Students',
              ),
              right: _Count<GuardianRecord>(
                stream: repo.guardians(s),
                label: 'Guardians',
              ),
            ),
            const SizedBox(height: SvSpace.s12),
            _CountRow(
              left: _Count<AdmissionRecord>(
                stream: admissions().map(
                  (List<AdmissionRecord> a) => a
                      .where(
                        (AdmissionRecord r) =>
                            r.status != AdmissionStatus.admitted &&
                            r.status != AdmissionStatus.closed,
                      )
                      .toList(),
                ),
                label: 'Open admissions',
              ),
              // Staff list is admin-only (rules); branch staff see enquiries.
              right: ctx.isAdmin
                  ? _Count<StaffRecord>(stream: repo.staff(), label: 'Staff')
                  : _Count<EnquiryRecord>(
                      stream: enquiries(),
                      label: 'New enquiries',
                    ),
            ),
          ],
        ),
        HomeSection(
          title: 'Admissions Pipeline',
          action: SectionAction(
            label: 'Open',
            semanticLabel: 'Open admissions',
            onPressed: () => onOpenTab(admissionsTab),
          ),
          children: <Widget>[_Pipeline(stream: admissions())],
        ),
        HomeSection(
          title: 'Recent enquiries',
          children: <Widget>[
            RecordStream<EnquiryRecord>(
              stream: enquiries(),
              empty: 'No demo requests yet.',
              builder: (BuildContext context, List<EnquiryRecord> list) => Column(
                children: <Widget>[
                  // Names only on shared screens; contact details live
                  // on the record (D30).
                  for (final EnquiryRecord e in list.take(3))
                    RecordTile(
                      title: e.contactName,
                      subtitle:
                          '${courseName(e.courseId)} · '
                          '${branchName(e.branchId)}'
                          '${e.reference == null ? '' : ' · ${e.reference}'}',
                      chip: StatusChip(
                        e.status == 'new' ? 'New' : e.status,
                        strong: e.status == 'new',
                      ),
                      onTap: () => onOpenTab(admissionsTab),
                    ),
                ],
              ),
            ),
          ],
        ),
        HomeSection(
          title: ctx.isAdmin ? 'Branch Operations' : 'Your branches',
          children: <Widget>[
            _BranchStudents(
              stream: repo.students(s),
              branchIds: branchesFor(s),
              onOpen: () => onOpenTab(peopleTab),
            ),
          ],
        ),
        HomeSection(
          title: 'Operations Desk',
          children: <Widget>[
            if (MessagesScope.of(context) case final MessagesRepository m)
              NavRow(
                icon: Icons.forum_outlined,
                title: 'Family messages',
                subtitle: 'Messages to the desk and announcements',
                onTap: () => openPage(
                  context,
                  BranchInbox(
                    uid: s.uid,
                    branches: branchesFor(s),
                    isAdmin: ctx.isAdmin,
                    repository: m,
                  ),
                ),
              ),
            StreamBuilder<List<MakeupRequest>>(
              stream: repo.makeupRequests(s),
              builder:
                  (
                    BuildContext context,
                    AsyncSnapshot<List<MakeupRequest>> m,
                  ) => NavRow(
                    icon: Icons.event_repeat_outlined,
                    title: 'Make-up requests',
                    subtitle: switch (m.data?.length) {
                      null => 'Families asking for another class time',
                      0 => 'None waiting',
                      1 => '1 waiting for a decision',
                      final int n => '$n waiting for a decision',
                    },
                    onTap: () =>
                        openPage(context, MakeupRequestsScreen(ctx: ctx)),
                  ),
            ),
            if (EventsScope.active case final EventsRepository ev) ...<Widget>[
              NavRow(
                icon: Icons.event_outlined,
                title: 'Events',
                subtitle: 'Recitals, invitations and performers',
                onTap: () => openPage(
                  context,
                  DeskEvents(branches: branchesFor(s), repository: ev),
                ),
              ),
              NavRow(
                icon: Icons.hourglass_empty_outlined,
                title: 'Waiting list',
                subtitle: 'Full classes, and places to offer',
                onTap: () => openPage(
                  context,
                  DeskWaitlist(
                    branches: branchesFor(s),
                    isAdmin: ctx.isAdmin,
                    repository: ev,
                  ),
                ),
              ),
              NavRow(
                icon: Icons.event_busy_outlined,
                title: 'Leave requests',
                subtitle: 'Choose a cover teacher or decline',
                onTap: () => openPage(
                  context,
                  DeskLeave(
                    branches: branchesFor(s),
                    isAdmin: ctx.isAdmin,
                    repository: ev,
                  ),
                ),
              ),
            ],
            NavRow(
              icon: Icons.person_add_alt_outlined,
              title: 'Add a student',
              subtitle: 'Create a student record',
              onTap: () => openPage(context, StudentForm(ctx: ctx)),
            ),
            NavRow(
              icon: Icons.family_restroom_outlined,
              title: 'Add a guardian',
              subtitle: 'Invite a parent or guardian by mobile number',
              onTap: () => openPage(context, GuardianForm(ctx: ctx)),
            ),
            if (ctx.isAdmin) ...<Widget>[
              NavRow(
                icon: Icons.badge_outlined,
                title: 'Invite staff',
                subtitle: 'Teachers, branch staff and admins',
                onTap: () => openPage(context, InviteStaffForm(ctx: ctx)),
              ),
              StreamBuilder<List<StaffRecord>>(
                stream: repo.staff(),
                builder:
                    (
                      BuildContext context,
                      AsyncSnapshot<List<StaffRecord>> st,
                    ) {
                      final List<StaffRecord> all =
                          st.data ?? const <StaffRecord>[];
                      final int invited = all
                          .where((StaffRecord r) => r.status == 'invited')
                          .length;
                      return NavRow(
                        icon: Icons.groups_outlined,
                        title: 'Staff team',
                        subtitle: st.data == null
                            ? 'Teachers, branch staff and admins'
                            : '${all.length} staff · $invited invited',
                        onTap: () => openPage(context, StaffScreen(ctx: ctx)),
                      );
                    },
              ),
              NavRow(
                icon: Icons.history_outlined,
                title: 'Activity log',
                subtitle: 'Every change, who made it and when',
                onTap: () => openPage(context, ActivityLogScreen(ctx: ctx)),
              ),
            ],
          ],
        ),
        if (ctx.isAdmin)
          HomeSection(
            title: 'Administrative & Compliance',
            children: <Widget>[
              NavRow(
                icon: Icons.rule_outlined,
                title: 'Academy setup',
                subtitle: 'Five decisions open before real records are stored',
                onTap: () => openPage(context, const AcademySetupScreen()),
              ),
            ],
          ),
      ],
    );
  }
}

/// Admissions by stage, from the live admissions query.
class _Pipeline extends StatelessWidget {
  const _Pipeline({required this.stream});

  final Stream<List<AdmissionRecord>> stream;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return StreamBuilder<List<AdmissionRecord>>(
      stream: stream,
      builder: (BuildContext context, AsyncSnapshot<List<AdmissionRecord>> snap) {
        final List<AdmissionRecord>? all = snap.data;
        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: SvSpace.s8,
            vertical: SvSpace.s12,
          ),
          decoration: BoxDecoration(
            color: scheme.surfaceContainer,
            borderRadius: BorderRadius.circular(SvRadius.xl),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (final AdmissionStatus st in AdmissionStatus.values)
                Expanded(
                  child: MergeSemantics(
                    child: Column(
                      children: <Widget>[
                        Text(
                          snap.hasError
                              ? '–'
                              : all == null
                              ? '…'
                              : '${all.where((AdmissionRecord r) => r.status == st).length}',
                          // Manrope figures (D16).
                          style: text.bodyMedium?.copyWith(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: scheme.primary,
                          ),
                        ),
                        Text(
                          st.label,
                          textAlign: TextAlign.center,
                          style: text.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Student count per branch in scope, from the live students query.
class _BranchStudents extends StatelessWidget {
  const _BranchStudents({
    required this.stream,
    required this.branchIds,
    required this.onOpen,
  });

  final Stream<List<StudentRecord>> stream;
  final List<String> branchIds;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return StreamBuilder<List<StudentRecord>>(
      stream: stream,
      builder: (BuildContext context, AsyncSnapshot<List<StudentRecord>> snap) {
        final List<StudentRecord>? all = snap.data;
        return Material(
          color: scheme.surfaceContainer,
          borderRadius: BorderRadius.circular(SvRadius.xl),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: <Widget>[
              for (int i = 0; i < branchIds.length; i++)
                InkWell(
                  onTap: onOpen,
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 48),
                    padding: const EdgeInsets.symmetric(
                      horizontal: SvSpace.s16,
                      vertical: SvSpace.s8,
                    ),
                    decoration: BoxDecoration(
                      border: i == 0
                          ? null
                          : Border(
                              top: BorderSide(
                                color: scheme.surface,
                                width: 1.5,
                              ),
                            ),
                    ),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            branchName(branchIds[i]),
                            style: text.titleMedium?.copyWith(fontSize: 18),
                          ),
                        ),
                        Text(
                          all == null
                              ? '…'
                              : _students(
                                  all
                                      .where(
                                        (StudentRecord r) =>
                                            r.branchId == branchIds[i],
                                      )
                                      .length,
                                ),
                          style: text.labelMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  static String _students(int n) => n == 1 ? '1 student' : '$n students';
}

/// Figma stat tile fed by a live record count.
class _Count<T> extends StatelessWidget {
  const _Count({required this.stream, required this.label});

  final Stream<List<T>> stream;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return StreamBuilder<List<T>>(
      stream: stream,
      builder: (BuildContext context, AsyncSnapshot<List<T>> snap) => SizedBox(
        width: double.infinity,
        child: Container(
          padding: const EdgeInsets.all(SvSpace.s16),
          decoration: BoxDecoration(
            color: scheme.surfaceContainer,
            borderRadius: BorderRadius.circular(SvRadius.xl),
          ),
          child: MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  snap.hasError ? '–' : '${snap.data?.length ?? '…'}',
                  // Manrope lining figures: Cormorant's 1 and 0 read as I and o.
                  style: text.bodyMedium?.copyWith(
                    fontSize: 28,
                    height: 34 / 28,
                    fontWeight: FontWeight.w700,
                    color: scheme.primary,
                  ),
                ),
                Text(
                  label,
                  style: text.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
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

class _CountRow extends StatelessWidget {
  const _CountRow({required this.left, required this.right});

  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Expanded(child: left),
        const SizedBox(width: SvSpace.s12),
        Expanded(child: right),
      ],
    ),
  );
}

/// Figma AM01 "More — admin" (`12815:6790`): everything that isn't a daily
/// task. Rows whose screens are not built yet open a pending card (D84).
class _MoreTab extends StatelessWidget {
  const _MoreTab({required this.ctx});

  final AdminContext ctx;

  static const String _dataModel =
      'Opens when the academy’s records for it '
      'are approved.';

  void _pending(
    BuildContext context,
    String title,
    IconData icon,
    String message, [
    String waitingFor = _dataModel,
  ]) => openPage(
    context,
    DetailPage(
      title: title,
      children: <Widget>[
        const SizedBox(height: SvSpace.s16),
        PendingFeatureCard(
          icon: icon,
          title: 'Not available yet',
          message: message,
          waitingFor: waitingFor,
        ),
      ],
    ),
  );

  NavRow _row(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
  ) => NavRow(
    icon: icon,
    title: title,
    subtitle: subtitle,
    onTap: () => _pending(context, title, icon, subtitle),
  );

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return BrandPage(
      title: 'More',
      subtitle: 'Everything that isn’t a daily task',
      children: <Widget>[
        const SizedBox(height: SvSpace.s20),
        const SectionHeader(title: 'People and classes'),
        if (ctx.isAdmin)
          NavRow(
            icon: Icons.payments_outlined,
            title: 'Fees',
            subtitle: 'Fee records and payment status',
            onTap: () => openPage(context, FeesTab(ctx: ctx)),
          ),
        NavRow(
          icon: Icons.class_outlined,
          title: 'Classes and teachers',
          subtitle: 'Batches, timetables, who teaches what',
          onTap: () => _pending(
            context,
            'Classes and teachers',
            Icons.class_outlined,
            'Batches, timetables, who teaches what',
            'Opens when the teaching structure is set up (decision 5).',
          ),
        ),
        _row(
          context,
          Icons.hourglass_empty_outlined,
          'Waitlist',
          'Families waiting for a full batch',
        ),
        _row(
          context,
          Icons.event_busy_outlined,
          'Teacher leave and cover',
          'Who is away, which classes need cover',
        ),
        const SizedBox(height: SvSpace.s16),
        const SectionHeader(title: 'Families'),
        _row(
          context,
          Icons.celebration_outlined,
          'Events and recitals',
          'Plan, invite, consent, performers',
        ),
        _row(
          context,
          Icons.campaign_outlined,
          'Tell families',
          'Announcements to one branch or all',
        ),
        _row(
          context,
          Icons.notifications_active_outlined,
          'Fee reminders',
          'When and how families are reminded',
        ),
        const SizedBox(height: SvSpace.s16),
        const SectionHeader(title: 'Academy'),
        _row(
          context,
          Icons.insights_outlined,
          'Reports',
          'Attendance and fees by branch',
        ),
        if (ctx.isAdmin)
          NavRow(
            icon: Icons.history_outlined,
            title: 'Activity log',
            subtitle: 'Who changed what, and when',
            onTap: () => openPage(context, ActivityLogScreen(ctx: ctx)),
          ),
        if (ctx.isAdmin)
          NavRow(
            icon: Icons.rule_outlined,
            title: 'Academy setup',
            subtitle: 'Decisions still to make',
            onTap: () => openPage(context, const AcademySetupScreen()),
          ),
        // Not in AM01; kept from D81 so G10 stays reachable.
        NavRow(
          icon: Icons.notifications_none_outlined,
          title: 'Notifications',
          subtitle: 'Academy updates',
          onTap: () => openPage(context, const NotificationsScreen()),
        ),
        const SizedBox(height: SvSpace.s24),
        PillButton.outlined(
          label: 'Sign out',
          // Same confirmation as every other role (design decision D8).
          onPressed: () async {
            final bool ok = await confirm(
              context,
              title: 'Sign out?',
              message:
                  'You will return to the public app. Sign in again with '
                  'your work email to manage the academy.',
              action: 'Sign out',
            );
            if (ok) ctx.identity.signOut();
          },
        ),
        const SizedBox(height: SvSpace.s8),
        Text(
          'Signed in as ${ctx.session.label ?? ctx.session.role.name}.',
          textAlign: TextAlign.center,
          style: text.bodySmall,
        ),
      ],
    );
  }
}

/// Figma A12 "Activity log" (`12706:3559`): the latest 50 server-written
/// audit entries. Admins read them; nobody can edit them (rules).
class ActivityLogScreen extends StatelessWidget {
  const ActivityLogScreen({super.key, required this.ctx});

  final AdminContext ctx;

  static const Map<String, String> _labels = <String, String>{
    'staff.invited': 'Staff invited',
    'account.disabled': 'Account disabled',
    'account.enabled': 'Account enabled',
    'guardian.created': 'Guardian created',
    'student.created': 'Student created',
    'guardian.linked': 'Guardian linked',
    'guardian.unlinked': 'Guardian unlinked',
    'guardian.activated': 'Guardian activated',
    'consent.recorded': 'Consent recorded',
    'admission.created': 'Admission started',
    'admission.status': 'Admission moved',
    'demoRequest.created': 'Demo request',
  };

  static const Map<String, String> _roles = <String, String>{
    'admin': 'Admin',
    'staff': 'Staff',
    'teacher': 'Teacher',
    'guardian': 'Guardian',
  };

  /// "Admin · 10:49" today, "Admin · 26 Nov 10:49" otherwise.
  static String when(AuditEntry e, DateTime now) {
    final String who = _roles[e.actorRole] ?? 'Guest';
    final DateTime? t = e.at?.toLocal();
    if (t == null) return who;
    String two(int n) => n.toString().padLeft(2, '0');
    const List<String> m = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final bool today =
        t.year == now.year && t.month == now.month && t.day == now.day;
    return '$who · ${today ? '' : '${t.day} ${m[t.month - 1]} '}'
        '${two(t.hour)}:${two(t.minute)}';
  }

  @override
  Widget build(BuildContext context) => DetailPage(
    title: 'Activity log',
    subtitle: 'Latest 50 changes',
    children: <Widget>[
      const SizedBox(height: SvSpace.s16),
      RecordStream<AuditEntry>(
        stream: ctx.repository.audit(),
        empty: 'No changes recorded yet.',
        emptyWidget: const BrandEmptyState(
          icon: Icons.history_outlined,
          title: 'No activity yet',
          message: 'Changes to records appear here as they happen.',
        ),
        builder: (BuildContext context, List<AuditEntry> list) =>
            InfoCard(<(String, String)>[
              for (final AuditEntry e in list)
                (_labels[e.action] ?? e.action, when(e, DateTime.now())),
            ]),
      ),
      const SizedBox(height: SvSpace.s12),
      Text(
        'Read-only. Entries are written by the server, never edited.',
        style: Theme.of(context).textTheme.bodySmall,
      ),
    ],
  );
}
