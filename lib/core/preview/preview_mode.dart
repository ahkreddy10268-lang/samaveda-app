import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';

/// Local design-preview mode: explore every role with synthetic data and no
/// real authentication.
///
/// On only when BOTH hold:
/// - the app is a debug build (`kDebugMode`; false in profile and release),
/// - it was started with `--dart-define=PREVIEW_AUTH=true` (exact text).
///
/// Anything else, including a missing or misspelt flag, is off (fail closed).
/// Because [enabled] is a compile-time constant, release builds drop all
/// preview code. Preview never calls Firebase and never grants server access.
abstract final class PreviewMode {
  /// `--dart-define=PREVIEW_AUTH=true`: preview with no backend at all.
  static const bool previewAuth =
      kDebugMode && String.fromEnvironment('PREVIEW_AUTH') == 'true';

  /// `--dart-define=OPEN_LOGIN=true` (owner decision 2026-12-18, debug only):
  /// every sign-in accepts anything, even blank, and opens the role chosen
  /// on role selection with synthetic data, while guest features keep the
  /// configured backend. Remove before any release.
  static const bool openLogin =
      kDebugMode && String.fromEnvironment('OPEN_LOGIN') == 'true';

  static const bool enabled = previewAuth || openLogin;

  /// Open login: the role row tapped on role selection (G06), by role name.
  static String? openRole;

  /// Preview is a no-backend mode: combining it with a configured backend
  /// is ambiguous, so startup refuses it instead of silently picking one.
  static void checkCompatible({
    required bool preview,
    required bool backendEnabled,
  }) {
    if (preview && backendEnabled) {
      throw StateError(
        'PREVIEW_AUTH=true cannot be combined with BACKEND=emulator. '
        'Preview uses synthetic local data and never contacts a backend; '
        'start with one flag or the other.',
      );
    }
  }

  /// The same rule as [enabled], for tests.
  static bool resolve({required bool isDebug, required String flag}) =>
      isDebug && flag == 'true';

  static const String badgeText = 'Preview Mode — Synthetic Data';
}

/// Frames every route with the preview badge in a reserved strip under the
/// status bar, so it never covers a title or control.
class PreviewFrame extends StatelessWidget {
  const PreviewFrame({super.key, required this.child});

  final Widget child;

  static const double strip = 28;

  @override
  Widget build(BuildContext context) {
    final MediaQueryData mq = MediaQuery.of(context);
    final EdgeInsets padding = mq.padding.copyWith(top: mq.padding.top + strip);
    final EdgeInsets view = mq.viewPadding.copyWith(
      top: mq.viewPadding.top + strip,
    );
    return Stack(
      children: <Widget>[
        MediaQuery(
          data: mq.copyWith(padding: padding, viewPadding: view),
          child: child,
        ),
        Positioned(
          top: mq.padding.top + 3,
          left: 0,
          right: 0,
          child: const IgnorePointer(child: Center(child: PreviewBadge())),
        ),
      ],
    );
  }
}

/// Figma `bp/PreviewBadge`.
class PreviewBadge extends StatelessWidget {
  const PreviewBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final AppTokens tokens = AppTokens.of(context);
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: PreviewMode.badgeText,
      excludeSemantics: true,
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.2,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.m,
            vertical: AppSpace.xs,
          ),
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: tokens.link),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: tokens.link,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: AppSpace.s),
              Text(
                PreviewMode.badgeText,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: tokens.link,
                  fontSize: 11,
                  letterSpacing: 0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
