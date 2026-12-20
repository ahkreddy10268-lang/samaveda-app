import 'package:material_ui/material_ui.dart';

import '../../../core/content/academy_channels.dart';
import '../../../core/platform/external_links.dart';
import '../../../design_system/design_system.dart';
import '../../branches/presentation/branches_screen.dart';
import '../data/faq_stitch.dart';

/// Frequently Asked Questions — Google Stitch G33: search, category chips
/// and an accordion (first answer open), then "Still Have Questions?".
class FaqScreen extends StatefulWidget {
  const FaqScreen({
    super.key,
    required this.onBack,
    required this.onBookDemo,
    required this.onContact,
    required this.onBranches,
    required this.onWatchPractise,
  });

  static const String title = 'Frequently Asked Questions';

  final VoidCallback onBack;
  final VoidCallback onBookDemo;
  final VoidCallback onContact;
  final VoidCallback onBranches;
  final VoidCallback onWatchPractise;

  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {
  final TextEditingController _query = TextEditingController();
  String _filter = 'All';
  String? _open = FaqStitchContent.all.first.id;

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

  void _call() => ExternalLinks.open(
    context,
    AcademyChannels.call,
    failure: 'Could not open the phone app. Call ${AcademyChannels.phone}.',
  );

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final String q = _query.text.trim().toLowerCase();
    final List<FaqStitch> visible = <FaqStitch>[
      for (final FaqStitch f in FaqStitchContent.all)
        if ((_filter == 'All' || f.category == _filter) &&
            (q.isEmpty ||
                f.question.toLowerCase().contains(q) ||
                f.answer.toLowerCase().contains(q) ||
                f.category.toLowerCase().contains(q)))
          f,
    ];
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
            Semantics(
              header: true,
              child: Text(
                FaqScreen.title,
                style: SvType.h1.copyWith(color: c.textPrimary),
              ),
            ),
            const SizedBox(height: SvSpace.s8),
            Text(
              'Find helpful information before beginning your musical journey '
              'with SaMaVeDa.',
              style: SvType.body.copyWith(color: c.textSecondaryAa),
            ),
            const SizedBox(height: SvSpace.s16),
            _SearchField(controller: _query),
            const SizedBox(height: SvSpace.s8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: <Widget>[
                  for (final String f
                      in FaqStitchContent.categories) ...<Widget>[
                    if (f != FaqStitchContent.categories.first)
                      const SizedBox(width: SvSpace.s8),
                    _Chip(
                      label: f,
                      selected: f == _filter,
                      onTap: () => setState(() => _filter = f),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: SvSpace.s12),
            if (visible.isEmpty)
              _NoResults(
                onReset: () => setState(() {
                  _query.clear();
                  _filter = 'All';
                }),
              )
            else
              for (final FaqStitch f in visible)
                Padding(
                  padding: const EdgeInsets.only(bottom: SvSpace.s8),
                  child: FaqTile(
                    faq: f,
                    open: _open == f.id,
                    onToggle: () {
                      SvHaptics.select();
                      setState(() => _open = _open == f.id ? null : f.id);
                    },
                    onAction: switch (f.action) {
                      FaqAction.call => _call,
                      FaqAction.demo => widget.onBookDemo,
                      FaqAction.watch => widget.onWatchPractise,
                      null => null,
                    },
                  ),
                ),
            const SizedBox(height: SvSpace.s16),
            Container(
              padding: const EdgeInsets.all(SvSpace.s16),
              decoration: BoxDecoration(
                color: c.brandFill,
                borderRadius: BorderRadius.circular(SvRadius.x2l),
                boxShadow: SvShadow.elevated,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Semantics(
                    header: true,
                    child: Text(
                      'Still Have Questions?',
                      style: SvType.h2.copyWith(color: c.onBrand),
                    ),
                  ),
                  const SizedBox(height: SvSpace.s8),
                  Text(
                    'Our academy team can help you understand the available '
                    'learning options.',
                    style: SvType.caption.copyWith(color: c.onBrand),
                  ),
                  const SizedBox(height: SvSpace.s16),
                  SvPill(
                    label: 'Call ${AcademyChannels.phone}',
                    style: SvPillStyle.gold,
                    icon: Icons.call_outlined,
                    onPressed: _call,
                  ),
                  const SizedBox(height: SvSpace.s8),
                  SvPill(
                    label: 'Contact the Academy & Branches',
                    style: SvPillStyle.ghost,
                    trailingIcon: Icons.arrow_forward_rounded,
                    onPressed: widget.onContact,
                  ),
                ],
              ),
            ),
            const SizedBox(height: SvSpace.s12),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: SvSpace.s8,
              runSpacing: SvSpace.s8,
              children: <Widget>[
                SvPill(
                  label: 'Start Demo Request',
                  style: SvPillStyle.outlined,
                  onPressed: widget.onBookDemo,
                ),
                SvPill(
                  label: 'Explore Branches',
                  style: SvPillStyle.outlined,
                  onPressed: widget.onBranches,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Accordion card: category tag and question; the answer (and its button)
/// grows open below a hairline. The chevron turns as it opens.
class FaqTile extends StatelessWidget {
  const FaqTile({
    super.key,
    required this.faq,
    required this.open,
    required this.onToggle,
    this.onAction,
    this.badge,
  });

  /// Shown above the answer, e.g. "Academy confirmation needed".
  final String? badge;

  final FaqStitch faq;
  final bool open;
  final VoidCallback onToggle;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final SvMotion m = SvMotion.of(context);
    final VoidCallback? act = onAction;
    final String? actLabel = switch (faq.action) {
      FaqAction.call => 'Call ${AcademyChannels.phone}',
      FaqAction.demo => 'Start a Demo Request',
      FaqAction.watch => 'Open Watch & Practise',
      null => null,
    };
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: c.white,
        borderRadius: BorderRadius.circular(SvRadius.xl),
        border: Border.all(color: open ? c.primary : c.divider),
        boxShadow: SvShadow.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Semantics(
            button: true,
            expanded: open,
            label: faq.question,
            excludeSemantics: true,
            child: InkWell(
              onTap: onToggle,
              child: Padding(
                padding: const EdgeInsets.all(SvSpace.s16),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: SvSpace.s8,
                              vertical: SvSpace.s4 / 2,
                            ),
                            decoration: ShapeDecoration(
                              color: c.iconTile,
                              shape: const StadiumBorder(),
                            ),
                            child: Text(
                              faq.category,
                              style: SvType.caption.copyWith(
                                color: c.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(height: SvSpace.s8),
                          Text(
                            faq.question,
                            style: SvType.title.copyWith(color: c.primary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: SvSpace.s8),
                    AnimatedRotation(
                      turns: open ? 0.5 : 0,
                      duration: m.normal,
                      curve: SvMotion.emphasized,
                      child: Icon(Icons.expand_more_rounded, color: c.primary),
                    ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration: m.medium,
            curve: SvMotion.emphasized,
            alignment: Alignment.topCenter,
            child: !open
                ? const SizedBox(width: double.infinity)
                : Container(
                    padding: const EdgeInsets.fromLTRB(
                      SvSpace.s16,
                      SvSpace.s12,
                      SvSpace.s16,
                      SvSpace.s16,
                    ),
                    decoration: BoxDecoration(
                      border: Border(top: BorderSide(color: c.divider)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        if (badge case final String b) ...<Widget>[
                          SvChip(label: b, tone: SvChipTone.warning),
                          const SizedBox(height: SvSpace.s8),
                        ],
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            faq.answer,
                            style: SvType.body.copyWith(
                              color: c.textSecondaryAa,
                            ),
                          ),
                        ),
                        if (act != null && actLabel != null) ...<Widget>[
                          const SizedBox(height: SvSpace.s12),
                          SvPill(
                            label: actLabel,
                            expand: false,
                            trailingIcon: Icons.arrow_forward_rounded,
                            onPressed: act,
                          ),
                        ],
                      ],
                    ),
                  ),
          ),
        ],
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
        hintText: 'Search questions',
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

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: 'Show $label questions',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (!selected) SvHaptics.select();
          onTap();
        },
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: SvTarget.min),
          child: Center(
            widthFactor: 1,
            child: AnimatedContainer(
              duration: SvMotion.of(context).normal,
              curve: SvMotion.emphasized,
              padding: const EdgeInsets.symmetric(
                horizontal: SvSpace.s16,
                vertical: SvSpace.s4,
              ),
              decoration: ShapeDecoration(
                color: selected ? c.brandFill : c.white,
                shape: StadiumBorder(
                  side: BorderSide(color: selected ? c.brandFill : c.divider),
                ),
              ),
              child: Text(
                label,
                style: SvType.label.copyWith(
                  color: selected ? c.onBrand : c.textPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NoResults extends StatelessWidget {
  const _NoResults({required this.onReset});

  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: SvSpace.s24),
      child: Column(
        children: <Widget>[
          Icon(Icons.help_outline, size: 32, color: c.accent),
          const SizedBox(height: SvSpace.s8),
          Text(
            'No matching questions found.',
            textAlign: TextAlign.center,
            style: SvType.title.copyWith(color: c.textPrimary),
          ),
          const SizedBox(height: SvSpace.s4),
          Text(
            'Try another search or contact the academy for help.',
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
