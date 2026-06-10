import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

import 'fruit_classifier_stub.dart';

Interpreter? _interpreter;
List<String>? _labels;

Future<void> loadFruitModel() async {
  if (_interpreter != null) return;

  _interpreter = await Interpreter.fromAsset('assets/models/model_buah.tflite');
  final labelRaw = await rootBundle.loadString('assets/data/labels.json');
  final labelMap = json.decode(labelRaw) as Map<String, dynamic>;
  _labels = List.generate(
    labelMap.length,
    (i) => labelMap[i.toString()] ?? 'Unknown',
  );
}

Future<PredictionResult> predictFruit(Uint8List imageBytes) async {
  if (_interpreter == null || _labels == null) {
    await loadFruitModel();
  }

  final decoded = img.decodeImage(imageBytes);
  if (decoded == null) {
    throw StateError('Could not decode image.');
  }

  final resized = img.copyResize(decoded, width: 224, height: 224);
  final input = List.generate(
    1,
    (_) => List.generate(
      224,
      (y) => List.generate(224, (x) {
        final pixel = resized.getPixel(x, y);
        return [
          pixel.r.toDouble() / 255.0,
          pixel.g.toDouble() / 255.0,
          pixel.b.toDouble() / 255.0,
        ];
      }),
    ),
  );

  final output =
      List.filled(1 * _labels!.length, 0.0).reshape([1, _labels!.length]);
  _interpreter!.run(input, output);

  final scores = output[0] as List<double>;
  var bestIdx = 0;
  var best = 0.0;
  for (var i = 0; i < scores.length; i++) {
    if (scores[i] > best) {
      best = scores[i];
      bestIdx = i;
    }
  }

  return PredictionResult(index: bestIdx, confidence: best);
}

List<String>? get loadedLabels => _labels;

void disposeFruitModel() {
  _interpreter?.close();
  _interpreter = null;
}
