import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Figma M06 "Offline — still signed in": a strip above a signed-in screen
/// while its lists come from the phone's saved copy (D89). The person stays
/// signed in; only a server rejection ends a session.
///
/// Figma's line ends "changes will wait", but academy changes go through
/// server functions that don't queue offline, so the app doesn't promise it.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  static const String text = 'You’re offline. Showing what you saw last.';

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    return Material(
      color: c.surfaceContainerHighest,
      child: SafeArea(
        bottom: false,
        child: Semantics(
          liveRegion: true,
          container: true,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: <Widget>[
                Icon(Icons.wifi_off_outlined, size: 18, color: c.onSurface),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    text,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: c.onSurface),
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

/// Puts [OfflineBanner] above [child] while [saved] is true. The child keeps
/// its state when the banner comes and goes.
class OfflineFrame extends StatelessWidget {
  const OfflineFrame({super.key, required this.saved, required this.child});

  final ValueListenable<bool> saved;
  final Widget child;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: saved,
    child: child,
    builder: (BuildContext context, bool offline, Widget? page) => Column(
      children: <Widget>[
        if (offline) const OfflineBanner(),
        Expanded(
          key: const ValueKey<String>('page'),
          child: MediaQuery.removePadding(
            context: context,
            removeTop: offline, // the banner already clears the status bar
            child: page!,
          ),
        ),
      ],
    ),
  );
}
