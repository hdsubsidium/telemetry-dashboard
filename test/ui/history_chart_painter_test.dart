import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:telemetry_dashboard/ui/theme.dart';
import 'package:telemetry_dashboard/ui/widgets/history_chart.dart';

HistoryChartPainter painter(List<double> values) => HistoryChartPainter(
  values: values,
  color: Palette.altitude,
  unit: 'm',
  startLabel: '00:00',
  endLabel: '02:00',
);

void main() {
  group('HistoryChartPainter', () {
    test('paints an empty series without throwing', () {
      final recorder = ui.PictureRecorder();
      painter(const []).paint(ui.Canvas(recorder), const ui.Size(320, 180));
      recorder.endRecording().dispose();
    });

    test('paints a single-point series without throwing', () {
      final recorder = ui.PictureRecorder();
      painter(const [120.5])
          .paint(ui.Canvas(recorder), const ui.Size(320, 180));
      recorder.endRecording().dispose();
    });

    test('paints a flat series without dividing by zero', () {
      final recorder = ui.PictureRecorder();
      painter(List.filled(40, 77))
          .paint(ui.Canvas(recorder), const ui.Size(320, 180));
      recorder.endRecording().dispose();
    });

    test('paints a realistic series', () {
      final recorder = ui.PictureRecorder();
      final values = [for (var i = 0; i < 120; i++) 100 + 20 * (i % 30) / 30];
      painter(values).paint(ui.Canvas(recorder), const ui.Size(320, 180));
      recorder.endRecording().dispose();
    });

    test('repaints only when its inputs change', () {
      final a = painter(const [1, 2, 3]);
      final same = painter(const [1, 2, 3]);
      final otherUnit = HistoryChartPainter(
        values: const [1, 2, 3],
        color: Palette.altitude,
        unit: 'ft',
        startLabel: '00:00',
        endLabel: '02:00',
      );

      expect(a.shouldRepaint(a), isFalse);
      expect(a.shouldRepaint(same), isFalse);
      expect(a.shouldRepaint(otherUnit), isTrue);
    });

    test('repaints when gridColor or labelColor changes', () {
      final base = painter(const [1, 2, 3]);
      final otherGrid = HistoryChartPainter(
        values: const [1, 2, 3],
        color: Palette.altitude,
        unit: 'm',
        startLabel: '00:00',
        endLabel: '02:00',
        gridColor: Palette.accent,
      );
      final otherLabel = HistoryChartPainter(
        values: const [1, 2, 3],
        color: Palette.altitude,
        unit: 'm',
        startLabel: '00:00',
        endLabel: '02:00',
        labelColor: Palette.text,
      );

      expect(base.shouldRepaint(otherGrid), isTrue);
      expect(base.shouldRepaint(otherLabel), isTrue);
    });
  });
}
