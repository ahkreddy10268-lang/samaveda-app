import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';

import 'app_bottom_nav.dart';

/// Builds a shell's tab pages; [select] switches tab from inside a page.
typedef RoleTabsBuilder = List<Widget> Function(
  BuildContext context,
  ValueChanged<int> select,
);

/// One signed-in role's shell (design decision D2): tabs kept alive in an
/// [IndexedStack] under the shared bottom navigation. Android Back on any
/// tab but the first returns to the first tab, then leaves.
class RoleShell extends StatefulWidget {
  const RoleShell({super.key, required this.destinations, required this.tabs});

  final List<AppNavDestination> destinations;
  final RoleTabsBuilder tabs;

  @override
  State<RoleShell> createState() => _RoleShellState();
}

class _RoleShellState extends State<RoleShell> {
  int _index = 0;

  void _select(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _index == 0,
    onPopInvokedWithResult: (bool didPop, _) {
      if (!didPop) _select(0);
    },
    child: AnnotatedRegion<SystemUiOverlayStyle>(
      value: SvTheme.systemBars(Brightness.light),
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: IndexedStack(
            index: _index,
            children: widget.tabs(context, _select),
          ),
        ),
        bottomNavigationBar: AppBottomNav(
          destinations: widget.destinations,
          selectedIndex: _index,
          onSelected: _select,
        ),
      ),
    ),
  );
}
