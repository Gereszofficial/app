import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/colors.dart';

class AnimatedPulse extends StatelessWidget {
  final double size;
  final Color color;
  final Widget? child;

  const AnimatedPulse({
    super.key,
    this.size = 120,
    this.color = AppColors.accent,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer pulse ring
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withOpacity(0.15),
            ),
          )
              .animate(onPlay: (c) => c.repeat())
              .scale(begin: const Offset(0.8, 0.8), end: const Offset(1.2, 1.2),
                  duration: 1500.ms, curve: Curves.easeInOut)
              .fadeOut(begin: 0.8, duration: 1500.ms),
          // Middle ring
          Container(
            width: size * 0.7,
            height: size * 0.7,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withOpacity(0.25),
            ),
          )
              .animate(onPlay: (c) => c.repeat())
              .scale(begin: const Offset(0.85, 0.85), end: const Offset(1.1, 1.1),
                  delay: 200.ms, duration: 1500.ms, curve: Curves.easeInOut)
              .fadeOut(begin: 0.9, delay: 200.ms, duration: 1500.ms),
          // Inner core
          Container(
            width: size * 0.4,
            height: size * 0.4,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
            ),
            child: child != null
                ? Center(child: child)
                : const Icon(Icons.search, color: Colors.white, size: 28),
          ),
        ],
      ),
    );
  }
}

// Simple online indicator dot
class OnlineDot extends StatelessWidget {
  final bool isOnline;
  final double size;

  const OnlineDot({super.key, required this.isOnline, this.size = 10});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isOnline ? AppColors.online : AppColors.offline,
        border: Border.all(color: Colors.white, width: 1.5),
      ),
    );
  }
}
