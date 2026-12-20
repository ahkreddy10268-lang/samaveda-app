import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';

import '../../../core/widgets/home_widgets.dart';

import '../../../core/widgets/form_page.dart';
import '../../branches/data/branch_catalog.dart';
import '../../courses/data/course_catalog.dart';
import '../../identity/data/identity_service.dart';
import '../../identity/domain/session.dart';
import '../data/academy_repository.dart';

// Shared with other role shells; re-exported so admin files are unchanged.
export '../../../core/widgets/detail_page.dart';

String courseName(String id) => CourseCatalog.byId(id)?.name ?? id;
String branchName(String id) => BranchCatalog.byId(id)?.name ?? id;

/// Friendly text for server refusals.
String failureMessage(AcademyFailure f) => switch ((f.code, f.message)) {
  (_, 'live-data-disabled') =>
    'Only test records are allowed until the consent process is approved.',
  (_, 'account-disabled') => 'Your account has been disabled.',
  ('permission-denied', _) => "You don't have permission for this.",
  ('unauthenticated', _) => 'Please sign in again.',
  // A network failure is offline (G08/M06), not a server error.
  ('unavailable', _) =>
    'You’re offline. Connect to the internet and try again.',
  // Never show raw platform or server internals.
  ('internal' || 'unknown' || 'deadline-exceeded' || null, _) =>
    "Couldn't reach the academy server. Please try again.",
  _ => f.message,
};

/// Runs a privileged action. If the server asks for a fresh sign-in, asks
/// for the password, re-authenticates and retries once. Shows the outcome.
Future<bool> runPrivileged(
  BuildContext context,
  IdentityService identity,
  Future<void> Function() action, {
  required String success,
}) async {
  final void Function(String) toast = svToaster(context);
  void show(String m) => toast(m);
  try {
    await action();
    show(success);
    return true;
  } on AcademyFailure catch (f) {
    if (f.needsReauth && context.mounted) {
      final bool ok = await _confirmPassword(context, identity);
      if (ok && context.mounted) {
        return runPrivileged(context, identity, action, success: success);
      }
      return false;
    }
    show(failureMessage(f));
    return false;
  }
}

Future<bool> _confirmPassword(
  BuildContext context,
  IdentityService identity,
) async =>
    await showDialog<bool>(
      context: context,
      builder: (_) => _PasswordDialog(identity: identity),
    ) ??
    false;

/// Owns its controller so it outlives the dialog's closing animation.
class _PasswordDialog extends StatefulWidget {
  const _PasswordDialog({required this.identity});

  final IdentityService identity;

  @override
  State<_PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<_PasswordDialog> {
  final TextEditingController _pw = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _pw.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Confirm it’s you'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const Text(
          'For admin actions the academy needs a sign-in from the last '
          'hour. Enter your password to continue.',
        ),
        const SizedBox(height: SvSpace.s16),
        TextField(
          controller: _pw,
          obscureText: true,
          autofocus: true,
          decoration: brandInputDecoration(
            context,
            'Password',
          ).copyWith(errorText: _error),
        ),
      ],
    ),
    actions: <Widget>[
      TextButton(
        onPressed: () => Navigator.pop(context, false),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () async {
          try {
            await widget.identity.reauthenticate(_pw.text);
            if (context.mounted) Navigator.pop(context, true);
          } on AuthFailure catch (e) {
            setState(() => _error = e.message);
          }
        },
        child: const Text('Confirm'),
      ),
    ],
  );
}

/// Optional short note; returns null when cancelled, '' when left blank.
Future<String?> askNote(BuildContext context, String title) =>
    showDialog<String>(
      context: context,
      builder: (_) => _NoteDialog(title: title),
    );

class _NoteDialog extends StatefulWidget {
  const _NoteDialog({required this.title});

  final String title;

  @override
  State<_NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<_NoteDialog> {
  final TextEditingController _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: TextField(
      controller: _note,
      maxLength: 280,
      decoration: brandInputDecoration(context, 'Note (optional)'),
    ),
    actions: <Widget>[
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, _note.text.trim()),
        child: const Text('Confirm'),
      ),
    ],
  );
}

/// Small pill label: maroon for active/positive, sand otherwise.
class StatusChip extends StatelessWidget {
  const StatusChip(this.label, {super.key, this.strong = false});

