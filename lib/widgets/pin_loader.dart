import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lottie/lottie.dart';

import '../theme/app_theme.dart';

class PinLoader extends StatelessWidget {
  final String message;
  const PinLoader({super.key, this.message = 'Checking the board...'});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Lottie.asset('assets/lottie/pin_jump.json', width: 110, height: 110),
          Text(message,
                  style: const TextStyle(
                      color: AppTheme.inkSoft, fontWeight: FontWeight.w600))
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .fade(begin: 0.4, end: 1, duration: 700.ms),
        ],
      ),
    );
  }
}
