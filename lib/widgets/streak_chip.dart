
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class StreakChip extends StatefulWidget {
  const StreakChip({
    super.key,
    required this.streak,
  });

  final int streak;

  @override
  State<StreakChip> createState() => _StreakChipState();
}

class _StreakChipState extends State<StreakChip>
    with SingleTickerProviderStateMixin {

  late AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.streak > 0;

    final color = active
        ? AppColors.accent
        : Theme.of(context).colorScheme.outline;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (active)
            AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                final glow = _controller.value;

                return Transform.scale(
                  scale: 1 + (0.12 * glow),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.orange.withValues(
                            alpha: 0.25 + (glow * 0.55),
                          ),
                          blurRadius: 3 + (glow * 10),
                          spreadRadius: glow * 2,
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.local_fire_department_rounded,
                      size: 18,
                      color: Color.lerp(
                        const Color(0xFFFF9800),
                        const Color(0xFFFFD54F),
                        glow,
                      ),
                    ),
                  ),
                );
              },
            )
          else
            Icon(
              Icons.local_fire_department_rounded,
              size: 16,
              color: color,
            ),

          const SizedBox(width: 4),

          Text(
            '${widget.streak}',
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
