import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import 'detail_scaffold.dart';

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

/// Detail page shared by every role shell: back button, Cormorant title, subtitle, scrolling
/// [children], optional floating action.
class DetailPage extends StatelessWidget {
  const DetailPage({
    super.key,
    required this.title,
    this.subtitle,
    required this.children,
    this.action,
    this.header,
  });

  /// Replaces the title and subtitle (Stitch admin headers).
  final Widget? header;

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
                  if (header case final Widget h)
                    h
                  else ...<Widget>[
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
