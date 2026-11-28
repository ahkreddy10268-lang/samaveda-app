import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../core/widgets/app_bottom_nav.dart';

/// Guest tab shell: native system bars, ivory canvas, bottom tab bar.
///
/// Only the Home tab has a screen so far. Other tabs are reported through
/// [onTabSelected] for the host app's router to handle.
class GuestShell extends StatelessWidget {
  const GuestShell({
    super.key,
    required this.selectedIndex,
    required this.onTabSelected,
    required this.body,
  });

  final int selectedIndex;
  final ValueChanged<int> onTabSelected;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.systemBars,
      child: Scaffold(
        body: SafeArea(bottom: false, child: body),
        bottomNavigationBar: AppBottomNav(
          destinations: AppBottomNav.guestDestinations,
          selectedIndex: selectedIndex,
          onSelected: onTabSelected,
        ),
      ),
    );
  }
}
