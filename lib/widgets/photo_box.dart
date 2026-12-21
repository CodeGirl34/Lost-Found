import 'package:flutter/material.dart';

import '../models/category.dart';
import '../models/post.dart';

class PhotoBox extends StatelessWidget {
  final Post post;
  final Category category;
  final double radius;
  final double iconSize;
  const PhotoBox({
    super.key,
    required this.post,
    required this.category,
    this.radius = 14,
    this.iconSize = 34,
  });

  @override
  Widget build(BuildContext context) {
    final bytes = post.photoBytes;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: bytes != null
          ? Image.memory(bytes, fit: BoxFit.cover, gaplessPlayback: true)
          : Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    category.color.withValues(alpha: 0.35),
                    category.color.withValues(alpha: 0.85),
                  ],
                ),
              ),
              child: Center(
                child: Icon(category.icon,
                    size: iconSize, color: Colors.white),
              ),
            ),
    );
  }
}
