import 'dart:math' as math;

import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../tokens/sv_haptics.dart';
import '../tokens/sv_motion.dart';

/// Tab body for the role shells: an [IndexedStack] (every tab keeps its
/// state) that fades through when the tab changes — the new tab fades in
/// and grows from 0.92 (motion guide §6). Instant under Reduce Motion.
class SvTabStack extends StatefulWidget {
  const SvTabStack({super.key, required this.index, required this.children});

  final int index;
  final List<Widget> children;

  @override
  State<SvTabStack> createState() => _SvTabStackState();
}

class _SvTabStackState extends State<SvTabStack>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: SvMotion.standard.page,
    value: 1,
  );

  @override
  void didUpdateWidget(SvTabStack old) {
    super.didUpdateWidget(old);
    if (old.index != widget.index && !SvMotion.of(context).reduced) {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Fade-through: the outgoing tab is gone at once; the incoming one
    // arrives over the last 70 % of the duration.
    final Animation<double> t = CurvedAnimation(
      parent: _c,
      curve: const Interval(0.3, 1, curve: SvMotion.emphasizedDecelerate),
    );
    return FadeTransition(
      opacity: t,
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.92, end: 1).animate(t),
        child: IndexedStack(index: widget.index, children: widget.children),
      ),
    );
  }
}

/// Fades a block up 8 px when it first appears, [index] × 50 ms after the
/// first (capped at 6, so long lists don't wait). Plays once per widget
/// life; static under Reduce Motion (motion guide §5 "Lists and feeds").
class SvEntrance extends StatelessWidget {
  const SvEntrance({super.key, required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final SvMotion m = SvMotion.of(context);
    if (m.reduced) return child;
    return child
        .animate(delay: m.stagger * math.min(index, 6))
        .fadeIn(duration: m.medium, curve: SvMotion.emphasizedDecelerate)
        .moveY(
          begin: m.offsetSmall,
          end: 0,
          duration: m.medium,
          curve: SvMotion.emphasizedDecelerate,
        );
  }
}

/// Text whose leading whole number counts up from 0 on first view
/// ("12", "92%", "₹ 4,500" keeps its prefix). Text without a number, and
/// Reduce Motion, show the value at once. Screen readers get the final
/// value only.
class SvCountUp extends StatelessWidget {
  const SvCountUp(this.value, {super.key, this.style});

  final String value;
  final TextStyle? style;

  static final RegExp _number = RegExp(r'\d[\d,]*');

  @override
  Widget build(BuildContext context) {
    final SvMotion m = SvMotion.of(context);
    final RegExpMatch? match = _number.firstMatch(value);
    final int? target = match == null
        ? null
        : int.tryParse(match.group(0)!.replaceAll(',', ''));
    if (m.reduced || match == null || target == null || target == 0) {
      return Text(value, style: style);
    }
    final bool grouped = match.group(0)!.contains(',');
    return Semantics(
      label: value,
      excludeSemantics: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: target.toDouble()),
        duration: m.countUp,
        curve: SvMotion.emphasizedDecelerate,
        builder: (BuildContext context, double v, _) {
          final String n = _format(v.round(), grouped);
          return Text(
            value.replaceRange(match.start, match.end, n),
            style: style,
          );
        },
      ),
    );
  }

  /// Indian digit grouping (12,34,567) when the source used commas.
  static String _format(int n, bool grouped) {
    final String s = n.toString();
    if (!grouped || s.length <= 3) return s;
    final String last3 = s.substring(s.length - 3);
    String rest = s.substring(0, s.length - 3);
    final List<String> parts = <String>[];
    while (rest.length > 2) {
      parts.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) parts.insert(0, rest);
    return '${parts.join(',')},$last3';
  }
}

/// Shakes its child sideways twice (4 px, 300 ms) with a light haptic
/// whenever [trigger] changes to a new non-null value — used for field
/// errors (motion guide §5). The haptic still fires under Reduce Motion;
/// the movement does not.
class SvShake extends StatefulWidget {
  const SvShake({super.key, required this.trigger, required this.child});

  final Object? trigger;
  final Widget child;

  @override
  State<SvShake> createState() => _SvShakeState();
}

class _SvShakeState extends State<SvShake> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: SvMotion.standard.medium,
  );

  @override
  void didUpdateWidget(SvShake old) {
    super.didUpdateWidget(old);
    if (widget.trigger != null && widget.trigger != old.trigger) {
      SvHaptics.light();
      if (!SvMotion.of(context).reduced) _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    child: widget.child,
    builder: (BuildContext context, Widget? child) {
      final double t = _c.value;
      // Two full swings that die away: sin(2 × 2π t) × 4 px × (1 − t).
      final double dx = math.sin(t * 4 * math.pi) * 4 * (1 - t);
      return Transform.translate(offset: Offset(dx, 0), child: child);
    },
  );
}
