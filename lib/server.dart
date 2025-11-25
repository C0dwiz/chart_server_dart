import 'dart:convert';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart';
import 'package:shelf_router/shelf_router.dart';

import 'config/chart_config.dart';
import 'chart_generator.dart';

void main() async {
  ChartConfig.validate();

  final router = Router();

  router.post('/chart', _handleChartPostRequest);

  router.get('/health', (Request req) {
    return Response.ok('Server is running');
  });

  final server =
      await serve(logRequests().addHandler(router.call), '0.0.0.0', 8080);

  print('API start http://localhost:${server.port}');
  print('Health check: GET http://localhost:${server.port}/health');
  print('Graph generation: POST http://localhost:${server.port}/chart');
}

Future<Response> _handleChartPostRequest(Request req) async {
  try {
    final body = await req.readAsString();

    if (body.isEmpty) {
      return Response.badRequest(
          body: jsonEncode({
        'error': 'Empty request body',
        'example': {
          'data': [10, 25, 45],
          'colors': {
            'bar': [255, 69, 0],
            'background': [18, 18, 18],
            'font': [255, 255, 255],
            'grid': [60, 60, 60]
          }
        }
      }));
    }

    final Map<String, dynamic> rawJson;
    try {
      rawJson = jsonDecode(body);
    } catch (e) {
      return Response.badRequest(
          body: jsonEncode({'error': 'Invalid JSON', 'details': e.toString()}));
    }

    final rawData = rawJson['data'] as List<dynamic>?;
    if (rawData == null || rawData.isEmpty) {
      return Response.badRequest(
          body: jsonEncode({
        'error': 'The array "data" is missing or empty.',
        'example': {
          'data': [10, 25, 45]
        }
      }));
    }
    final values = _parseValues(rawData);

    final colors =
        ChartColors.fromJson(rawJson['colors'] as Map<String, dynamic>?);

    const chartTitle = 'Activity statistics';
    final pngBytes = await generateChartPng(values, chartTitle, colors);

    return Response.ok(pngBytes,
        headers: {'Content-Type': 'image/png', 'Cache-Control': 'no-cache'});
  } catch (e) {
    String details = e is FormatException ? e.message : e.toString();
    print('Error processing request: $e');
    return Response.internalServerError(
        body:
            jsonEncode({'error': 'Internal Server Error', 'details': details}));
  }
}

List<double> _parseValues(List<dynamic> rawData) {
  final values = <double>[];

  for (int i = 0; i < rawData.length; i++) {
    final element = rawData[i];
    if (element is num) {
      values.add(element.toDouble());
    } else {
      throw FormatException(
          'The element at index $i is not a number: $element');
    }
  }

  return values;
}
