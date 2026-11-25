import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Maroon brand panel with a gold line-mandala, drawn in code.
///
/// Used where no approved photograph exists (e.g. branches): it reads as a
/// deliberate brand visual, never as a photo of a real place, and needs no
/// asset rights. [seed] rotates the mandala so neighbouring panels differ.
class BrandBackdrop extends StatelessWidget {
  const BrandBackdrop({
    super.key,
    this.seed = 0,
    this.alignment = const Alignment(0.85, 0),
    this.mandalaScale = 1.1,
    this.child,
  });

  final int seed;

  /// Where the mandala's centre sits inside the panel.
  final Alignment alignment;

  /// Mandala diameter as a multiple of the panel's shorter side.
  final double mandalaScale;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      excluding: child == null,
      // Clip: the mandala is deliberately larger than the panel.
      child: ClipRect(
        child: ColoredBox(
          color: scheme.primary,
          child: CustomPaint(
            painter: _MandalaPainter(
              color: scheme.secondary.withValues(alpha: 0.32),
              rotation: seed * math.pi / 11,
              alignment: alignment,
              scale: mandalaScale,
            ),
            child: child ?? const SizedBox.expand(),
          ),
        ),
      ),
    );
  }
}

class _MandalaPainter extends CustomPainter {
  const _MandalaPainter({
    required this.color,
    required this.rotation,
    required this.alignment,
    required this.scale,
  });

  final Color color;
  final double rotation;
  final Alignment alignment;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    final double r = size.shortestSide * scale / 2;
    final Offset c = alignment.alongSize(size);
    final Paint line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final Paint dot = Paint()..color = color;

    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(rotation);
    for (final double f in <double>[1, 0.78, 0.42, 0.18]) {
      canvas.drawCircle(Offset.zero, r * f, line);
    }
    // Outer and inner petal rings.
    void petals(int count, double inner, double outer, double width) {
      for (int i = 0; i < count; i++) {
        final double a = 2 * math.pi * i / count;
        final Path p = Path()
          ..moveTo(inner * math.cos(a), inner * math.sin(a))
          ..quadraticBezierTo(
            (inner + outer) / 2 * math.cos(a - width),
            (inner + outer) / 2 * math.sin(a - width),
            outer * math.cos(a),
            outer * math.sin(a),
          )
          ..quadraticBezierTo(
            (inner + outer) / 2 * math.cos(a + width),
            (inner + outer) / 2 * math.sin(a + width),
            inner * math.cos(a),
            inner * math.sin(a),
          );
        canvas.drawPath(p, line);
      }
    }

    petals(16, r * 0.42, r * 0.98, 0.2);
    petals(8, r * 0.18, r * 0.42, 0.45);
    for (int i = 0; i < 32; i++) {
      final double a = 2 * math.pi * (i + 0.5) / 32;
      canvas.drawCircle(
        Offset(r * 0.88 * math.cos(a), r * 0.88 * math.sin(a)),
        1.6,
        dot,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MandalaPainter old) =>
      old.color != color ||
      old.rotation != rotation ||
      old.alignment != alignment ||
      old.scale != scale;
}
