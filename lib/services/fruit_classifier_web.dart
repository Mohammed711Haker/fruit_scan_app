import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:flutter/services.dart';

import 'fruit_classifier_stub.dart';

@JS('fruitScanLoadModel')
external JSPromise<JSAny?> _fruitScanLoadModel(JSString modelUrl);

@JS('fruitScanPredict')
external JSPromise<JSAny?> _fruitScanPredict(JSString imageBase64);

List<String>? _labels;
var _modelReady = false;

String _modelAssetUrl() {
  final base = Uri.base;
  final path = base.path.endsWith('/')
      ? '${base.path}assets/assets/models/model_buah.tflite'
      : '${base.path}/assets/assets/models/model_buah.tflite';
  return base.replace(path: path).toString();
}

Future<void> loadFruitModel() async {
  if (_modelReady) return;

  final labelRaw = await rootBundle.loadString('assets/data/labels.json');
  final labelMap = json.decode(labelRaw) as Map<String, dynamic>;
  _labels = List.generate(
    labelMap.length,
    (i) => labelMap[i.toString()] ?? 'Unknown',
  );

  final result = await _fruitScanLoadModel(_modelAssetUrl().toJS).toDart;
  final map = (result! as JSObject).dartify() as Map<dynamic, dynamic>;
  if (map['ok'] != true) {
    throw StateError(
      map['message']?.toString() ?? 'Failed to load AI model in browser.',
    );
  }
  _modelReady = true;
}

Future<PredictionResult> predictFruit(Uint8List imageBytes) async {
  if (!_modelReady) {
    await loadFruitModel();
  }

  final result = await _fruitScanPredict(
    base64Encode(imageBytes).toJS,
  ).toDart;

  final map = (result! as JSObject).dartify() as Map<dynamic, dynamic>;
  return PredictionResult(
    index: map['index'] as int,
    confidence: (map['confidence'] as num).toDouble(),
  );
}

List<String>? get loadedLabels => _labels;

void disposeFruitModel() {
  _modelReady = false;
}
