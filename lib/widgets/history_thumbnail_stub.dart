import 'package:flutter/material.dart';

Widget buildHistoryThumbnail(Map<String, dynamic> item) {
  return _emojiThumb(item['emoji'] ?? '🍎');
}

Widget _emojiThumb(String emoji) {
  return Container(
    width: 60,
    height: 60,
    color: const Color(0xFFE8F5E9),
    alignment: Alignment.center,
    child: Text(emoji, style: const TextStyle(fontSize: 28)),
  );
}
