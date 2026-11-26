import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_bottom_nav.dart';
import '../../../core/widgets/brand_page.dart';
import '../../../core/widgets/nav_row.dart';
import '../../../core/widgets/pill_button.dart';
import '../../../core/widgets/section_header.dart';
import '../../identity/data/identity_service.dart';
import '../../identity/domain/session.dart';
import '../data/academy_records.dart';
import '../data/academy_repository.dart';
import 'admin_admissions.dart';
import 'admin_common.dart';
import 'admin_people.dart';
import 'admin_staff.dart';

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

  bool get _isAdmin => widget.session.role == AppRole.admin;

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
      if (_isAdmin)
        (
          const AppNavDestination(label: 'Staff', icon: Icons.badge_outlined),
          StaffTab(ctx: ctx),
        ),
      (
        const AppNavDestination(label: 'More', icon: Icons.more_horiz),
        _MoreTab(ctx: ctx),
      ),
    ];
    final int index = _index.clamp(0, tabs.length - 1);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.systemBars,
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

class _HomeTab extends StatelessWidget {
  const _HomeTab({required this.ctx, required this.onOpenTab});

  final AdminContext ctx;
  final ValueChanged<int> onOpenTab;

  @override
  Widget build(BuildContext context) {
    final AcademyRepository repo = ctx.repository;
    final ActiveSession s = ctx.session;
    final String scope = ctx.isAdmin
        ? 'Owner / Admin · all branches'
        : 'Branch staff · ${s.branches.map(branchName).join(', ')}';
    return BrandPage(
      title: 'Academy Overview',
      subtitle: scope,
      children: <Widget>[
        const SizedBox(height: AppSpace.l),
        const SyntheticDataBanner(),
        const SizedBox(height: AppSpace.l),
        Wrap(
          spacing: AppSpace.m,
          runSpacing: AppSpace.m,
          children: <Widget>[
            _Count<StudentRecord>(stream: repo.students(s), label: 'Students'),
            _Count<GuardianRecord>(
              stream: repo.guardians(s),
              label: 'Guardians',
            ),
            _Count<AdmissionRecord>(
              stream: repo
                  .admissions(s)
                  .map(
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
            _Count<EnquiryRecord>(
              stream: repo.enquiries(s),
              label: 'New enquiries',
            ),
          ],
        ),
        const SizedBox(height: AppSpace.xxl),
        const SectionHeader(title: 'Quick actions'),
        const SizedBox(height: AppSpace.m),
        NavRow(
          icon: Icons.inbox_outlined,
          title: 'Demo enquiries & admissions',
          subtitle: 'Review requests and move admissions forward',
          onTap: () => onOpenTab(1),
        ),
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
        if (ctx.isAdmin)
          NavRow(
            icon: Icons.badge_outlined,
            title: 'Invite staff',
            subtitle: 'Teachers, branch staff and admins',
            onTap: () => openPage(context, InviteStaffForm(ctx: ctx)),
          ),
      ],
    );
  }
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
        width: 160,
        child: Container(
          padding: const EdgeInsets.all(AppSpace.l),
          decoration: BoxDecoration(
            color: scheme.surfaceContainer,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  snap.hasError ? '–' : '${snap.data?.length ?? '…'}',
                  style: text.displaySmall?.copyWith(
                    fontSize: 28,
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

class _MoreTab extends StatelessWidget {
  const _MoreTab({required this.ctx});

  final AdminContext ctx;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return BrandPage(
      title: 'More',
      subtitle: ctx.session.label,
      children: <Widget>[
        if (ctx.isAdmin) ...<Widget>[
          const SizedBox(height: AppSpace.xl),
          const SectionHeader(title: 'Audit history'),
          const SizedBox(height: AppSpace.s),
          RecordStream<AuditEntry>(
            stream: ctx.repository.audit(),
            empty: 'No changes recorded yet.',
            builder: (BuildContext context, List<AuditEntry> entries) => Column(
              children: <Widget>[
                for (final AuditEntry e in entries)
                  RecordTile(
                    title: e.action,
                    subtitle:
                        '${e.actorRole} · ${e.targetType} ${e.targetId.substring(0, e.targetId.length.clamp(0, 8))}'
                        '${e.at == null ? '' : ' · ${e.at!.toLocal().toString().substring(0, 16)}'}',
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSpace.xxl),
        PillButton.outlined(label: 'Sign out', onPressed: ctx.identity.signOut),
        const SizedBox(height: AppSpace.s),
        Text(
          'Signed in as ${ctx.session.role.name}.',
          textAlign: TextAlign.center,
          style: text.bodySmall,
        ),
      ],
    );
  }
}
