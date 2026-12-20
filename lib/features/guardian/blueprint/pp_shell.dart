import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';
import '../../discover/discover_tab.dart';
import '../../identity/domain/session.dart';
import '../../student/blueprint/bp_kit.dart';
import '../../teacher/blueprint/tp_kit.dart';
import 'parent_data.dart';
import 'parent_stitch_child.dart';
import 'pp_comms.dart';
import '../presentation/parent_tabs.dart';

/// Data and actions for every Parent Experience screen.
class ParentScope extends InheritedWidget {
  const ParentScope({
    super.key,
    required this.data,
    required this.childIndex,
    required this.onSignOut,
    required this.selectTab,
    required this.selectChild,
    required super.child,
  });

  final ParentData data;
  final int childIndex;
  final VoidCallback onSignOut;
  final ValueChanged<int> selectTab;
  final ValueChanged<int> selectChild;

  /// The child being viewed; null when none is linked.
  ParentChild? get current =>
      data.children.isEmpty ? null : data.children[childIndex];

  /// Pages pushed on the app navigator sit above the shell, so they fall
  /// back to the shell's registered scope.
  // ponytail: one Parent shell at a time; use a nested navigator if that changes.
  static ParentScope? active;

  static ParentScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ParentScope>() ?? active!;

  @override
  bool updateShouldNotify(ParentScope old) =>
      data != old.data || childIndex != old.childIndex;
}

/// Pushes a Parent page.
void ppOpen(BuildContext context, Widget page) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

/// Returns to the shell and shows [tab]. The archived tabs (negative ids)
/// are pages inside the child profile now (D85), so they open as pages.
void ppGo(BuildContext context, int tab) {
  final ParentScope scope = ParentScope.of(context);
  if (tab < 0) {
    if (scope.current == null) return;
    return ppOpen(context, switch (tab) {
      ParentShell.progress => const ParentLearningProgress(),
      ParentShell.schedule => const ParentScheduleScreen(),
      _ => const ParentChildProfile(),
    });
  }
  Navigator.of(context).popUntil((Route<dynamic> r) => r.isFirst);
  scope.selectTab(tab);
}

/// Says why an action cannot run, in every build.
Future<void> ppUnavailable(
  BuildContext context,
  String action, [
  String reason = 'It opens once the academy connects it.',
]) => showBpDialog(
  context,
  icon: LucideIcons.info,
  title: 'Not available yet',
  message: '$action is not available yet. $reason',
  confirm: 'OK',
  cancel: '',
);

/// Runs an action that needs real records or a backend. Preview builds walk
/// the Figma flow ([simulate]); real accounts never fake success (D65).
Future<void> ppAct(
  BuildContext context, {
  required String action,
  required VoidCallback simulate,
  String reason = "It opens once the academy shares your child's classes.",
}) async {
  if (ParentScope.of(context).data.synthetic) return simulate();
  await ppUnavailable(context, action, reason);
}

/// Figma `Settings / Dialog — Sign Out` (`12612:80455`).
Future<void> ppSignOut(BuildContext context) async {
  final ParentScope scope = ParentScope.of(context);
  final bool ok = await showBpDialog(
    context,
    icon: LucideIcons.logOut,
    title: 'Sign Out of SaMaVeDa?',
    message:
        'You’ll need your registered mobile number and a one-time code to '
        'sign in again on this phone.',
    confirm: 'Sign Out',
    danger: true,
  );
  if (ok) scope.onSignOut();
}

/// The Parent app (Figma "Parent Experience v1.0", D80): bottom navigation
/// Home · Progress · Schedule · Communication · Profile, the tab each frame
/// highlights. Android Back on another tab returns Home.
class ParentShell extends StatefulWidget {
  const ParentShell({
    super.key,
    required this.session,
    required this.data,
    required this.onSignOut,
  });

  final ActiveSession session;
  final ParentData data;
  final VoidCallback onSignOut;

  static const int family = 0;
  static const int hub = 1;
  static const int discover = 2;
  static const int account = 3;

  /// Archived tab names kept for the archived screens' links.
  static const int home = family;
  static const int communication = hub;
  static const int progress = -1;
  static const int schedule = -2;
  static const int profile = -3;

  static const List<(IconData, String)> tabs = <(IconData, String)>[
    (LucideIcons.users, 'Family'),
    (LucideIcons.messagesSquare, 'Hub'),
    (LucideIcons.compass, 'Discover'),
    (LucideIcons.user, 'Account'),
  ];

  @override
  State<ParentShell> createState() => _ParentShellState();
}

class _ParentShellState extends State<ParentShell> {
  int _index = 0;
  int _child = 0;

