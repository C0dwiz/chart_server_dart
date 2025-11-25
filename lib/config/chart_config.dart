import 'package:image/image.dart' as img;

class ChartConfig {
  static const int width = 800;
  static const int height = 400;
  static const int padding = 40;
  static const int gridLines = 5;
  static const int minBarWidth = 8;
  static const double barSpacingFactor = 1.5;

  static void validate() {
    assert(width > 2 * padding, 'The width should be greater than the indents');
    assert(
        height > 2 * padding, 'The height must be greater than the indents.');
    assert(minBarWidth > 0, 'The minimum bar width must be positive.');
  }

  static int get graphHeight => height - 2 * padding;
  static int get graphWidth => width - 2 * padding;
}

class ChartColors {
  final img.Color backgroundColor;
  final img.Color gridColor;
  final img.Color barColor;
  final img.Color axisColor;
  final img.Color barBorderColor;
  final img.Color fontColor;
  final img.Color axisLabelColor;

  ChartColors({
    img.Color? background,
    img.Color? grid,
    img.Color? bar,
    img.Color? axis,
    img.Color? barBorder,
    img.Color? font,
    img.Color? axisLabel,
  })  : backgroundColor = background ?? img.ColorRgb8(248, 245, 251),
        gridColor = grid ?? img.ColorRgb8(220, 220, 220),
        barColor = bar ?? img.ColorRgb8(137, 207, 49),
        axisColor = axis ?? img.ColorRgb8(100, 100, 100),
        barBorderColor = barBorder ?? img.ColorRgb8(50, 100, 50),
        fontColor = font ?? img.ColorRgb8(50, 50, 50),
        axisLabelColor = axisLabel ?? img.ColorRgb8(120, 120, 120);

  static ChartColors fromJson(Map<String, dynamic>? json) {
    if (json == null) return ChartColors();

    img.Color? parseColor(dynamic value) {
      if (value is! List || value.length < 3) return null;
      try {
        final r = value[0] as int;
        final g = value[1] as int;
        final b = value[2] as int;
        if (r < 0 || r > 255 || g < 0 || g > 255 || b < 0 || b > 255) {
          return null;
        }

        return img.ColorRgb8(r, g, b);
      } catch (_) {
        return null;
      }
    }

    return ChartColors(
      background: parseColor(json['background']),
      grid: parseColor(json['grid']),
      bar: parseColor(json['bar']),
      axis: parseColor(json['axis']),
      barBorder: parseColor(json['barBorder']),
      font: parseColor(json['font']),
      axisLabel: parseColor(json['axisLabel']),
    );
  }
}
