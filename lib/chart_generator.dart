import 'dart:math';
import 'package:image/image.dart' as img;
import 'config/chart_config.dart';
import 'utils/chart_utils.dart';

img.BitmapFont? _chartFont;

Future<void> _loadFont() async {
  _chartFont ??= img.arial14;
}

Future<List<int>> generateChartPng(
    List<double> values, String title, ChartColors colors) async {
  await _loadFont();
  if (_chartFont == null) {
    throw Exception('Failed to load font (arial14)');
  }

  final chart = ChartUtils.createImage();

  _drawBackground(chart, colors);

  final maxValue = values.reduce(max);

  _drawGrid(chart, values.length, maxValue, colors);

  _drawYAxisLabels(chart, maxValue, colors);
  _drawTitle(chart, title, colors);

  _drawAxes(chart, colors);
  _drawBars(chart, values, colors);

  final pngBytes = img.encodePng(chart);

  if (pngBytes.isEmpty) {
    throw Exception('Failed to generate PNG image');
  }

  return pngBytes;
}

void _drawBackground(img.Image chart, ChartColors colors) {
  img.fill(chart, color: colors.backgroundColor);
}

void _drawTitle(img.Image chart, String title, ChartColors colors) {
  if (_chartFont == null) return;

  final textWidth = title.length * 8;
  final x = (ChartConfig.width - textWidth) ~/ 2;
  final y = ChartConfig.padding ~/ 2 - 5;

  img.drawString(chart, title,
      font: _chartFont!, x: x, y: y, color: colors.fontColor);
}

void _drawYAxisLabels(img.Image chart, double maxValue, ChartColors colors) {
  if (_chartFont == null || maxValue <= 0) return;

  final double stepValue = maxValue / ChartConfig.gridLines;

  for (int i = 0; i <= ChartConfig.gridLines; i++) {
    final y = ChartConfig.padding +
        (ChartConfig.graphHeight * i ~/ ChartConfig.gridLines);
    final value = maxValue - (stepValue * i);

    final label = (value.round() ~/ 100 * 100).toString();

    img.drawString(chart, label,
        font: _chartFont!,
        x: ChartConfig.width - ChartConfig.padding + 5,
        y: y - 7,
        color: colors.axisLabelColor);
  }

  img.drawString(
    chart,
    "Messages",
    font: _chartFont!,
    x: ChartConfig.width - ChartConfig.padding + 5,
    y: ChartConfig.height - 10,
    color: colors.axisLabelColor,
  );
}

void _drawGrid(
    img.Image chart, int valueCount, double maxValue, ChartColors colors) {
  for (int i = 0; i <= ChartConfig.gridLines; i++) {
    final y = ChartConfig.padding +
        (ChartConfig.graphHeight * i ~/ ChartConfig.gridLines);

    img.drawLine(
      chart,
      x1: ChartConfig.padding,
      y1: y,
      x2: ChartConfig.width - ChartConfig.padding,
      y2: y,
      color: colors.gridColor,
    );
  }

  final verticalLines = ChartUtils.safeMinInt(10, valueCount);
  for (int i = 0; i <= verticalLines; i++) {
    final x =
        ChartConfig.padding + (ChartConfig.graphWidth * i ~/ verticalLines);

    img.drawLine(
      chart,
      x1: x,
      y1: ChartConfig.padding,
      x2: x,
      y2: ChartConfig.height - ChartConfig.padding,
      color: colors.gridColor,
    );
  }
}

void _drawAxes(img.Image chart, ChartColors colors) {
  img.drawLine(
    chart,
    x1: ChartConfig.padding,
    y1: ChartConfig.height - ChartConfig.padding,
    x2: ChartConfig.width - ChartConfig.padding,
    y2: ChartConfig.height - ChartConfig.padding,
    color: colors.axisColor,
    thickness: 2,
  );

  img.drawLine(
    chart,
    x1: ChartConfig.padding,
    y1: ChartConfig.padding,
    x2: ChartConfig.padding,
    y2: ChartConfig.height - ChartConfig.padding,
    color: colors.axisColor,
    thickness: 2,
  );
}

void _drawBars(img.Image chart, List<double> values, ChartColors colors) {
  if (values.isEmpty) return;

  final maxValue = values.reduce(max);
  if (maxValue <= 0) return;

  final barWidth = ChartUtils.calculateBarWidth(values.length);
  final graphHeight = ChartConfig.graphHeight;

  final totalBarsWidth = values.length * barWidth + (values.length - 1) * 2;
  final startX =
      ChartConfig.padding + (ChartConfig.graphWidth - totalBarsWidth) ~/ 2;

  for (int i = 0; i < values.length; i++) {
    final value = values[i];
    if (value < 0) continue;

    final normalizedValue = ChartUtils.normalizeValue(value, maxValue);
    final barHeight = (normalizedValue * graphHeight).toInt();

    final x1 = startX + i * (barWidth + 2);
    final y1 = ChartConfig.height - ChartConfig.padding;
    final x2 = x1 + barWidth;
    final y2 = y1 - barHeight;

    img.fillRect(
      chart,
      x1: x1,
      y1: y2,
      x2: x2,
      y2: y1,
      color: colors.barColor,
    );

    img.drawRect(
      chart,
      x1: x1,
      y1: y2,
      x2: x2,
      y2: y1,
      color: colors.barBorderColor,
    );
  }
}
