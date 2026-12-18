import 'package:animations/animations.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/platform/external_links.dart';
import '../../../design_system/design_system.dart';
import '../data/branch_catalog.dart';
import '../data/branch_stitch.dart';
import '../domain/branch.dart';

/// Our Branches — Google Stitch G24: search by branch or address, one
/// photo card per branch with its weekly timings, the help line and
/// "View Details". With [detailBuilder] a card grows into its detail page.
class BranchesScreen extends StatefulWidget {
  const BranchesScreen({
    super.key,
    required this.onBranchSelected,
    required this.onBack,
    this.branches,
    this.detailBuilder,
  });

  final ValueChanged<Branch> onBranchSelected;
  final VoidCallback onBack;

  /// Defaults to every branch, in Stitch order.
  final List<Branch>? branches;
  final Widget Function(BuildContext context, Branch branch)? detailBuilder;

  @override
  State<BranchesScreen> createState() => _BranchesScreenState();
}

class _BranchesScreenState extends State<BranchesScreen> {
  final TextEditingController _query = TextEditingController();

  @override
  void initState() {
    super.initState();
    _query.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  List<Branch> get _all =>
      widget.branches ??
      <Branch>[
        for (final BranchStitch s in BranchStitchContent.all)
          ?BranchCatalog.byId(s.id),
      ];

  List<Branch> get _visible {
    final String q = _query.text.trim().toLowerCase();
    if (q.isEmpty) return _all;
    return <Branch>[
      for (final Branch b in _all)
        if (BranchStitchContent.of(b.id) case final BranchStitch s
            when s.name.toLowerCase().contains(q) ||
                s.address.toLowerCase().contains(q))
          b,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final List<Branch> visible = _visible;
    return Material(
      color: c.background,
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            SvSpace.screen,
            SvSpace.s8,
            SvSpace.screen,
            SvSpace.s48 + SvSpace.s64,
          ),
          children: <Widget>[
            BackLogoBar(onBack: widget.onBack),
            const SizedBox(height: SvSpace.s16),
            SvEntrance(
              index: 0,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Semantics(
                    header: true,
                    child: Text(
                      'Our Branches',
                      style: SvType.h1.copyWith(color: c.textPrimary),
                    ),
                  ),
                  const SizedBox(height: SvSpace.s8),
                  Text(
                    'Find a sanctuary of classical learning near you.',
                    style: SvType.body.copyWith(color: c.textSecondaryAa),
                  ),
                ],
              ),
            ),
            const SizedBox(height: SvSpace.s16),
            _SearchField(controller: _query),
            const SizedBox(height: SvSpace.s16),
            AnimatedSize(
              duration: SvMotion.of(context).medium,
              curve: SvMotion.emphasized,
              alignment: Alignment.topCenter,
              child: AnimatedSwitcher(
                duration: SvMotion.of(context).normal,
                child: visible.isEmpty
                    ? _NoResults(
                        key: const ValueKey<String>('none'),
                        onReset: _query.clear,
                      )
                    : Column(
                        key: ValueKey<String>(
                          visible.map((Branch b) => b.id).join(),
                        ),
                        children: <Widget>[
                          for (final Branch b in visible)
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: SvSpace.s16,
                              ),
                              child: BranchCard(
                                branch: b,
                                onTap: () => widget.onBranchSelected(b),
                                detailBuilder: widget.detailBuilder,
                              ),
                            ),
                        ],
                      ),
              ),
            ),
            const _HelpCard(),
          ],
        ),
      ),
    );
  }
}

