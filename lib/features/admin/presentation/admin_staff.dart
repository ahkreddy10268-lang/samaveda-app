import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';

import '../../../core/backend/backend.dart';
import '../../../core/widgets/form_page.dart';
import '../../../core/widgets/pending_feature_card.dart';
import '../../branches/data/branch_catalog.dart';
import '../../branches/domain/branch.dart';
import '../../entry/sign_in_screens.dart' show maskEmail;
import '../data/academy_records.dart';
import 'admin_common.dart';
import 'admin_shell.dart';

const Map<String, String> staffRoles = <String, String>{
  'teacher': 'Teacher',
  'staff': 'Branch staff',
  'admin': 'Admin',
};

/// Stitch A09 role descriptions.
const Map<String, String> roleDuties = <String, String>{
  'teacher': 'Teaches classes, takes attendance, adds practice notes',
  'staff': 'Handles front-desk enquiries at one branch',
  'admin': 'Full academy access across branches and payments',
};

/// Admin only: staff accounts, invitations, roles and access.
/// Stitch A08 over live accounts, opened from More › Staff (AM01, D84).
class StaffScreen extends StatefulWidget {
  const StaffScreen({super.key, required this.ctx});

  final AdminContext ctx;

  @override
  State<StaffScreen> createState() => _StaffScreenState();
}

class _StaffScreenState extends State<StaffScreen> {
  static const List<String> _filters = <String>[
    'All',
    'Teachers',
    'Branch Staff',
    'Admins',
    'Invited',
  ];
  int _filter = 0;

  bool _shows(StaffRecord s) => switch (_filter) {
    1 => s.role == 'teacher',
    2 => s.role == 'staff',
    3 => s.role == 'admin',
    4 => s.status == 'invited',
    _ => true,
  };

  AdminContext get ctx => widget.ctx;

  @override
  Widget build(BuildContext context) => DetailPage(
    action: FloatingActionButton.extended(
      heroTag: null,
      onPressed: () => openPage(context, InviteStaffForm(ctx: ctx)),
      icon: const Icon(Icons.person_add_alt),
      label: const Text('Invite staff'),
    ),
    title: 'Staff',
    header: const AdminHero(
      section: 'Staff',
      title: 'Staff',
      subtitle: 'Teachers, branch staff and admins',
    ),
    children: <Widget>[
      const SizedBox(height: SvSpace.s16),
      Wrap(
        spacing: SvSpace.s8,
        runSpacing: SvSpace.s8,
        children: <Widget>[
          for (int i = 0; i < _filters.length; i++)
            ChoiceChip(
              label: Text(_filters[i]),
              selected: _filter == i,
              onSelected: (_) => setState(() => _filter = i),
            ),
        ],
      ),
      const SizedBox(height: SvSpace.s12),
      StreamBuilder<List<StaffRecord>>(
        stream: ctx.repository.staff(),
        builder: (BuildContext c, AsyncSnapshot<List<StaffRecord>> a) {
          final List<StaffRecord> all = a.data ?? <StaffRecord>[];
          int n(bool Function(StaffRecord) f) => all.where(f).length;
          return SummaryStrip(
            items: <(int, String)>[
              (n((StaffRecord s) => s.role == 'admin'), 'Admin'),
              (n((StaffRecord s) => s.role == 'teacher'), 'Teacher'),
              (n((StaffRecord s) => s.role == 'staff'), 'Branch staff'),
              (n((StaffRecord s) => s.status == 'invited'), 'Invited'),
            ],
          );
        },
      ),
      const SizedBox(height: SvSpace.s16),
      RecordStream<StaffRecord>(
        stream: ctx.repository.staff(),
        empty: 'No staff yet. Invite your first team member.',
        builder: (BuildContext context, List<StaffRecord> list) => Column(
          children: <Widget>[
            for (final StaffRecord s in list)
              if (_shows(s))
                RecordTile(
                  initial: s.displayName.isEmpty ? null : s.displayName[0],
                  title: s.displayName,
                  // Role and branches, then email (Figma `12722:1687`).
                  subtitle:
                      '${staffRoles[s.role] ?? s.role}'
                      '${s.branches.isEmpty ? '' : ' · ${s.branches.map(branchName).join(', ')}'}'
                      '\n${s.email}',
                  chip: StatusChip(
                    capitalised(s.status),
                    strong: s.status == 'active',
                  ),
                  onTap: s.uid == ctx.session.uid
                      ? null
                      : () => _manage(context, s),
                ),
          ],
        ),
      ),
      const SizedBox(height: SvSpace.s8),
      const _AdminsOnlyNote(),
      const SizedBox(height: 80),
    ],
  );