  final String label;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: SvSpace.s8, vertical: 2),
      decoration: BoxDecoration(
        color: strong ? scheme.primary : scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(SvRadius.lg),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          letterSpacing: 0.5,
          color: strong ? scheme.onPrimary : scheme.primary,
        ),
      ),
    );
  }
}

/// A tappable record row (Figma Admin frames): optional initial disc, title,
/// subtitle, optional [tags] and a trailing chip.
class RecordTile extends StatelessWidget {
  const RecordTile({
    super.key,
    required this.title,
    required this.subtitle,
    this.chip,
    this.onTap,
    this.initial,
    this.tags = const <String>[],
  });

  final String title;
  final String subtitle;
  final Widget? chip;
  final VoidCallback? onTap;

  /// First letter shown in a maroon disc; null for no disc.
  final String? initial;
  final List<String> tags;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final String? letter = initial;
    return Padding(
      padding: const EdgeInsets.only(bottom: SvSpace.s8),
      child: Material(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(SvRadius.xl + 4),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: SvSpace.s16,
                vertical: SvSpace.s12,
              ),
              child: Row(
                children: <Widget>[
                  if (letter != null && letter.isNotEmpty) ...<Widget>[
                    ExcludeSemantics(
                      child: Container(
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: scheme.primary,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          letter.toUpperCase(),
                          style: text.titleLarge?.copyWith(
                            color: SvColors.of(context).gold300,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: SvSpace.s12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          title,
                          style: SvType.cardTitle.copyWith(
                            color: SvColors.of(context).primary,
                          ),
                        ),
                        Text(
                          subtitle,
                          style: text.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        if (tags.isNotEmpty) ...<Widget>[
                          const SizedBox(height: SvSpace.s8),
                          Wrap(
                            spacing: SvSpace.s8,
                            runSpacing: SvSpace.s4,
                            children: <Widget>[
                              for (final String t in tags) HomeTag(t),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  ?chip,
                  if (onTap != null)
                    Icon(Icons.chevron_right_rounded, color: scheme.primary),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Counts in one tonal strip (Figma Admin "pipeline" and "roles" strips).
class SummaryStrip extends StatelessWidget {
  const SummaryStrip({super.key, required this.items});

  /// (count, label) pairs.
  final List<(int, String)> items;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: SvSpace.s16,
        horizontal: SvSpace.s8,
      ),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(SvRadius.xl + 4),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          for (final (int n, String label) in items)
            Expanded(
              child: Semantics(
                label: '$n $label',
                excludeSemantics: true,
                child: Column(
                  children: <Widget>[
                    Text(
                      '$n',
                      style: text.titleLarge?.copyWith(
                        fontFamily: text.labelLarge?.fontFamily,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      // Figma strips use plain, untracked labels.
                      style: text.bodySmall?.copyWith(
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
  }
}

/// Loading / error / empty / data for a record stream.
class RecordStream<T> extends StatelessWidget {
  const RecordStream({
    super.key,
    required this.stream,
    required this.builder,
    required this.empty,
    this.emptyWidget,
  });

  final Stream<List<T>> stream;
  final Widget Function(BuildContext, List<T>) builder;
  final String empty;

  /// Replaces the compact [empty] note where Figma designs a full empty card.
  final Widget? emptyWidget;

  @override
  Widget build(BuildContext context) => StreamBuilder<List<T>>(
    stream: stream,
    builder: (BuildContext context, AsyncSnapshot<List<T>> snap) {
      if (snap.hasError) {
        return const _ListNote(
          icon: Icons.cloud_off_outlined,
          text: "Couldn't load records. Check your connection.",
        );
      }
      final List<T>? data = snap.data;
      // Skeleton shaped like the rows it replaces (D34).
      if (data == null) return const _ListSkeleton();
      if (data.isEmpty) {
        return emptyWidget ??
            _ListNote(icon: Icons.inbox_outlined, text: empty);
      }
      return builder(context, data);
    },
  );
}

/// "Test records only" banner shown on admin screens while live personal
/// data is switched off on the server.
class SyntheticDataBanner extends StatelessWidget {
  const SyntheticDataBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Semantics(
      container: true,
      child: Container(
        padding: const EdgeInsets.all(SvSpace.s12),
        decoration: BoxDecoration(
          color: scheme.surfaceContainer,
          borderRadius: BorderRadius.circular(SvRadius.lg),
          border: Border.all(color: scheme.secondary),
        ),
        child: Row(
          children: <Widget>[
            Icon(Icons.science_outlined, color: scheme.secondary, size: 20),
            const SizedBox(width: SvSpace.s8),
            Expanded(
              child: Text(
                'Test records only. Real student and guardian details stay '
                'off until the privacy and consent process is approved.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Label/value rows in one tonal card (Figma A03 and A05 detail cards).
class InfoCard extends StatelessWidget {
  const InfoCard(this.rows, {super.key});

  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: SvSpace.s16,
        vertical: SvSpace.s8,
      ),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(SvRadius.xl + 4),
      ),
      child: Column(
        children: <Widget>[
          for (final (String label, String value) in rows)
            MergeSemantics(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: SvSpace.s8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        label,
                        style: text.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(width: SvSpace.s16),
                    Expanded(
                      child: Text(
                        value,
                        textAlign: TextAlign.end,
                        style: text.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// "+91 ••••••••00": list screens show only the last two digits (Figma
/// A02); the full number stays on the record's detail page.
String maskedMobile(String mobile) {
  final String d = mobile.replaceAll(RegExp(r'\D'), '');
  if (d.length < 4) return '+91 ••••';
  return '+91 ${'•' * (d.length - 2)}${d.substring(d.length - 2)}';
}

/// Branches this session may act on.
List<String> branchesFor(ActiveSession s) => s.role == AppRole.admin
    ? <String>[for (final b in BranchCatalog.branches) b.id]
    : s.branches;

/// Opens [page] as a full-screen route.
void openPage(BuildContext context, Widget page) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

/// Compact designed empty/error note for record lists (review V-12).
class _ListNote extends StatelessWidget {
  const _ListNote({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: SvSpace.s8),
      padding: const EdgeInsets.all(SvSpace.s16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(SvRadius.xl),
      ),
      child: Row(
        children: <Widget>[
          Icon(icon, color: scheme.secondary),
          const SizedBox(width: SvSpace.s12),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

class _ListSkeleton extends StatelessWidget {
  const _ListSkeleton();

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Loading',
    child: Column(
      children: <Widget>[
        for (int i = 0; i < 3; i++)
          Container(
            height: 64,
            margin: const EdgeInsets.only(top: SvSpace.s8),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainer,
              borderRadius: BorderRadius.circular(SvRadius.xl),
            ),
          ),
      ],
    ),
  );
}

/// Stitch admin page header: "ADMIN PORTAL · …" overline, title, and for a
/// record an initials disc, a status chip and a subtitle (A04–A10).
class AdminHero extends StatelessWidget {
  const AdminHero({
    super.key,
    required this.section,
    required this.title,
    this.scope = 'Admin Portal',
    this.subtitle,
    this.status,
    this.initials = false,
    this.action,
  });

  final String section;
  final String title;

  /// "Admin Portal" for admins, the branch name for branch staff.
  final String scope;
  final String? subtitle;
  final String? status;
  final bool initials;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final String? sub = subtitle;
    final String? st = status;
    final Widget heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          '$scope · $section'.toUpperCase(),
          style: SvType.overline.copyWith(color: c.accent, letterSpacing: 1.2),
        ),
        const SizedBox(height: SvSpace.s4),
        Semantics(
          header: true,
          child: Text(title, style: SvType.h1.copyWith(color: c.textPrimary)),
        ),
        if (st != null) ...<Widget>[
          const SizedBox(height: SvSpace.s4),
          SvChip(
            label: st,
            tone: st == 'Active' ? SvChipTone.positive : SvChipTone.warning,
          ),
        ],
        if (sub != null) ...<Widget>[
          const SizedBox(height: SvSpace.s4),
          Text(sub, style: SvType.body.copyWith(color: c.textSecondaryAa)),
        ],
      ],
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (initials) ...<Widget>[
          SvInitialsDisc(title.isEmpty ? '?' : title[0]),
          const SizedBox(width: SvSpace.s12),
        ],
        Expanded(child: heading),
        ?action,
      ],
    );
  }
}

String capitalised(String s) =>
    s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
