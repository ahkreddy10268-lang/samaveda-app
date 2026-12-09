import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';

import 'bp_home.dart';
import 'bp_kit.dart';
import 'bp_shell.dart';

/// Blueprint section 14 — Shared States. `Empty States Collection`
/// (`12475:16620`) and `Success States Collection` (`12475:16685`) are
/// implemented where each state occurs (BpEmpty / BpResultView). The
/// remaining frames are here; app-wide session states use Figma Product
/// Blueprint v2 G05–G08 in the session gate.

/// Figma `States / Network Error` (`12558:76704`).
class NetworkErrorState extends StatelessWidget {
  const NetworkErrorState({super.key, required this.onRetry, this.onOffline});

  final VoidCallback onRetry;
  final VoidCallback? onOffline;

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Connection Error',
    children: <Widget>[
      BpEmpty(
        icon: LucideIcons.wifiOff,
        title: 'No Internet Connection',
        message: 'Please check your internet connection and try again. Some features may be available offline.',
        primary: 'Try Again',
        onPrimary: onRetry,
        link: onOffline == null ? null : 'Go Offline',
        onLink: onOffline,
      ),
    ],
  );
}

/// Figma `States / Session Expired` (`12558:76773`).
class SessionExpiredState extends StatelessWidget {
  const SessionExpiredState({super.key, required this.onSignIn});

  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) => Material(
    color: Bp.canvas,
    child: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(SvSpace.s24),
        child: Center(
          child: BpEmpty(
            icon: LucideIcons.lockKeyhole,
            title: 'Session Expired',
            message: 'Your session has expired for security reasons. Please sign in again to continue.',
            primary: 'Sign In Again',
            onPrimary: onSignIn,
          ),
        ),
      ),
    ),
  );
}

/// Figma `States / List Loading` (`12558:77318`).
class ListLoadingState extends StatelessWidget {
  const ListLoadingState({super.key});

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Loading...',
    children: <Widget>[
      Semantics(
        label: 'Loading',
        child: Column(
          children: <Widget>[
            for (int i = 0; i < 6; i++) ...<Widget>[
              const Row(
                children: <Widget>[
                  BpSkeleton(height: 48, width: 48, radius: 8),
                  SizedBox(width: SvSpace.s12),
                  Expanded(
                    child: Column(
                      children: <Widget>[
                        BpSkeleton(),
                        SizedBox(height: SvSpace.s8),
                        BpSkeleton(height: 12),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: SvSpace.s16),
            ],
          ],
        ),
      ),
    ],
  );
}

/// Preview-only index of the shared-state frames, so each can be viewed
/// (D67). Never shown with real data.
class SharedStatesGallery extends StatelessWidget {
  const SharedStatesGallery({super.key});

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Shared States',
    children: <Widget>[
      Text(
        'Preview only: the blueprint\'s shared-state frames.',
        style: Bp.sans(12, color: Bp.goldInk),
      ),
      for (final (String l, WidgetBuilder b) in <(String, WidgetBuilder)>[
        (
          'Network Error',
          (BuildContext c) => NetworkErrorState(
            onRetry: () => Navigator.of(c).maybePop(),
            onOffline: () => Navigator.of(c).maybePop(),
          ),
        ),
        (
          'Session Expired',
          (BuildContext c) =>
              SessionExpiredState(onSignIn: () => Navigator.of(c).maybePop()),
        ),
        ('List Loading', (_) => const ListLoadingState()),
        (
          'Dashboard Loading',
          (BuildContext c) => const Scaffold(
            backgroundColor: Bp.canvas,
            body: SafeArea(child: DashboardLoading()),
          ),
        ),
      ])
        BpMenuItem(
          icon: LucideIcons.layers,
          label: l,
          onTap: () => bpOpen(context, Builder(builder: b)),
        ),
    ],
  );
}
