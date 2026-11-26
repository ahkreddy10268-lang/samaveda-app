import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/detail_scaffold.dart';
import '../../../core/widgets/form_page.dart';
import '../../branches/data/branch_catalog.dart';
import '../../courses/data/course_catalog.dart';
import '../../identity/data/identity_service.dart';
import '../../identity/domain/session.dart';
import '../data/academy_repository.dart';

String courseName(String id) => CourseCatalog.byId(id)?.name ?? id;
String branchName(String id) => BranchCatalog.byId(id)?.name ?? id;

/// Friendly text for server refusals.
String failureMessage(AcademyFailure f) => switch ((f.code, f.message)) {
  (_, 'live-data-disabled') =>
    'Only test records are allowed until the consent process is approved.',
  (_, 'account-disabled') => 'Your account has been disabled.',
  ('permission-denied', _) => "You don't have permission for this.",
  ('unauthenticated', _) => 'Please sign in again.',
  // Never show raw platform or server internals.
  (
    'internal' || 'unknown' || 'unavailable' || 'deadline-exceeded' || null,
    _,
  ) =>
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
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  void show(String m) => messenger.showSnackBar(SnackBar(content: Text(m)));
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
        const Text('For security, enter your password to continue.'),
        const SizedBox(height: AppSpace.l),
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

/// Asks the user to confirm a consequential change.
Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
  bool destructive = false,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: destructive
                ? FilledButton.styleFrom(
                    backgroundColor: Theme.of(ctx).colorScheme.error,
                  )
                : null,
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;

/// Small pill label: maroon for active/positive, sand otherwise.
class StatusChip extends StatelessWidget {
  const StatusChip(this.label, {super.key, this.strong = false});

  final String label;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s, vertical: 2),
      decoration: BoxDecoration(
        color: strong ? scheme.primary : scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.md),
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

/// A tappable record row: title, subtitle, trailing chip.
class RecordTile extends StatelessWidget {
  const RecordTile({
    super.key,
    required this.title,
    required this.subtitle,
    this.chip,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final Widget? chip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.s),
      child: Material(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.l,
                vertical: AppSpace.m,
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(title, style: text.titleMedium),
                        Text(
                          subtitle,
                          style: text.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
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

/// Loading / error / empty / data for a record stream.
class RecordStream<T> extends StatelessWidget {
  const RecordStream({
    super.key,
    required this.stream,
    required this.builder,
    required this.empty,
  });

  final Stream<List<T>> stream;
  final Widget Function(BuildContext, List<T>) builder;
  final String empty;

  @override
  Widget build(BuildContext context) => StreamBuilder<List<T>>(
    stream: stream,
    builder: (BuildContext context, AsyncSnapshot<List<T>> snap) {
      if (snap.hasError) {
        return Padding(
          padding: const EdgeInsets.all(AppSpace.l),
          child: Text(
            "Couldn't load records. Check your connection.",
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        );
      }
      final List<T>? data = snap.data;
      if (data == null) {
        return const Padding(
          padding: EdgeInsets.all(AppSpace.xxl),
          child: Center(child: CircularProgressIndicator()),
        );
      }
      if (data.isEmpty) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpace.l),
          child: Text(
            empty,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        );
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
        padding: const EdgeInsets.all(AppSpace.m),
        decoration: BoxDecoration(
          color: scheme.surfaceContainer,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: scheme.secondary),
        ),
        child: Row(
          children: <Widget>[
            Icon(Icons.science_outlined, color: scheme.secondary, size: 20),
            const SizedBox(width: AppSpace.s),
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

/// Branches this session may act on.
List<String> branchesFor(ActiveSession s) => s.role == AppRole.admin
    ? <String>[for (final b in BranchCatalog.branches) b.id]
    : s.branches;

/// Admin detail page: back button, Cormorant title, subtitle, scrolling
/// [children], optional floating action.
class AdminPage extends StatelessWidget {
  const AdminPage({
    super.key,
    required this.title,
    this.subtitle,
    required this.children,
    this.action,
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final String? sub = subtitle;
    return Scaffold(
      floatingActionButton: action,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.s,
            AppSpace.s,
            AppSpace.l,
            96,
          ),
          children: <Widget>[
            Align(
              alignment: Alignment.centerLeft,
              child: BackSquareButton(
                tooltip: 'Back',
                onPressed: () => Navigator.of(context).maybePop(),
                background: scheme.surfaceContainer,
                iconColor: scheme.primary,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: AppSpace.s),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: text.displaySmall?.copyWith(
                        color: scheme.primary,
                        height: null,
                      ),
                    ),
                  ),
                  if (sub != null) ...<Widget>[
                    const SizedBox(height: AppSpace.xs),
                    Text(
                      sub,
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  ...children,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Opens [page] as a full-screen route.
void openPage(BuildContext context, Widget page) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
