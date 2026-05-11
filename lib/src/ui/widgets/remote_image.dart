import 'package:flutter/material.dart';

class RemoteImage extends StatelessWidget {
  const RemoteImage(
    this.url, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  final String? url;
  final double? width;
  final double? height;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final String src = url?.trim() ?? '';
    if (src.isEmpty) {
      return Container(
        width: width,
        height: height,
        color: const Color(0xFFE5E7EB),
        child: const Icon(Icons.image, color: Color(0xFF7B7B7B)),
      );
    }

    return Image.network(
      src,
      width: width,
      height: height,
      fit: fit,
      errorBuilder:
          (_, __, ___) => Container(
            width: width,
            height: height,
            color: const Color(0xFFE5E7EB),
            child: const Icon(Icons.image, color: Color(0xFF7B7B7B)),
          ),
    );
  }
}
