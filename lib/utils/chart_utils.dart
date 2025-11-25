import 'dart:math';
import 'package:image/image.dart' as img;
import '../config/chart_config.dart';

class ChartUtils {
  static int calculateBarWidth(int valueCount) {
    if (valueCount == 0) return ChartConfig.minBarWidth;

    final availableWidth = ChartConfig.graphWidth;
    final calculatedWidth =
        availableWidth ~/ (valueCount * ChartConfig.barSpacingFactor);

    return max(ChartConfig.minBarWidth, calculatedWidth);
  }

  static double normalizeValue(double value, double maxValue) {
    if (maxValue <= 0) return 0.0;
    return value / maxValue;
  }

  static img.Image createImage() {
    return img.Image(
        width: ChartConfig.width, height: ChartConfig.height, numChannels: 3);
  }

  static int safeMinInt(int a, int b) {
    return a < b ? a : b;
  }
}
