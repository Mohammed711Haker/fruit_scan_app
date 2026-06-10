import 'dart:convert';
import 'dart:typed_data';

Future<Uint8List?> loadHistoryImageBytes(Map<String, dynamic> item) async {
  final base64 = item['imageBase64'] as String? ?? '';
  if (base64.isEmpty) return null;
  try {
    return base64Decode(base64);
  } catch (_) {
    return null;
  }
}
