import 'package:flutter/material.dart';

/// Image.network that survives a null/empty URL or a failed download
/// (menu.image is nullable in the database).
class NetImage extends StatelessWidget {
  final dynamic url;
  final double? width;
  final double? height;
  final BoxFit fit;

  const NetImage(this.url, {super.key, this.width, this.height, this.fit = BoxFit.cover});

  @override
  Widget build(BuildContext context) {
    final src = url?.toString() ?? '';
    final placeholder = Container(
      width: width,
      height: height,
      color: const Color(0xffe9ecef),
      child: const Icon(Icons.fastfood, color: Colors.grey),
    );
    if (src.isEmpty) return placeholder;
    return Image.network(
      src,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stack) => placeholder,
    );
  }
}
