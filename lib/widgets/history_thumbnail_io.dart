import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';

Widget buildHistoryThumbnail(Map<String, dynamic> item) {
  final base64 = item['imageBase64'] as String? ?? '';
  if (base64.isNotEmpty) {
    try {
      return Image.memory(
        base64Decode(base64),
        width: 60,
        height: 60,
        fit: BoxFit.cover,
      );
    } catch (_) {}
  }

  final imagePath = item['imagePath'] as String? ?? '';
  if (imagePath.isNotEmpty && File(imagePath).existsSync()) {
    return Image.file(
      File(imagePath),
      width: 60,
      height: 60,
      fit: BoxFit.cover,
    );
  }

  return Container(
    width: 60,
    height: 60,
    color: const Color(0xFFE8F5E9),
    alignment: Alignment.center,
    child: Text(
      item['emoji'] ?? '🍎',
      style: const TextStyle(fontSize: 28),
    ),
  );
}
