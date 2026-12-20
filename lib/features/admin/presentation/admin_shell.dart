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
import '../../identity/domain/session.dart';
import '../data/academy_records.dart';
import '../data/academy_repository.dart';
import 'admin_admissions.dart';
import '../../identity/presentation/privacy_terms_screen.dart';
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
  });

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
        const AppNavDestination(label: 'Fees', icon: Icons.payments_outlined),
        FeesTab(ctx: ctx),
      ),
      (
        const AppNavDestination(label: 'More', icon: Icons.more_horiz),
        _MoreTab(ctx: ctx, onOpenTab: (int i) => setState(() => _index = i)),
      ),
    ];
    final int index = _index.clamp(0, tabs.length - 1);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SvTheme.systemBars(Brightness.light),
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: SvTabStack(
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

  /// Header scope: "Admin Portal" or the branch staff's branches.
  String get scope =>
      isAdmin ? 'Admin Portal' : session.branches.map(branchName).join(', ');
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
  static const int feesTab = 3;
  static const int moreTab = 4;

  @override
  Widget build(BuildContext context) {
    final AcademyRepository repo = ctx.repository;
    final ActiveSession s = ctx.session;
    // A fresh query per consumer: Firestore snapshot streams allow one
    // listener each.
    Stream<List<EnquiryRecord>> enquiries() => repo.enquiries(s);
    Stream<List<AdmissionRecord>> admissions() => repo.admissions(s);
    final SvColors c = SvColors.of(context);
    final List<Widget> children = <Widget>[
      // Stitch admin-home header.
      Row(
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
                      '${ctx.isAdmin ? 'All Branches' : s.branches.map(branchName).join(', ')} · Operations'
                          .toUpperCase(),
                      style: SvType.overline.copyWith(
                        color: c.accent,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: SvSpace.s4),
                Semantics(
                  header: true,
                  child: Text(
                    ctx.isAdmin ? 'Academy Admin' : 'Branch Desk',
                    style: SvType.h1.copyWith(color: c.textPrimary),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Account and settings',
            onPressed: () => onOpenTab(moreTab),
            style: IconButton.styleFrom(
              backgroundColor: c.white,
              side: BorderSide(color: c.divider),
            ),
            icon: Icon(Icons.tune, size: 20, color: c.textPrimary),
          ),
        ],
      ),
      const SizedBox(height: SvSpace.s16),
      const SyntheticDataBanner(),
      if (!ctx.isAdmin) ...<Widget>[
        const SizedBox(height: SvSpace.s12),
        Text(
          'Scoped to ${ctx.scope}. Staff management, Activity Log, and '
          'Academy Setup are restricted to Academy Admin.',
          style: SvType.support.copyWith(color: c.textSecondaryAa),
        ),
      ],
      const SizedBox(height: SvSpace.s24),
      const SvSectionHeader(title: 'Overview'),
      const SizedBox(height: SvSpace.s8),
      _Overview(
        enquiries: enquiries(),
        admissions: admissions().map(
          (List<AdmissionRecord> a) => a
              .where(
                (AdmissionRecord r) =>
                    r.status != AdmissionStatus.admitted &&
                    r.status != AdmissionStatus.closed,
              )
              .toList(),
        ),
        students: repo.students(s),
        guardians: repo.guardians(s),
        onReview: () => onOpenTab(admissionsTab),
      ),
      const SizedBox(height: SvSpace.s24),
      Semantics(
        header: true,
        child: Text(
          'Keep the academy moving.',
          style: SvType.h2.copyWith(color: c.textPrimary),
        ),
      ),
      const SizedBox(height: SvSpace.s12),
      if (ctx.isAdmin) ...<Widget>[
        SvNavRow(
          iconData: Icons.tune,
          title: 'Academy Setup',
          subtitle: '5 decisions waiting for the academy.',
          onTap: () => openPage(context, const AcademySetupScreen()),
        ),
        const SizedBox(height: SvSpace.s8),
      ],
      StreamBuilder<List<EnquiryRecord>>(
        stream: enquiries(),
        builder: (BuildContext context, AsyncSnapshot<List<EnquiryRecord>> e) {
          final int fresh = (e.data ?? const <EnquiryRecord>[])
              .where((EnquiryRecord r) => r.status == 'new')
              .length;
          return SvNavRow(
            iconData: Icons.person_add_alt_outlined,
            title: 'Admissions',
            subtitle:
                '${fresh == 0 ? '' : '$fresh new · '}Review new enquiries '
                'and applicant progress.',
            onTap: () => onOpenTab(admissionsTab),
          );
        },
      ),
      const SizedBox(height: SvSpace.s8),
      SvNavRow(
        iconData: Icons.currency_rupee,
        title: 'Payments & Verification',
        subtitle: 'Review receipts, reconcile payments and update activation.',
        onTap: () => onOpenTab(feesTab),
      ),
      if (ctx.isAdmin) ...<Widget>[
        const SizedBox(height: SvSpace.s8),
        SvNavRow(
          iconData: Icons.format_list_bulleted,
          title: 'Activity Log',
          subtitle: 'Every change, who made it and when.',
          onTap: () => openPage(context, ActivityLogScreen(ctx: ctx)),
        ),
      ],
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
                (BuildContext context, AsyncSnapshot<List<MakeupRequest>> m) =>
                    NavRow(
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
                  (BuildContext context, AsyncSnapshot<List<StaffRecord>> st) {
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
          ],
        ],
      ),
      const SizedBox(height: SvSpace.s24),
      const _AcademyCard(),
    ];
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          SvSpace.screen,
          SvSpace.s16,
          SvSpace.screen,
          SvSpace.s48,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (int i = 0; i < children.length; i++)
              SvEntrance(index: i, child: children[i]),
          ],
        ),
      ),
    );
  }
}

