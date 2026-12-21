import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../theme/app_theme.dart';

class ResolvedStamp extends StatelessWidget {
  final double size;
  final bool animate;
  const ResolvedStamp({super.key, this.size = 22, this.animate = true});

  @override
  Widget build(BuildContext context) {
    final stamp = Transform.rotate(
      angle: -0.22,
      child: Container(
        padding: EdgeInsets.symmetric(
            horizontal: size * 0.6, vertical: size * 0.15),
        decoration: BoxDecoration(
          border: Border.all(color: AppTheme.found, width: size * 0.14),
          borderRadius: BorderRadius.circular(size * 0.4),
          color: Colors.white.withValues(alpha: 0.85),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle_rounded,
                color: AppTheme.found, size: size * 1.1),
            SizedBox(width: size * 0.25),
            Text('RETURNED',
                style: AppTheme.marker(size, color: AppTheme.found)),
          ],
        ),
      ),
    );
    if (!animate) return stamp;
    return stamp
        .animate()
        .scale(
            begin: const Offset(2.6, 2.6),
            end: const Offset(1, 1),
            duration: 380.ms,
            curve: Curves.easeInCubic)
        .fadeIn(duration: 200.ms)
        .then()
        .shake(hz: 3, rotation: 0.02, duration: 300.ms);
  }
}
