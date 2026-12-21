import 'package:flutter/material.dart';

import '../models/post.dart';
import '../services/category_cache.dart';
import '../theme/app_theme.dart';
import 'photo_box.dart';
import 'resolved_stamp.dart';

class PostCard extends StatelessWidget {
  final Post post;
  const PostCard({super.key, required this.post});

  double get _tilt => ((post.id.hashCode % 7) - 3) * 0.004;

  @override
  Widget build(BuildContext context) {
    final category = CategoryCache.byName(post.category);
    final color = AppTheme.typeColor(post.type);

    return Transform.rotate(
      angle: _tilt,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 8),
            padding: const EdgeInsets.all(12),
            decoration: stickerBox(color: AppTheme.noteTint(post.type)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Hero(
                  tag: 'photo_${post.id}',
                  child: SizedBox(
                    width: 84,
                    height: 84,
                    child: PhotoBox(post: post, category: category),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _Tag(
                            text: post.isLost ? 'LOST' : 'FOUND',
                            color: color,
                            filled: true,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: _Tag(
                                text: category.name,
                                color: category.color,
                                icon: category.icon),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        post.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                            height: 1.2),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.place_rounded,
                              size: 15, color: AppTheme.inkSoft),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(post.location,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 12.5, color: AppTheme.inkSoft)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(Icons.schedule_rounded,
                              size: 15, color: AppTheme.inkSoft),
                          const SizedBox(width: 3),
                          Text(post.friendlyDate,
                              style: const TextStyle(
                                  fontSize: 12.5, color: AppTheme.inkSoft)),
                          const Spacer(),
                          if (post.hasPhoto)
                            const Icon(Icons.photo_camera_rounded,
                                size: 15, color: AppTheme.inkSoft),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Positioned(
            top: -2,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppTheme.ink, width: 2),
                  boxShadow: const [
                    BoxShadow(
                        color: Colors.black26,
                        offset: Offset(2, 3),
                        blurRadius: 3),
                  ],
                ),
              ),
            ),
          ),
          if (post.resolved)
            const Positioned(
              right: 10,
              bottom: 10,
              child: ResolvedStamp(size: 13, animate: false),
            ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String text;
  final Color color;
  final bool filled;
  final IconData? icon;
  const _Tag(
      {required this.text, required this.color, this.filled = false, this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: filled ? color : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: filled ? AppTheme.ink : color, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 3),
          ],
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
                color: filled ? Colors.white : AppTheme.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
