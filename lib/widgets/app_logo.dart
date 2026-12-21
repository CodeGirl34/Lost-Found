import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../theme/app_theme.dart';

class AppLogo extends StatelessWidget {
  final double size;
  const AppLogo({super.key, this.size = 120});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size * 1.3,
      height: size * 1.1,
      child: Stack(
        alignment: Alignment.center,
        children: [

          Transform.translate(
            offset: Offset(-size * 0.2, size * 0.04),
            child: Transform.rotate(
              angle: -0.22,
              child: Container(
                width: size * 0.72,
                height: size * 0.72,
                decoration: stickerBox(color: AppTheme.lost, radius: 18),
              ),
            ),
          ).animate().slideX(begin: 0.4, duration: 600.ms, curve: Curves.easeOutBack),
          Transform.translate(
            offset: Offset(size * 0.16, -size * 0.02),
            child: Transform.rotate(
              angle: 0.12,
              child: Container(
                width: size * 0.72,
                height: size * 0.72,
                decoration: stickerBox(color: AppTheme.found, radius: 18),
                child: Icon(Icons.question_mark_rounded,
                    color: Colors.white, size: size * 0.4),
              ),
            ),
          ).animate().slideX(begin: -0.4, duration: 600.ms, curve: Curves.easeOutBack),

          Icon(Icons.search_rounded, size: size * 0.62, color: AppTheme.ink)
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .move(
                  begin: Offset(-size * 0.22, size * 0.12),
                  end: Offset(size * 0.25, -size * 0.1),
                  duration: 1600.ms,
                  curve: Curves.easeInOutSine)
              .rotate(begin: -0.05, end: 0.05, duration: 1600.ms),
        ],
      ),
    );
  }
}
