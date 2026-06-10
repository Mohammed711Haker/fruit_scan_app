import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

Future<Uint8List?> loadHistoryImageBytes(Map<String, dynamic> item) async {
  final base64 = item['imageBase64'] as String? ?? '';
  if (base64.isNotEmpty) {
    try {
      return base64Decode(base64);
    } catch (_) {}
  }

  final imagePath = item['imagePath'] as String? ?? '';
  if (imagePath.isNotEmpty && File(imagePath).existsSync()) {
    return File(imagePath).readAsBytes();
  }

  return null;
}
