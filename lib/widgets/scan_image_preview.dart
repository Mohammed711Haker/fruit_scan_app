import 'dart:typed_data';

import 'package:flutter/material.dart';

class ScanImagePreview extends StatelessWidget {
  final Uint8List imageBytes;
  final double? height;
  final double? width;
  final BoxFit fit;

  const ScanImagePreview({
    super.key,
    required this.imageBytes,
    this.height,
    this.width,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    return Image.memory(
      imageBytes,
      height: height,
      width: width,
      fit: fit,
    );
  }
}
