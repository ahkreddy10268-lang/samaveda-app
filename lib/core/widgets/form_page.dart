import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import 'detail_scaffold.dart';

/// Form page: back button, Cormorant title, subtitle, optional [header]
/// (e.g. a progress row), scrolling [children] above a sticky primary CTA.
/// Shared by booking, sign-in and admin forms.
class FormPage extends StatelessWidget {
  const FormPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.onCta,
    required this.children,
    this.busy = false,
    this.header,
    this.showBack = true,
    this.busyLabel = 'Sending…',
  });

  final Widget? header;
  final bool showBack;
  final String title;
  final String subtitle;
  final String ctaLabel;

  /// Null disables the CTA.
  final VoidCallback? onCta;
  final List<Widget> children;

  /// Shows [busyLabel] on the CTA and blocks a second tap.
  final bool busy;
  final String busyLabel;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.systemBars,
      child: Scaffold(
        body: SafeArea(
          child: DetailScaffold(
            ctaLabel: busy ? busyLabel : ctaLabel,
            onCta: busy ? null : onCta,
            slivers: <Widget>[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.s,
                  AppSpace.s,
                  AppSpace.l,
                  AppSpace.xxl,
                ),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      if (showBack)
                        BackSquareButton(
                          tooltip: 'Back',
                          onPressed: () => Navigator.of(context).maybePop(),
                          background: scheme.surfaceContainer,
                          iconColor: scheme.primary,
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
                            const SizedBox(height: AppSpace.xs),
                            Text(
                              subtitle,
                              style: text.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            if (header case final Widget h) ...<Widget>[
                              const SizedBox(height: AppSpace.l),
                              h,
                            ],
                            ...children,
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The SaMaVeDa text-field style: white fill, 16 pt radius, grey outline,
/// maroon focus, red error.
InputDecoration brandInputDecoration(
  BuildContext context,
  String label, {
  String? hint,
}) {
  final ColorScheme scheme = Theme.of(context).colorScheme;
  final OutlineInputBorder border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppRadius.lg),
    borderSide: BorderSide(color: scheme.outline),
  );
  return InputDecoration(
    labelText: label,
    hintText: hint,
    filled: true,
    fillColor: Colors.white,
    border: border,
    enabledBorder: border,
    focusedBorder: border.copyWith(
      borderSide: BorderSide(color: scheme.primary, width: 1.5),
    ),
    errorBorder: border.copyWith(borderSide: BorderSide(color: scheme.error)),
  );
}
