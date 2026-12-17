import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../models/workout.dart';
import '../utils/numbers.dart';

/// A line of the best weight over time. The list under it gives the values.
class ProgressChart extends StatelessWidget {
  const ProgressChart({super.key, required this.points});

  /// Oldest first, at least two.
  final List<ProgressPoint> points;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textStyle = Theme.of(context).textTheme.bodySmall!
        .copyWith(color: scheme.onSurfaceVariant);

    return Semantics(
      label:
          'Chart of the best weight, from ${formatWeight(points.first.weight)} '
          'to ${formatWeight(points.last.weight)}',
      child: TweenAnimationBuilder(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        builder: (_, progress, _) => CustomPaint(
          size: const Size(double.infinity, 220),
          painter: _ChartPainter(points, progress, scheme, textStyle),
        ),
      ),
    );
  }
}

class _ChartPainter extends CustomPainter {
  _ChartPainter(this.points, this.progress, this.scheme, this.textStyle);

  final List<ProgressPoint> points;

  /// From 0 (flat line at the bottom) to 1 (real values).
  final double progress;
  final ColorScheme scheme;
  final TextStyle textStyle;

  static const _left = 52.0; // room for the weight labels
  static const _bottom = 28.0; // room for the date labels

  @override
  void paint(Canvas canvas, Size size) {
    final weights = points.map((p) => p.weight);
    var low = weights.reduce((a, b) => a < b ? a : b);
    var high = weights.reduce((a, b) => a > b ? a : b);
    if (low == high) {
      low -= 5;
      high += 5;
    }
    final plot = Rect.fromLTRB(
      _left,
      8,
      size.width - 12,
      size.height - _bottom,
    );

    // Three gridlines with their weight.
    final grid = Paint()
      ..color = scheme.outlineVariant
      ..strokeWidth = 1;
    for (final weight in [low, (low + high) / 2, high]) {
      final y = plot.bottom - (weight - low) / (high - low) * plot.height;
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), grid);
      _text(canvas, formatWeight(weight), _left - 8, y, right: true);
    }

    // x by date, so a long break shows as a long gap.
    final first = points.first.date.millisecondsSinceEpoch;
    final span = points.last.date.millisecondsSinceEpoch - first;
    Offset at(int index) {
      final point = points[index];
      final x = span == 0
          ? index / (points.length - 1)
          : (point.date.millisecondsSinceEpoch - first) / span;
      final y = (point.weight - low) / (high - low) * progress;
      return Offset(plot.left + x * plot.width, plot.bottom - y * plot.height);
    }

    final line = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < points.length; i++) {
      line.lineTo(at(i).dx, at(i).dy);
    }
    canvas.drawPath(
      line,
      Paint()
        ..color = scheme.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    for (var i = 0; i < points.length; i++) {
      canvas.drawCircle(at(i), 6, Paint()..color = scheme.surface); // ring
      canvas.drawCircle(at(i), 4, Paint()..color = scheme.primary);
    }

    final dateFormat = DateFormat('d MMM');
    final y = plot.bottom + 8;
    _text(
      canvas,
      dateFormat.format(points.first.date),
      plot.left,
      y,
      centred: false,
    );
    _text(
      canvas,
      dateFormat.format(points.last.date),
      plot.right,
      y,
      right: true,
      centred: false,
    );
  }

  /// Draws [text] starting at x, or ending at x when [right] is true.
  /// [centred]: its middle at y; otherwise its top at y.
  void _text(
    Canvas canvas,
    String text,
    double x,
    double y, {
    bool right = false,
    bool centred = true,
  }) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: textStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      Offset(
        right ? x - painter.width : x,
        centred ? y - painter.height / 2 : y,
      ),
    );
  }

  @override
  bool shouldRepaint(_ChartPainter old) =>
      old.progress != progress || old.points != points || old.scheme != scheme;
}