/// Back circle and logo, the Stitch top bar on guest detail pages.
class BackLogoBar extends StatelessWidget {
  const BackLogoBar({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Row(
      children: <Widget>[
        IconButton(
          tooltip: 'Back',
          onPressed: onBack,
          style: IconButton.styleFrom(
            minimumSize: const Size.square(SvTarget.min),
            backgroundColor: c.white,
            side: BorderSide(color: c.divider),
          ),
          icon: Icon(Icons.arrow_back_rounded, size: 18, color: c.primary),
        ),
        const SizedBox(width: SvSpace.s8),
        const SvLogo(),
      ],
    );
  }
}

/// A schedule line as Stitch writes it in the directory: "Violin — 2:00
/// PM", or "5:00 PM — Class timing" when no course is named.
String branchTimingLine((String, String) item) => item.$2 == 'Class timing'
    ? '${item.$1} — Class timing'
    : '${item.$2} — ${item.$1}';

/// Stitch branch card: photo, name, address, timings, phone, View Details.
class BranchCard extends StatelessWidget {
  const BranchCard({
    super.key,
    required this.branch,
    required this.onTap,
    this.detailBuilder,
  });

  final Branch branch;
  final VoidCallback onTap;
  final Widget Function(BuildContext context, Branch branch)? detailBuilder;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final SvMotion m = SvMotion.of(context);
    final BranchStitch? s = BranchStitchContent.of(branch.id);
    final ShapeBorder shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(SvRadius.x2l),
      side: BorderSide(color: c.divider),
    );
    Widget card(VoidCallback open) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          button: true,
          label: '${branch.title}. ${s?.address ?? ''}',
          excludeSemantics: true,
          child: SvPressScale(
            enabled: true,
            child: InkWell(
              onTap: () {
                SvHaptics.select();
                open();
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (s != null)
                    AspectRatio(
                      aspectRatio: 2.2,
                      child: Image.asset(
                        s.image,
                        fit: BoxFit.cover,
                        excludeFromSemantics: true,
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      SvSpace.s16,
                      SvSpace.s16,
                      SvSpace.s16,
                      SvSpace.s0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Text(
                          s?.name ?? branch.name,
                          style: SvType.h2.copyWith(color: c.textPrimary),
                        ),
                        if (s != null) ...<Widget>[
                          const SizedBox(height: SvSpace.s4),
                          _Address(s.address),
                          const SizedBox(height: SvSpace.s12),
                          Container(
                            padding: const EdgeInsets.all(SvSpace.s12),
                            decoration: BoxDecoration(
                              color: c.surface,
                              borderRadius: BorderRadius.circular(SvRadius.lg),
                              border: Border.all(color: c.divider),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                for (final (
                                      String day,
                                      List<(String, String)> items,
                                    )
                                    in s.schedule) ...<Widget>[
                                  if (day != s.schedule.first.$1)
                                    const SizedBox(height: SvSpace.s8),
                                  Text(
                                    day,
                                    style: SvType.overline.copyWith(
                                      color: c.accent,
                                    ),
                                  ),
                                  for (final (String, String) i in items)
                                    Text(
                                      branchTimingLine(i),
                                      style: SvType.caption.copyWith(
                                        color: c.textPrimary,
                                      ),
                                    ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            SvSpace.s12,
            SvSpace.s4,
            SvSpace.s8,
            SvSpace.s4,
          ),
          // Wrap: at large text the action drops under the phone chip.
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              const PhoneChip(),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Flexible(
                    child: SvTextAction(
                      label: 'View Details',
                      onPressed: open,
                      style: SvType.label.copyWith(color: c.primary),
                    ),
                  ),
                  Icon(Icons.arrow_forward_rounded, size: 16, color: c.primary),
                ],
              ),
            ],
          ),
        ),
      ],
    );
    final Widget Function(BuildContext, Branch)? builder = detailBuilder;
    if (builder == null) {
      return Material(
        color: c.white,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: card(onTap),
      );
    }
    return OpenContainer<void>(
      transitionDuration: m.reduced ? Duration.zero : m.slow,
      transitionType: ContainerTransitionType.fadeThrough,
      closedElevation: 0,
      openElevation: 0,
      closedColor: c.white,
      openColor: c.background,
      middleColor: c.background,
      closedShape: shape,
      tappable: false,
      closedBuilder: (BuildContext _, VoidCallback open) => card(open),
      openBuilder: (BuildContext ctx, VoidCallback _) => builder(ctx, branch),
    );
  }
}

class _Address extends StatelessWidget {
  const _Address(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: SvSpace.s4 / 2),
          child: Icon(Icons.location_on_outlined, size: 16, color: c.accent),
        ),
        const SizedBox(width: SvSpace.s4),
        Expanded(
          child: Text(
            text,
            style: SvType.caption.copyWith(color: c.textSecondaryAa),
          ),
        ),
      ],
    );
  }
}

