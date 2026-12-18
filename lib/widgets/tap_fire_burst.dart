
import 'package:flutter/material.dart';

class TapFireBurst extends StatefulWidget {
  const TapFireBurst({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  State<TapFireBurst> createState() => _TapFireBurstState();
}

class _TapFireBurstState extends State<TapFireBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  bool _showParticles = false;

  final List<Offset> _directions = const [
    Offset(0, -95),
    Offset(45, -85),
    Offset(-45, -85),
    Offset(85, -35),
    Offset(-85, -35),
    Offset(100, 25),
    Offset(-100, 25),
    Offset(55, 85),
    Offset(-55, 85),
    Offset(0, 105),
    Offset(25, -115),
    Offset(-25, -115),
  ];

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() {
          _showParticles = false;
        });
      }
    });
  }

  void _burst() {
    setState(() {
      _showParticles = true;
    });

    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _burst,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 240,
        height: 240,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            widget.child,

            if (_showParticles)
              ...List.generate(_directions.length, (index) {
                final direction = _directions[index];

                final delay = index * 0.035;
                final start = delay;
                final end = (start + 0.75).clamp(0.0, 1.0);

                final animation = CurvedAnimation(
                  parent: _controller,
                  curve: Interval(
                    start,
                    end,
                    curve: Curves.easeOut,
                  ),
                );

                return AnimatedBuilder(
                  animation: animation,
                  builder: (context, child) {
                    final progress = animation.value;

                    return IgnorePointer(
                      child: Opacity(
                        opacity: (1 - progress).clamp(0.0, 1.0),
                        child: Transform.translate(
                          offset: Offset(
                            direction.dx * progress,
                            direction.dy * progress,
                          ),
                          child: Transform.scale(
                            scale: 1 - (progress * 0.65),
                            child: Icon(
                              Icons.local_fire_department_rounded,
                              size: 15 + (index % 3) * 5,
                              color: index % 2 == 0
                                  ? const Color(0xFFFFB52E)
                                  : const Color(0xFFFF7628),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              }),
          ],
        ),
      ),
    );
  }
}
