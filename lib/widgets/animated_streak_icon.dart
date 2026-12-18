
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../widgets/animated_streak_icon.dart';

class AnimatedStreakIcon extends StatefulWidget {
  const AnimatedStreakIcon({super.key, this.size = 30});

  final double size;

  @override
  State<AnimatedStreakIcon> createState() =>
      _AnimatedStreakIconState();
}

class _AnimatedStreakIconState extends State<AnimatedStreakIcon>
    with SingleTickerProviderStateMixin {

  late AnimationController controller;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final glow = controller.value;

        return Transform.scale(
          scale: 1 + (glow * 0.10),
          child: Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.orange.withValues(
                    alpha: 0.25 + glow * 0.45,
                  ),
                  blurRadius: 5 + glow * 18,
                  spreadRadius: glow * 3,
                ),
              ],
            ),
            child: Icon(
              Icons.local_fire_department_rounded,
              size: widget.size,
              color: Color.lerp(
                const Color(0xFFFF9800),
                const Color(0xFFFFD54F),
                glow,
              ),
            ),
          ),
        );
      },
    );
  }
}