/// Small gold-cream "call" chip with the academy number; taps to call.
class PhoneChip extends StatelessWidget {
  const PhoneChip({super.key});

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Semantics(
      button: true,
      label: 'Call ${BranchStitchContent.phone}',
      excludeSemantics: true,
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: () => callAcademy(context),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: SvTarget.min),
          child: Center(
            widthFactor: 1,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: SvSpace.s12,
                vertical: SvSpace.s4,
              ),
              decoration: ShapeDecoration(
                color: c.iconTile,
                shape: const StadiumBorder(),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(Icons.call_outlined, size: 14, color: c.primary),
                  const SizedBox(width: SvSpace.s4),
                  Text(
                    BranchStitchContent.phone,
                    style: SvType.caption.copyWith(color: c.primary),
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

/// Dials the academy help line; says so when no phone app can.
Future<void> callAcademy(BuildContext context) => ExternalLinks.open(
  context,
  ExternalLinks.phone(BranchStitchContent.phone),
  failure: 'Could not open the phone app. Call ${BranchStitchContent.phone}.',
);

class _HelpCard extends StatelessWidget {
  const _HelpCard();

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Semantics(
      button: true,
      label:
          'Need Help Choosing a Location? Call the academy at '
          '${BranchStitchContent.phone}',
      excludeSemantics: true,
      child: SvPressScale(
        enabled: true,
        child: Material(
          color: c.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(SvRadius.x2l),
            side: BorderSide(color: c.divider),
          ),
          child: InkWell(
            customBorder: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(SvRadius.x2l),
            ),
            onTap: () => callAcademy(context),
            child: Padding(
              padding: const EdgeInsets.all(SvSpace.s16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(Icons.support_agent, size: 20, color: c.accent),
                  const SizedBox(width: SvSpace.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Need Help Choosing a Location?',
                          style: SvType.title.copyWith(color: c.textPrimary),
                        ),
                        const SizedBox(height: SvSpace.s4),
                        Text(
                          'Call the academy at ${BranchStitchContent.phone} '
                          'for assistance.',
                          style: SvType.caption.copyWith(
                            color: c.textSecondaryAa,
                          ),
                        ),
                      ],
                    ),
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

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final OutlineInputBorder border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(SvRadius.full),
      borderSide: BorderSide(color: c.divider),
    );
    return TextField(
      controller: controller,
      textInputAction: TextInputAction.search,
      style: SvType.body.copyWith(color: c.textPrimary),
      decoration: InputDecoration(
        hintText: 'Search by branch or location',
        hintStyle: SvType.body.copyWith(color: c.textSecondaryAa),
        filled: true,
        fillColor: c.white,
        prefixIcon: Icon(Icons.search_rounded, color: c.textSecondaryAa),
        suffixIcon: controller.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Clear search',
                icon: Icon(Icons.close_rounded, color: c.textPrimary),
                onPressed: controller.clear,
              ),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: BorderSide(color: c.primary, width: 1.5),
        ),
      ),
    );
  }
}

class _NoResults extends StatelessWidget {
  const _NoResults({super.key, required this.onReset});

  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: SvSpace.s32),
      child: Column(
        children: <Widget>[
          Text(
            'No matching locations found.',
            textAlign: TextAlign.center,
            style: SvType.title.copyWith(color: c.textPrimary),
          ),
          const SizedBox(height: SvSpace.s4),
          Text(
            'Try searching with a different branch or location name.',
            textAlign: TextAlign.center,
            style: SvType.caption.copyWith(color: c.textSecondaryAa),
          ),
          const SizedBox(height: SvSpace.s12),
          SvTextAction(label: 'Reset Search', onPressed: onReset),
        ],
      ),
    );
  }
}
