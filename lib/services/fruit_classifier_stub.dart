import 'dart:typed_data';

class PredictionResult {
  final int index;
  final double confidence;

  const PredictionResult({required this.index, required this.confidence});
}

Future<void> loadFruitModel() {
  throw UnsupportedError('Fruit classifier is not available on this platform.');
}

Future<PredictionResult> predictFruit(Uint8List imageBytes) {
  throw UnsupportedError('Fruit classifier is not available on this platform.');
}
