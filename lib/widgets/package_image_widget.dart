import 'dart:io';
import 'package:flutter/material.dart';

class PackageImageWidget extends StatelessWidget {
  final String imageUrl;
  final double height;
  final double? width;
  final BorderRadius? borderRadius;

  const PackageImageWidget({
    super.key,
    required this.imageUrl,
    this.height = 170,
    this.width = double.infinity,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    Widget img;
    if (imageUrl.startsWith('http')) {
      img = Image.network(
        imageUrl,
        height: height,
        width: width,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _fallbackBox(),
      );
    } else if (imageUrl.startsWith('assets/')) {
      img = Image.asset(
        imageUrl,
        height: height,
        width: width,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _fallbackBox(),
      );
    } else {
      img = Image.file(
        File(imageUrl),
        height: height,
        width: width,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _fallbackBox(),
      );
    }

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: img);
    }
    return img;
  }

  Widget _fallbackBox() {
    return Container(
      height: height,
      width: width,
      color: const Color(0xFF181820),
      alignment: Alignment.center,
      child: const Icon(Icons.restaurant_menu, color: Color(0xFFD4AF37), size: 42),
    );
  }
}