  @override
  void dispose() {
    ParentScope.active = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final int child = _child < widget.data.children.length ? _child : 0;
    return ParentScope.active = ParentScope(
      data: widget.data,
      childIndex: child,
      onSignOut: widget.onSignOut,
      selectTab: (int i) => setState(() => _index = i),
      selectChild: (int i) => setState(() => _child = i),
      child: PopScope(
        canPop: _index == 0,
        onPopInvokedWithResult: (bool didPop, _) {
          if (!didPop) setState(() => _index = 0);
        },
        child: Scaffold(
          backgroundColor: Bp.canvas,
          body: SvTabStack(
            index: _index,
            children: <Widget>[
              const FamilyTab(),
              const AcademyMessages(),
              const DiscoverTab(),
              ParentAccountTab(session: widget.session),
            ],
          ),
          bottomNavigationBar: BpNavBar(
            index: _index,
            onSelected: (int i) => setState(() => _index = i),
            entries: ParentShell.tabs,
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------ kit

/// Gold 10/11 caps label ("QUICK ACTIONS", "TODAY'S CLASS").
class PpCaps extends StatelessWidget {
  const PpCaps(this.text, {super.key, this.top = 24});

  final String text;
  final double top;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: top, bottom: SvSpace.s12),
    child: Semantics(header: true, child: TpEyebrow(text)),
  );
}

/// Sand quick-action tiles, four to a row (`qa-row`: 86 high, 40 icon
/// circle, Manrope 10).
class PpQuickGrid extends StatelessWidget {
  const PpQuickGrid(this.items, {super.key});

  final List<(IconData, String, VoidCallback)> items;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints c) {
      final double w = (c.maxWidth - 3 * 10) / 4;
      return Wrap(
        spacing: 10,
        runSpacing: 10,
        children: <Widget>[
          for (final (IconData icon, String label, VoidCallback onTap) in items)
            SizedBox(
              width: w,
              child: Semantics(
                button: true,
                label: label,
                excludeSemantics: true,
                child: Material(
                  color: Bp.sand,
                  borderRadius: BorderRadius.circular(SvRadius.xl),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(SvRadius.xl),
                    onTap: onTap,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 86),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 4,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFCF8EA),
                                shape: BoxShape.circle,
                                border: Border.all(color: Bp.border),
                              ),
                              child: Icon(icon, size: 16, color: Bp.maroon),
                            ),
                            const SizedBox(height: SvSpace.s8),
                            Text(
                              label,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              style: Bp.sans(10, weight: Bp.medium),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}

/// Sand stat box: Cormorant value over a muted label (`stat-box`).
class PpStat extends StatelessWidget {
  const PpStat(this.value, this.label, {super.key, this.sub});

  final String value;
  final String label;
  final String? sub;

  @override
  Widget build(BuildContext context) {
    final String? s = sub;
    if (s == null) return SvStatTile(value: value, label: label);
    final SvColors c = SvColors.of(context);
    return Container(
      padding: const EdgeInsets.all(SvSpace.s16),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(SvRadius.xl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(label, style: SvType.label.copyWith(color: c.textSecondaryAa)),
          const SizedBox(height: 6),
          Text(value, style: SvType.statLarge.copyWith(color: c.primary)),
          const SizedBox(height: 2),
          Text(s, style: SvType.meta.copyWith(color: c.textSecondaryAa)),
        ],
      ),
    );
  }
}

/// Two-column grid of [children].
class PpGrid extends StatelessWidget {
  const PpGrid(this.children, {super.key, this.columns = 2});

  final List<Widget> children;
  final int columns;

  @override
  Widget build(BuildContext context) => Column(
    children: <Widget>[
      for (int r = 0; r < children.length; r += columns)
        Padding(
          padding: EdgeInsets.only(top: r == 0 ? 0 : 10),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (int i = r; i < r + columns; i++) ...<Widget>[
                  if (i > r) const SizedBox(width: 10),
                  Expanded(
                    child: i < children.length
                        ? children[i]
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
        ),
    ],
  );
}

/// Sand card with a Cormorant title (`Enrollment Details`, `Leave Records`).
class PpCard extends StatelessWidget {
  const PpCard({
    super.key,
    required this.children,
    this.title,
    this.trailing,
    this.fill = Bp.sand,
    this.onTap,
  });

  final String? title;
  final Widget? trailing;
  final List<Widget> children;
  final Color fill;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final String? t = title;
    final Widget? tr = trailing;
    return Padding(
      padding: const EdgeInsets.only(top: SvSpace.s16),
      child: Material(
        color: fill,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(SvSpace.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (t != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: SvSpace.s12),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Semantics(
                            header: true,
                            child: Text(t, style: Bp.serif(20)),
                          ),
                        ),
                        // Shrinks and wraps at large text sizes.
                        if (tr != null) ...<Widget>[
                          const SizedBox(width: SvSpace.s8),
                          Flexible(child: tr),
                        ],
                      ],
                    ),
                  ),
                ...children,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Label/value row inside a [PpCard].
class PpRow extends StatelessWidget {
  const PpRow(this.label, this.value, {super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Text(label, style: Bp.sans(12, color: Bp.muted)),
        ),
        const SizedBox(width: SvSpace.s12),
        Expanded(
          flex: 2,
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: Bp.sans(12, weight: Bp.medium),
          ),
        ),
      ],
    ),
  );
}

/// Gold text link ("View All ›", "View on Map ›").
class PpLink extends StatelessWidget {
  const PpLink(this.label, {super.key, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 40),
        padding: const EdgeInsets.symmetric(horizontal: SvSpace.s4),
      ),
      child: Text(
        label,
        style: Bp.sans(12, weight: Bp.bold, color: Bp.goldInk),
      ),
    ),
  );
}

/// White row card: title, body, trailing meta (conversations, classes).
class PpTile extends StatelessWidget {
  const PpTile({
    super.key,
    required this.title,
    this.body,
    this.meta,
    this.leading,
    this.onTap,
    this.fill = Bp.white,
    this.bold = false,
  });

  final String title;
  final String? body;
  final Widget? meta;
  final Widget? leading;
  final VoidCallback? onTap;
  final Color fill;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final String? b = body;
    final Widget? l = leading;
    final Widget? m = meta;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: fill,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: <Widget>[
                  if (l != null) ...<Widget>[
                    l,
                    const SizedBox(width: SvSpace.s12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          title,
                          style: Bp.sans(
                            14,
                            weight: bold ? Bp.bold : Bp.semi,
                            color: bold ? Bp.maroon : Bp.ink,
                          ),
                        ),
                        if (b != null) ...<Widget>[
                          const SizedBox(height: 3),
                          Text(
                            b,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Bp.sans(12, color: Bp.muted),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (m != null) ...<Widget>[
                    const SizedBox(width: SvSpace.s8),
                    m,
                  ],
                  if (onTap != null && m == null)
                    const Icon(
                      LucideIcons.chevronRight,
                      size: 18,
                      color: Bp.chevron,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Maroon date block ("20 / AUG").
class PpDate extends StatelessWidget {
  const PpDate(this.day, this.month, {super.key});

  final String day;
  final String month;

  @override
  Widget build(BuildContext context) => Container(
    width: 48,
    height: 52,
    decoration: BoxDecoration(
      color: Bp.maroon,
      borderRadius: BorderRadius.circular(SvRadius.lg),
    ),
    alignment: Alignment.center,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(day, style: Bp.serif(20, color: Bp.white)),
        Text(
          month,
          style: Bp.sans(9, weight: Bp.bold, color: Bp.white),
        ),
      ],
    ),
  );
}

/// Simple vertical bar chart (weekly minutes, monthly trends).
class PpBars extends StatelessWidget {
  const PpBars(
    this.values,
    this.labels, {
    super.key,
    this.height = 96,
    this.top,
    this.highlight,
  });

  final List<double> values;
  final List<String> labels;
  final double height;
  final List<String>? top;
  final int? highlight;

  @override
  Widget build(BuildContext context) {
    final List<String>? t = top;
    return Semantics(
      label: <String>[
        for (int i = 0; i < values.length; i++)
          '${labels[i]} ${t?[i] ?? '${(values[i] * 100).round()}%'}',
      ].join(', '),
      excludeSemantics: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          for (int i = 0; i < values.length; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: SvSpace.s4),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    if (t != null && t[i].isNotEmpty)
                      Text(t[i], style: Bp.sans(9, weight: Bp.bold)),
                    const SizedBox(height: SvSpace.s4),
                    Container(
                      height: values[i] <= 0
                          ? 10
                          : (height * values[i]).clamp(4, height),
                      decoration: BoxDecoration(
                        color: values[i] <= 0
                            ? Bp.border
                            : i == highlight
                            ? Bp.gold
                            : Bp.maroon,
                        borderRadius: BorderRadius.circular(SvRadius.sm),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(labels[i], style: Bp.sans(10, color: Bp.muted)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Sand circle with a centered value (`68%` summary circles).
class PpCircle extends StatelessWidget {
  const PpCircle(this.value, {super.key, this.size = 80});

  final String value;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: const BoxDecoration(
      color: Color(0xFFEDE5D8),
      shape: BoxShape.circle,
    ),
    alignment: Alignment.center,
    child: Text(value, style: Bp.serif(22)),
  );
}

/// The frames' own empty state for a module, with an optional action.
Widget ppEmpty({
  required IconData icon,
  required String title,
  required String message,
  String? action,
  VoidCallback? onAction,
}) => TpEmpty(
  icon: icon,
  title: title,
  message: message,
  primary: action,
  onPrimary: onAction,
);
