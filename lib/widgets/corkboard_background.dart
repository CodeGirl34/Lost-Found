import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class CorkboardBackground extends StatefulWidget {
  final Widget child;
  final Color? tint;
  const CorkboardBackground({super.key, required this.child, this.tint});

  @override
  State<CorkboardBackground> createState() => _CorkboardBackgroundState();
}

class _CorkboardBackgroundState extends State<CorkboardBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(seconds: 18))
    ..repeat();

  static const _doodles = [
    Icons.search_rounded,
    Icons.key_rounded,
    Icons.question_mark_rounded,
    Icons.favorite_rounded,
    Icons.backpack_rounded,
    Icons.headphones_rounded,
    Icons.push_pin_rounded,
    Icons.star_rounded,
    Icons.diamond_rounded,
  ];

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 600),
      color: widget.tint ?? AppTheme.paper,
      child: Stack(
        children: [
          const Positioned.fill(child: CustomPaint(painter: _DotsPainter())),
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _c,
                builder: (context, _) => LayoutBuilder(
                  builder: (context, box) => Stack(
                    children: [
                      for (var i = 0; i < _doodles.length; i++)
                        _doodle(i, box.biggest),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(child: widget.child),
        ],
      ),
    );
  }

  Widget _doodle(int i, Size size) {
    final t = _c.value * 2 * math.pi;
    final seed = i * 1.7;
    final x = (0.08 + (i * 0.37) % 0.85) * size.width +
        math.sin(t + seed) * 18;
    final y = (0.06 + (i * 0.23) % 0.9) * size.height +
        math.cos(t * 0.8 + seed) * 22;
    return Positioned(
      left: x,
      top: y,
      child: Transform.rotate(
        angle: math.sin(t + i) * 0.35,
        child: Icon(
          _doodles[i],
          size: 26 + (i % 3) * 8.0,
          color: AppTheme.ink.withValues(alpha: 0.06),
        ),
      ),
    );
  }
}

class _DotsPainter extends CustomPainter {
  const _DotsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppTheme.ink.withValues(alpha: 0.07);
    const gap = 22.0;
    for (double y = 8; y < size.height; y += gap) {
      for (double x = 8; x < size.width; x += gap) {
        canvas.drawCircle(Offset(x, y), 1.2, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
