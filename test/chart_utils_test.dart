import 'package:test/test.dart';
import 'package:image/image.dart' as img;

import 'package:chart_server_dart/config/chart_config.dart';
import 'package:chart_server_dart/utils/chart_utils.dart';

void main() {
  group('ChartUtils Tests', () {
    test('calculateBarWidth should return min width for large count', () {
      expect(
          ChartUtils.calculateBarWidth(100), equals(ChartConfig.minBarWidth));
    });

    test('calculateBarWidth should return calculated width for small count',
        () {
      expect(ChartUtils.calculateBarWidth(5), equals(96));
    });

    test('normalizeValue should handle max value correctly', () {
      expect(ChartUtils.normalizeValue(50.0, 100.0), equals(0.5));
      expect(ChartUtils.normalizeValue(100.0, 100.0), equals(1.0));
      expect(ChartUtils.normalizeValue(0.0, 100.0), equals(0.0));
    });

    test('normalizeValue should return 0.0 if maxValue is 0', () {
      expect(ChartUtils.normalizeValue(50.0, 0.0), equals(0.0));
    });
  });

  group('ChartColors.fromJson Tests', () {
    test('should return default colors when JSON is null', () {
      final colors = ChartColors.fromJson(null);

      expect(colors.barColor, isA<img.Color>());

      expect(colors.barColor.r, equals(137));
      expect(colors.barColor.g, equals(207));
    });

    test('should correctly parse a single custom color (Bar)', () {
      final json = {
        'bar': [255, 0, 0]
      };
      final colors = ChartColors.fromJson(json);

      expect(colors.barColor.r, equals(255));
      expect(colors.barColor.g, equals(0));
      expect(colors.barColor.b, equals(0));

      expect(colors.backgroundColor.r, equals(248));
    });

    test('should correctly parse multiple custom colors', () {
      final json = {
        'background': [10, 10, 10],
        'font': [255, 255, 255],
      };
      final colors = ChartColors.fromJson(json);

      expect(colors.backgroundColor.r, equals(10));

      expect(colors.fontColor.r, equals(255));

      expect(colors.barColor.r, equals(137));
    });

    test('should ignore invalid color arrays', () {
      final json = {
        'bar': [255, 0],
        'grid': [300, 10, 10],
      };
      final colors = ChartColors.fromJson(json);

      expect(colors.barColor.r, equals(137));
      expect(colors.gridColor.r, equals(220));
    });
  });
}
