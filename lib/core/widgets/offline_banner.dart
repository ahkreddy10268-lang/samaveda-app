import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';

/// Figma M06 "Offline — still signed in" above a signed-in screen while its
/// lists come from the phone's saved copy (D89). The person stays signed
/// in; only a server rejection ends a session.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  static const String text = SvOfflineBanner.text;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: SvColors.of(context).background,
    child: const SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          SvSpace.s16,
          SvSpace.s8,
          SvSpace.s16,
          SvSpace.s0,
        ),
        child: SvOfflineBanner(),
      ),
    ),
  );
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
