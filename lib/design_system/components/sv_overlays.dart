import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../tokens/sv_colors.dart';
import '../tokens/sv_layout.dart';
import '../tokens/sv_motion.dart';
import '../tokens/sv_type.dart';
import 'sv_buttons.dart';

/// bp/Dialog content — background, radius 24, 340 wide, title, message,
/// Cancel text button and a primary or destructive pill.
class SvDialog extends StatelessWidget {
  const SvDialog({
    super.key,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
    this.cancelLabel = 'Cancel',
    this.destructive = false,
  });

  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;
  final String cancelLabel;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: title,
      child: Container(
        width: 340,
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
        decoration: BoxDecoration(
          color: c.background,
          borderRadius: BorderRadius.circular(SvRadius.x2l),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: SvType.cardTitle.copyWith(color: c.primary),
                ),
              ),
              const SizedBox(height: SvSpace.s12),
              Text(
                message,
                style: SvType.support.copyWith(color: c.textSecondaryAa),
              ),
              const SizedBox(height: SvSpace.s12),
              Padding(
                padding: const EdgeInsets.only(top: SvSpace.s8),
                child: Wrap(
                  alignment: WrapAlignment.end,
                  spacing: SvSpace.s8,
                  runSpacing: SvSpace.s8,
                  children: <Widget>[
                    _DialogText(
                      label: cancelLabel,
                      onPressed: () => Navigator.of(context).pop(false),
                    ),
                    SvPill(
                      label: actionLabel,
                      onPressed: onAction,
                      expand: false,
                      height: 48,
                      destructive: destructive,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DialogText extends StatelessWidget {
  const _DialogText({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onPressed,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(SvRadius.full),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(
              widthFactor: 1,
              child: Text(
                label,
                style: SvType.button.copyWith(color: c.primary),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows a dialog: scrim and dialog fade in 200 ms, dialog scales
/// 0.95 → 1. Returns true when the action was chosen.
Future<bool> showSvDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String actionLabel,
  String cancelLabel = 'Cancel',
  bool destructive = false,
}) async {
  final SvMotion m = SvMotion.of(context);
  final SvColors c = SvColors.of(context);
  final bool? result = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: cancelLabel,
    barrierColor: c.scrim.withValues(alpha: SvColors.scrimOpacity),
    transitionDuration: m.dialog,
    pageBuilder: (BuildContext ctx, _, _) => SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(SvSpace.s16),
          child: SvDialog(
            title: title,
            message: message,
            actionLabel: actionLabel,
            cancelLabel: cancelLabel,
            destructive: destructive,
            onAction: () => Navigator.of(ctx).pop(true),
          ),
        ),
      ),
    ),
    transitionBuilder:
        (BuildContext ctx, Animation<double> a, _, Widget child) {
          final Animation<double> curved = CurvedAnimation(
            parent: a,
            curve: Curves.easeOut,
          );
          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: Tween<double>(begin: m.enterScale, end: 1).animate(curved),
              child: child,
            ),
          );
        },
  );
  return result ?? false;
}

/// Bottom sheet route matching the handoff motion: the scrim fades in over
/// 200 ms, then the sheet slides up 320 ms on the emphasized curve. Closing
/// slides it down and fades the scrim together in 250 ms. Instant under
/// Reduce Motion. Drag-to-dismiss is not offered; a Close control is.
class SvSheetRoute<T> extends PopupRoute<T> {
  SvSheetRoute({
    required this.builder,
    required this.motion,
    required this.scrim,
  });

  final WidgetBuilder builder;
  final SvMotion motion;
  final Color scrim;

  static const Duration _scrimIn = Duration(milliseconds: 200);

  @override
  Color? get barrierColor => null; // drawn in buildTransitions

  @override
  bool get barrierDismissible => true;

  @override
  String? get barrierLabel => 'Close';

  @override
  Duration get transitionDuration =>
      motion.reduced ? Duration.zero : _scrimIn + motion.sheetIn;

  @override
  Duration get reverseTransitionDuration => motion.sheetOut;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> a,
    Animation<double> s,
  ) {
    return builder(context);
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final double split = motion.reduced
        ? 0
        : _scrimIn.inMilliseconds / transitionDuration.inMilliseconds;
    final Animation<double> scrimA = CurvedAnimation(
      parent: animation,
      curve: Interval(0, split == 0 ? 1 : split, curve: Curves.easeOut),
      reverseCurve: Curves.easeIn,
    );
    final Animation<double> slideA = CurvedAnimation(
      parent: animation,
      curve: Interval(split, 1, curve: SvMotion.emphasized),
      reverseCurve: Curves.easeIn,
    );
    return Stack(
      children: <Widget>[
        Positioned.fill(
          child: GestureDetector(
            onTap: () => Navigator.of(context).maybePop(),
            child: FadeTransition(
              opacity: scrimA,
              child: ColoredBox(
                color: scrim.withValues(alpha: SvColors.scrimOpacity),
              ),
            ),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(slideA),
            child: child,
          ),
        ),
      ],
    );
  }
}

/// Opens [child] in a bottom sheet: background colour, top radius 24,
/// grab handle, safe-area padding.
Future<T?> showSvSheet<T>(
  BuildContext context, {
  required Widget child,
  String? label,
}) {
  final SvColors c = SvColors.of(context);
  return Navigator.of(context).push<T>(
    SvSheetRoute<T>(
      motion: SvMotion.of(context),
      scrim: c.scrim,
      builder: (BuildContext ctx) => Semantics(
        scopesRoute: true,
        namesRoute: true,
        label: label,
        explicitChildNodes: true,
        child: Material(
          color: c.background,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(SvRadius.x2l),
          ),
          clipBehavior: Clip.antiAlias,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Container(
                    width: 36,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: SvSpace.s12),
                    decoration: BoxDecoration(
                      color: c.neutral300,
                      borderRadius: BorderRadius.circular(SvRadius.full),
                    ),
                  ),
                  child,
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// bp/Toast — text-primary fill, white-role text, radius 12. Fades in and
/// rises 8 px over 200 ms, stays 3 s, then fades out. Announced politely.
void showSvToast(BuildContext context, String message) =>
    svToaster(context)(message);

/// Takes the overlay now and returns a function that shows a toast later,
/// for messages shown after an `await` (when [context] may be gone).
/// A new toast replaces one still on screen.
void Function(String) svToaster(BuildContext context) {
  final OverlayState overlay = Overlay.of(context, rootOverlay: true);
  return (String message) {
    if (!overlay.mounted) return;
    if (_toast?.mounted ?? false) _toast!.remove();
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (BuildContext ctx) => _ToastHost(
        message: message,
        onDone: () {
          if (_toast == entry) _toast = null;
          entry.remove();
        },
      ),
    );
    _toast = entry;
    overlay.insert(entry);
  };
}

OverlayEntry? _toast;

class _ToastHost extends StatefulWidget {
  const _ToastHost({required this.message, required this.onDone});

  final String message;
  final VoidCallback onDone;

  @override
  State<_ToastHost> createState() => _ToastHostState();
}

class _ToastHostState extends State<_ToastHost> {
  bool _shown = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _shown = true);
      _timer = Timer(const Duration(seconds: 3), () {
        if (!mounted) return;
        setState(() => _shown = false);
        _timer = Timer(const Duration(milliseconds: 250), widget.onDone);
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final SvMotion m = SvMotion.of(context);
    return Positioned(
      left: SvSpace.s16,
      right: SvSpace.s16,
      bottom: MediaQuery.paddingOf(context).bottom + 96,
      child: IgnorePointer(
        child: AnimatedOpacity(
          opacity: _shown ? 1 : 0,
          duration: m.normal,
          child: AnimatedSlide(
            offset: _shown ? Offset.zero : Offset(0, m.offsetSmall / 47),
            duration: m.normal,
            curve: SvMotion.emphasized,
            child: Semantics(
              liveRegion: true,
              child: Material(
                color: c.textPrimary,
                borderRadius: BorderRadius.circular(SvRadius.lg),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Text(
                    widget.message,
                    style: SvType.support.copyWith(
                      height: 19 / 14,
                      color: c.background,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
