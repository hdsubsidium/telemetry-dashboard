import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Line chart with horizontal grid, gradient fill, smoothed stroke, and a
/// highlighted head marker. Values are plotted oldest-first.
class HistoryChartPainter extends CustomPainter {
  HistoryChartPainter({
    required this.values,
    required this.color,
    required this.unit,
    required this.startLabel,
    required this.endLabel,
    this.gridColor = Palette.border,
    this.labelColor = Palette.muted,
  });

  final List<double> values;
  final Color color;
  final String unit;
  final String startLabel;
  final String endLabel;
  final Color gridColor;
  final Color labelColor;

  static const double _leftGutter = 46;
  static const double _bottomGutter = 22;
  static const double _topPad = 10;
  static const double _rightPad = 10;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) {
      return;
    }

    final plot = Rect.fromLTRB(
      _leftGutter,
      _topPad,
      size.width - _rightPad,
      size.height - _bottomGutter,
    );
    if (plot.width <= 0 || plot.height <= 0) {
      return;
    }

    var min = values.reduce(math.min);
    var max = values.reduce(math.max);
    if (max - min < 1e-6) {
      min -= 1;
      max += 1;
    }
    final padding = (max - min) * 0.12;
    min -= padding;
    max += padding;
    final span = max - min;

    _paintGrid(canvas, plot, min, max);
    _paintTimeAxis(canvas, plot);

    final points = <Offset>[];
    for (var i = 0; i < values.length; i++) {
      final x = values.length == 1
          ? plot.right
          : plot.left + (plot.width * i / (values.length - 1));
      final y = plot.bottom - ((values[i] - min) / span) * plot.height;
      points.add(Offset(x, y));
    }

    final line = _smoothPath(points);
    final area = Path.from(line)
      ..lineTo(points.last.dx, plot.bottom)
      ..lineTo(points.first.dx, plot.bottom)
      ..close();

    canvas.drawPath(
      area,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, plot.top),
          Offset(0, plot.bottom),
          [color.withValues(alpha: 0.30), color.withValues(alpha: 0.01)],
        ),
    );
    canvas.drawPath(
      line,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );

    final head = points.last;
    canvas.drawCircle(head, 7, Paint()..color = color.withValues(alpha: 0.18));
    canvas.drawCircle(head, 3.4, Paint()..color = color);
    canvas.drawCircle(
      head,
      3.4,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = Palette.background,
    );
  }

  void _paintGrid(Canvas canvas, Rect plot, double min, double max) {
    const divisions = 4;
    for (var i = 0; i <= divisions; i++) {
      final t = i / divisions;
      final y = plot.bottom - plot.height * t;
      canvas.drawLine(
        Offset(plot.left, y),
        Offset(plot.right, y),
        Paint()
          ..color = gridColor.withValues(alpha: i == 0 ? 0.9 : 0.55)
          ..strokeWidth = 1,
      );
      final label = (min + (max - min) * t).toStringAsFixed(0);
      _text(canvas, label, Offset(0, y - 7), 9.5);
    }
    _text(
      canvas,
      unit,
      const Offset(0, -2),
      9.5,
      color: color.withValues(alpha: 0.9),
    );
  }

  void _paintTimeAxis(Canvas canvas, Rect plot) {
    _text(canvas, startLabel, Offset(plot.left, plot.bottom + 7), 9.5);
    _text(
      canvas,
      endLabel,
      Offset(plot.right, plot.bottom + 7),
      9.5,
      alignRight: true,
    );
  }

  void _text(
    Canvas canvas,
    String text,
    Offset offset,
    double size, {
    Color? color,
    bool alignRight = false,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color ?? labelColor,
          fontSize: size,
          fontFeatures: kTabularFigures,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final dx = alignRight ? offset.dx - painter.width : offset.dx;
    painter.paint(canvas, Offset(dx, offset.dy));
  }

  /// Catmull-Rom-ish smoothing with quadratic midpoints.
  static Path _smoothPath(List<Offset> points) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      final previous = points[i - 1];
      final current = points[i];
      final mid = Offset(
        (previous.dx + current.dx) / 2,
        (previous.dy + current.dy) / 2,
      );
      path.quadraticBezierTo(previous.dx, previous.dy, mid.dx, mid.dy);
      if (i == points.length - 1) {
        path.lineTo(current.dx, current.dy);
      }
    }
    return path;
  }

  @override
  bool shouldRepaint(covariant HistoryChartPainter old) =>
      !listEquals(old.values, values) ||
      old.color != color ||
      old.unit != unit ||
      old.startLabel != startLabel ||
      old.endLabel != endLabel ||
      old.gridColor != gridColor ||
      old.labelColor != labelColor;
}
