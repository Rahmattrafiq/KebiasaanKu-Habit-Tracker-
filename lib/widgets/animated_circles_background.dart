
import 'dart:math' as math;
import 'package:flutter/material.dart';

class AnimatedCirclesBackground extends StatefulWidget {
  final Widget child;

  const AnimatedCirclesBackground({
    super.key,
    required this.child,
  });

  @override
  State<AnimatedCirclesBackground> createState() =>
      _AnimatedCirclesBackgroundState();
}

class _AnimatedCirclesBackgroundState
    extends State<AnimatedCirclesBackground>
    with SingleTickerProviderStateMixin {

  late AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _circle({
    required double size,
    required Color color,
    required Offset movement,
    required double phase,
  }) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final progress =
            _controller.value * 2 * math.pi + phase;

        return Transform.translate(
          offset: Offset(
            movement.dx * math.sin(progress),
            movement.dy * math.cos(progress),
          ),
          child: Transform.scale(
            scale: 1 + 0.035 * math.sin(progress),
            child: child,
          ),
        );
      },
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          top: -90,
          right: -100,
          child: _circle(
            size: 380,
            color: const Color(0xFF8A6046)
                .withValues(alpha: 0.25),
            movement: const Offset(25, 35),
            phase: 0,
          ),
        ),

        Positioned(
          top: 280,
          left: -130,
          child: _circle(
            size: 350,
            color: const Color(0xFFA87960)
                .withValues(alpha: 0.20),
            movement: const Offset(30, 45),
            phase: 2,
          ),
        ),

        Positioned.fill(
          child: widget.child,
        ),
      ],
    );
  }
}