/// Stitch "Overview": new enquiries on maroon over live counts.
class _Overview extends StatelessWidget {
  const _Overview({
    required this.enquiries,
    required this.admissions,
    required this.students,
    required this.guardians,
    required this.onReview,
  });

  final Stream<List<EnquiryRecord>> enquiries;
  final Stream<List<AdmissionRecord>> admissions;
  final Stream<List<StudentRecord>> students;
  final Stream<List<GuardianRecord>> guardians;
  final VoidCallback onReview;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final BorderRadius r = BorderRadius.circular(SvRadius.xl);
    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: r, boxShadow: SvShadow.card),
      child: Material(
        color: c.white,
        shape: RoundedRectangleBorder(
          borderRadius: r,
          side: BorderSide(color: c.divider),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            StreamBuilder<List<EnquiryRecord>>(
              stream: enquiries,
              builder: (BuildContext context, AsyncSnapshot<List<EnquiryRecord>> e) {
                final int? fresh = e.data
                    ?.where((EnquiryRecord r) => r.status == 'new')
                    .length;
                return Semantics(
                  button: true,
                  label:
                      '${fresh ?? 'Loading'} new enquiries, review in Admissions',
                  excludeSemantics: true,
                  child: InkWell(
                    onTap: onReview,
                    child: Container(
                      color: c.brandFill,
                      padding: const EdgeInsets.all(SvSpace.s16),
                      child: Row(
                        children: <Widget>[
                          Text(
                            fresh == null ? '…' : '$fresh',
                            style: SvType.statNumber.copyWith(
                              color: c.accentOnBrand,
                            ),
                          ),
                          const SizedBox(width: SvSpace.s12),
                          Expanded(
                            child: Text(
                              'New Enquiries',
                              style: SvType.title.copyWith(color: c.onBrand),
                            ),
                          ),
                          if ((fresh ?? 0) > 0)
                            Flexible(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: SvSpace.s12,
                                  vertical: SvSpace.s4,
                                ),
                                decoration: ShapeDecoration(
                                  color: c.gold300,
                                  shape: const StadiumBorder(),
                                ),
                                child: Text(
                                  'Pending review →',
                                  style: SvType.buttonSmall.copyWith(
                                    color: c.brandFill,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Expanded(
                    child: _Stat<AdmissionRecord>(
                      stream: admissions,
                      label: 'Admissions',
                    ),
                  ),
                  VerticalDivider(width: 1, color: c.divider),
                  Expanded(
                    child: _Stat<StudentRecord>(
                      stream: students,
                      label: 'Students',
                    ),
                  ),
                  VerticalDivider(width: 1, color: c.divider),
                  Expanded(
                    child: _Stat<GuardianRecord>(
                      stream: guardians,
                      label: 'Guardians',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One live count under the Overview header.
class _Stat<T> extends StatelessWidget {
  const _Stat({required this.stream, required this.label});

  final Stream<List<T>> stream;
  final String label;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return StreamBuilder<List<T>>(
      stream: stream,
      builder: (BuildContext context, AsyncSnapshot<List<T>> snap) {
        final String n = snap.hasError
            ? '–'
            : snap.data == null
            ? '…'
            : '${snap.data!.length}';
        return MergeSemantics(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: SvSpace.s12,
              horizontal: SvSpace.s4,
            ),
            child: Column(
              children: <Widget>[
                Text(
                  n,
                  style: SvType.statNumber.copyWith(color: c.textPrimary),
                ),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: SvType.caption.copyWith(color: c.textSecondaryAa),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Stitch closing card: the academy courtyard under a maroon fade.
class _AcademyCard extends StatelessWidget {
  const _AcademyCard();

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
            height: 120,
            child: Image.asset(
              'assets/stitch/admin_hero.jpg',
              fit: BoxFit.cover,
              excludeFromSemantics: true,
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 121,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    c.brandFill.withValues(alpha: 0.15),
                    c.brandFill,
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              SvSpace.s20,
              112,
              SvSpace.s20,
              SvSpace.s20,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'SAMAVEDA MUSIC ACADEMY',
                  style: SvType.overline.copyWith(
                    color: c.accentOnBrand,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: SvSpace.s4),
                Text(
                  'Your academy, at a glance.',
                  style: SvType.h2.copyWith(color: c.onBrand),
                ),
              ],
            ),
          ),
        ],
      ),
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

/// Figma AM01 "More — admin" (`12815:6790`): everything that isn't a daily
/// task. Rows whose screens are not built yet open a pending card (D84).
class _MoreTab extends StatelessWidget {
  const _MoreTab({required this.ctx, required this.onOpenTab});

  final AdminContext ctx;
  final ValueChanged<int> onOpenTab;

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

  Future<void> _signOut(BuildContext context) async {
    final bool ok = await confirm(
      context,
      title: 'Sign Out of SaMaVeDa?',
      message:
          'You will return to the public app. Sign in again with '
          'your work email to manage the academy.',
      action: 'Sign out',
    );
    if (ok) ctx.identity.signOut();
  }

  /// Stitch bs-more: branch staff get only their desk tools.
  Widget _staff(BuildContext context) => BrandPage(
    title: 'More & Account',
    header: AdminHero(
      scope: ctx.scope,
      section: 'Branch Staff',
      title: 'More & Account',
    ),
    children: <Widget>[
      const SizedBox(height: SvSpace.s16),
      RecordTile(
        initial: (ctx.session.label ?? 'S')[0],
        title: ctx.session.label ?? 'Branch Staff',
        subtitle: 'Branch Staff · ${ctx.scope} Only',
      ),
      const SizedBox(height: SvSpace.s16),
      const SectionHeader(title: 'Branch Desk Tools'),
      NavRow(
        icon: Icons.notifications_none_outlined,
        title: 'Branch Notifications',
        subtitle: '${ctx.scope} alerts & demo reminders',
        onTap: () => openPage(context, AdminNotificationsScreen(ctx: ctx)),
      ),
      NavRow(
        icon: Icons.shield_outlined,
        title: 'Privacy & Terms',
        subtitle: 'Academy operational policy',
        onTap: () => openPage(context, const PrivacyTermsScreen()),
      ),
      const SizedBox(height: SvSpace.s24),
      PillButton.outlined(
        label: 'Sign out',
        onPressed: () => _signOut(context),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    if (!ctx.isAdmin) return _staff(context);
    final TextTheme text = Theme.of(context).textTheme;
    return BrandPage(
      title: 'More & Settings',
      header: const AdminHero(section: 'More', title: 'More & Settings'),
      children: <Widget>[
        const SizedBox(height: SvSpace.s20),
        const SectionHeader(title: 'Operations & Setup'),
        NavRow(
          icon: Icons.receipt_long_outlined,
          title: 'Payments & Verification',
          subtitle: 'Review fees and payments',
          onTap: () => onOpenTab(_HomeTab.feesTab),
        ),
        if (ctx.isAdmin)
          NavRow(
            icon: Icons.history_outlined,
            title: 'Activity log',
            subtitle: 'Read-only admin audit trail',
            onTap: () => openPage(context, ActivityLogScreen(ctx: ctx)),
          ),
        NavRow(
          icon: Icons.notifications_none_outlined,
          title: 'Notifications',
          subtitle: 'Operational alerts and queue notices',
          onTap: () => openPage(context, AdminNotificationsScreen(ctx: ctx)),
        ),
        NavRow(
          icon: Icons.rule_outlined,
          title: 'Academy setup',
          subtitle:
              '${academyDecisions.length} decisions awaiting owner approval',
          onTap: () => openPage(context, const AcademySetupScreen()),
        ),
        NavRow(
          icon: Icons.layers_outlined,
          title: 'Teaching setup',
          subtitle: 'Blocked by Academy Decision 5',
          onTap: () => openPage(context, const TeachingSetupScreen()),
        ),
        const SizedBox(height: SvSpace.s16),
        const SectionHeader(title: 'People and classes'),
        if (ctx.isAdmin)
          NavRow(
            icon: Icons.badge_outlined,
            title: 'Staff',
            subtitle: 'Teachers and front-desk accounts',
            onTap: () => openPage(context, StaffScreen(ctx: ctx)),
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
        const SizedBox(height: SvSpace.s16),
        const SectionHeader(title: 'Account & Session'),
        NavRow(
          icon: Icons.account_circle_outlined,
          title: 'Account & Session Info',
          subtitle: ctx.session.label ?? ctx.session.role.name,
          onTap: () => showSvDialog(
            context,
            title: 'Account & Session Info',
            message:
                'Role: ${ctx.isAdmin ? 'Academy Admin' : 'Branch Staff'}\n'
                'Branch scope: ${ctx.isAdmin ? 'All Branches' : ctx.session.branches.map(branchName).join(', ')}\n'
                'Additional admin sign-in rules await Academy Decision 3.',
            actionLabel: 'OK',
          ),
        ),
        const SizedBox(height: SvSpace.s24),
        PillButton.outlined(
          label: 'Sign out',
          // Same confirmation as every other role (design decision D8).
          onPressed: () => _signOut(context),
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
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return DetailPage(
      title: 'Activity log',
      header: const AdminHero(
        section: 'Admin only',
        title: 'Activity Log',
        subtitle: 'Latest 50 changes',
        status: 'Read-Only',
      ),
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
          builder: (BuildContext context, List<AuditEntry> list) => Column(
            children: <Widget>[
              for (final AuditEntry e in list)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: SvSpace.s8),
                  padding: const EdgeInsets.all(SvSpace.s12),
                  decoration: BoxDecoration(
                    color: c.white,
                    borderRadius: BorderRadius.circular(SvRadius.lg),
                    border: Border.all(color: c.divider),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        _labels[e.action] ?? e.action,
                        style: SvType.bodyBold.copyWith(color: c.textPrimary),
                      ),
                      Text(
                        when(e, DateTime.now()),
                        style: SvType.caption.copyWith(
                          color: c.textSecondaryAa,
                        ),
                      ),
                      if (e.targetId.isNotEmpty)
                        Text(
                          'Ref: ${e.targetType} ${e.targetId}',
                          style: SvType.caption.copyWith(
                            color: c.textSecondaryAa,
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: SvSpace.s12),
        Text(
          'Read-only. Entries are written by the server, never edited.',
          style: SvType.support.copyWith(color: c.textSecondaryAa),
        ),
      ],
    );
  }
}
