import 'dart:math' as math;

import 'package:flutter/material.dart';

class AnimatedBackground extends StatefulWidget {
  final Widget child;
  final bool enabled;

  const AnimatedBackground({
    super.key,
    required this.child,
    this.enabled = true,
  });

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: 12),
    );

    if (widget.enabled) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant AnimatedBackground oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.enabled != widget.enabled) {
      if (widget.enabled) {
        _controller.repeat();
      } else {
        _controller.stop();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final progress = _controller.value * 2.0 * math.pi;
    
        final x = 0.5 + 0.25 * math.cos(progress);
        final y = 0.25 + 0.12 * math.sin(progress);
    
        return Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(
                (x * 2.0) - 1.0,
                (y * 2.0) - 1.0,
              ),
              radius: 1.6,
              colors: const [
                Color(0xFFE0D5FF),
                Color(0xFFB9A4E8),
                Color(0xFF59458A),
                Color(0xFF252044),
                Color(0xFF12121C),
              ],
              stops: const [0.0, 0.25, 0.50, 0.75, 1.0],
            ),
          ),
          child: RepaintBoundary(
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}