  Future<void> _manage(BuildContext context, StaffRecord s) async {
    final bool disable = s.status != 'disabled';
    final bool ok = await confirm(
      context,
      title: disable
          ? 'Disable ${s.displayName}?'
          : 'Re-enable ${s.displayName}?',
      message: disable
          ? 'They lose access on their next check and cannot sign in. '
                'Screens already open may show their last results until '
                'then. You can enable the account again.'
          : 'They will be able to sign in again.',
      action: disable ? 'Disable' : 'Re-enable',
      destructive: disable,
    );
    if (ok && context.mounted) {
      await runPrivileged(
        context,
        ctx.identity,
        () => ctx.repository.setDisabled(s.uid, disabled: disable),
        success: disable ? 'Account disabled.' : 'Account re-enabled.',
      );
    }
  }
}

/// Why only admins reach this tab (the shell hides it for everyone else).
class _AdminsOnlyNote extends StatelessWidget {
  const _AdminsOnlyNote();

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(SvSpace.s16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(SvRadius.xl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Admins only',
            style: text.labelLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: SvSpace.s4),
          Text(
            'Only admins can invite, disable or re-enable accounts. Branch '
            'Staff see one branch and never verify payments.',
            style: text.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class InviteStaffForm extends StatefulWidget {
  const InviteStaffForm({
    super.key,
    required this.ctx,
    this.showTestLink = !kReleaseMode && Backend.mode == BackendMode.emulator,
  });

  final AdminContext ctx;

  /// Only local emulator builds may display the set-password link; every
  /// other build ignores any link and shows the pending-delivery state.
  final bool showTestLink;

  @override
  State<InviteStaffForm> createState() => _InviteStaffFormState();
}

class _InviteStaffFormState extends State<InviteStaffForm> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  String _role = 'teacher';
  final Set<String> _branches = <String>{};
  bool _busy = false;
  bool _tried = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() => _tried = true);
    final bool needsBranch = _role != 'admin';
    if (!_form.currentState!.validate() || (needsBranch && _branches.isEmpty)) {
      return;
    }
    if (_role == 'admin') {
      final bool ok = await confirm(
        context,
        title: 'Invite an admin?',
        message: 'Admins can see all academy records and manage every account.',
        action: 'Invite admin',
      );
      if (!ok || !mounted) return;
    }
    setState(() => _busy = true);
    String? link;
    final bool ok = await runPrivileged(
      context,
      widget.ctx.identity,
      () async => link = await widget.ctx.repository.inviteStaff(
        email: _email.text.trim(),
        displayName: _name.text.trim(),
        role: _role,
        branchIds: _role == 'admin' ? const <String>[] : _branches.toList(),
      ),
      success: 'Invitation saved.',
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) return;
    final String? invite = widget.showTestLink ? link : null;
    if (invite == null) {
      // Figma A10: the form is replaced by the honest result.
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => InvitationSavedScreen(
            ctx: widget.ctx,
            name: _name.text.trim(),
            role: staffRoles[_role] ?? _role,
            where: _role == 'admin'
                ? 'All branches'
                : _branches.map(branchName).join(', '),
            email: _email.text.trim(),
          ),
        ),
      );
      return;
    } else {
      await showDialog<void>(
        context: context,
        builder: (BuildContext c) => AlertDialog(
          title: const Text('Set-password link'),
          content: const Text(
            'Local test environment: email delivery is not connected, so the '
            'link is shown here instead of being emailed.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Clipboard.setData(ClipboardData(text: invite)),
              child: const Text('Copy link'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c),
              child: const Text('Done'),
            ),
          ],
        ),
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return FormPage(
      title: 'Invite staff',
      subtitle: widget.showTestLink
          ? 'Local test: the set-password link is shown here.'
          : "Saved as pending: invitation emails aren't set up yet.",
      // Nothing is emailed yet, so the action says what actually happens (D29).
      ctaLabel: 'Save invitation',
      busyLabel: 'Saving…',
      busy: _busy,
      onCta: _send,
      children: <Widget>[
        const SizedBox(height: SvSpace.s20),
        Form(
          key: _form,
          autovalidateMode: _tried
              ? AutovalidateMode.onUserInteraction
              : AutovalidateMode.disabled,
          child: Column(
            children: <Widget>[
              TextFormField(
                controller: _email,
                decoration: brandInputDecoration(context, 'Work email'),
                keyboardType: TextInputType.emailAddress,
                validator: (String? v) =>
                    RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                        .hasMatch((v ?? '').trim())
                    ? null
                    : 'Enter a valid email address',
              ),
              const SizedBox(height: SvSpace.s16),
              TextFormField(
                controller: _name,
                decoration: brandInputDecoration(context, 'Full name'),
                textCapitalization: TextCapitalization.words,
                validator: (String? v) =>
                    (v ?? '').trim().length < 2 ? 'Enter a name' : null,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: SvSpace.s20, bottom: SvSpace.s8),
          child: Text('Role', style: Theme.of(context).textTheme.titleMedium),
        ),
        // Stitch A09: each role says what it can do.
        for (final MapEntry<String, String> r in staffRoles.entries)
          SvNavRow(
            iconData: _role == r.key
                ? Icons.radio_button_checked
                : Icons.radio_button_off,
            title: r.value,
            subtitle: roleDuties[r.key],
            onTap: () => setState(() {
              _role = r.key;
              if (_role == 'staff' && _branches.length > 1) {
                _branches.retainAll(<String>{_branches.first});
              }
            }),
          ),
        if (_role != 'admin') ...<Widget>[
          Padding(
            padding: const EdgeInsets.only(
              top: SvSpace.s20,
              bottom: SvSpace.s8,
            ),
            child: Text(
              'Branches',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          Wrap(
            spacing: SvSpace.s8,
            runSpacing: SvSpace.s8,
            children: <Widget>[
              for (final Branch b in BranchCatalog.branches)
                FilterChip(
                  label: Text(b.name),
                  selected: _branches.contains(b.id),
                  onSelected: (bool on) => setState(() {
                    // Branch Staff work at one branch only.
                    if (on && _role == 'staff') _branches.clear();
                    on ? _branches.add(b.id) : _branches.remove(b.id);
                  }),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: SvSpace.s8),
            child: Text(
              _role == 'staff'
                  ? 'Branch Staff work at one branch only and have no payment '
                        'verification access.'
                  : 'Teachers can work at several branches.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          if (_tried && _branches.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: SvSpace.s8),
              child: Text(
                'Choose at least one branch',
                style: TextStyle(color: scheme.error, fontSize: 12),
              ),
            ),
        ] else
          Padding(
            padding: const EdgeInsets.only(top: SvSpace.s12),
            child: Text(
              'Admins have access to all branches.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
      ],
    );
  }
}

/// Stitch A10 as "Invitation saved, not sent" (`12706:3451`). Nothing was
/// emailed, so nothing here says it was.
class InvitationSavedScreen extends StatelessWidget {
  const InvitationSavedScreen({
    super.key,
    this.ctx,
    this.name,
    this.role,
    this.where,
    this.email,
  });

  final AdminContext? ctx;
  final String? name;
  final String? role;
  final String? where;
  final String? email;

  @override
  Widget build(BuildContext context) {
    final String? n = name;
    final String? e = email;
    final AdminContext? x = ctx;
    return DetailPage(
      title: 'Invite staff',
      header: const AdminHero(
        section: 'Staff',
        title: 'Invitation saved, not sent',
      ),
      children: <Widget>[
        const SizedBox(height: SvSpace.s12),
        Text(
          'The account and role are ready. Email delivery is not set up, so '
          'the academy must share sign-in steps another way for now.',
          style: SvType.body.copyWith(
            color: SvColors.of(context).textSecondaryAa,
          ),
        ),
        if (n != null) ...<Widget>[
          const SizedBox(height: SvSpace.s16),
          const SvSectionHeader(title: 'Invitation'),
          const SizedBox(height: SvSpace.s8),
          InfoCard(<(String, String)>[
            ('Name', n),
            ('Role', role ?? ''),
            ('Where', where ?? ''),
            if (e != null) ('Email', maskEmail(e)),
          ]),
        ],
        const SizedBox(height: SvSpace.s16),
        const SvSectionHeader(title: 'What happens next'),
        const SizedBox(height: SvSpace.s8),
        for (final (int i, String t) in const <(int, String)>[
          (1, 'The academy shares the sign-in steps with them'),
          (2, 'They set a password (Account Activation)'),
          (3, 'They appear as Active in Staff'),
        ])
          SvInfoRow(label: '$i', value: t),
        const SizedBox(height: SvSpace.s12),
        const PendingFeatureCard(
          icon: Icons.send_outlined,
          title: 'Email invitations',
          message: 'Send the set-password email automatically.',
          waitingFor: 'Academy decision 3: email provider and sender.',
        ),
        const SizedBox(height: SvSpace.s16),
        SvPill(
          label: 'Back to staff',
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        if (x != null)
          SvTextAction(
            label: 'Invite Another Person',
            onPressed: () => Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(builder: (_) => InviteStaffForm(ctx: x)),
            ),
          ),
      ],
    );
  }
}
