import 'dart:math' as math;

import 'package:flutter/material.dart';

class AnimatedBackground extends StatefulWidget {
  final Widget child;

  const AnimatedBackground({
    super.key,
    required this.child,
  });

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground> with SingleTickerProviderStateMixin {

  late final AnimationController _controller;

  static const _backgroundDark = Color(0xFF0C0C0C);
  static const _backgroundLight = Color(0xFFE9ECF7);

  static const _darkPalette = [
    Color(0xFF242335),
    Color(0xFFE0D5FF),
    Color(0xFF59458A),
    Color(0xFF5380C4),
    Color(0xFF65BEE6),
  ];

  static const _lightPalette = [
    Color(0xFFE9ECF7),
    Color(0xFF9B8BD8),
    Color(0xFF718EDB),
    Color(0xFF579DDC),
    Color(0xFF65BEE6),
  ];

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundColor = isDark ? _backgroundDark : _backgroundLight;
    final palette = isDark ? _darkPalette : _lightPalette;

    return AnimatedBuilder(
      animation: _controller,
      child: RepaintBoundary(
        child: widget.child,
      ),
      builder: (context, child) {
        final t = _controller.value * 2 * math.pi;

        final x1 = 0.5 + 0.18 * math.sin(t);
        final y1 = 0.75 + 0.05 * math.sin(2.0 * t);

        final x2 = 0.5 + 0.18 * math.sin(t + math.pi);
        final y2 = 0.78 + 0.05 * math.sin(2.0 * (t + math.pi));

        return Container(
          color: backgroundColor,
          child: Stack(
            fit: StackFit.expand,
            children: [
              _buildHalo(
                x: x1,
                y: y1,
                radius: 0.95,
                colors: [
                  palette[4].withValues(alpha: isDark ? 0.65 : 0.55),
                  palette[3].withValues(alpha: isDark ? 0.50 : 0.40),
                  palette[2].withValues(alpha: isDark ? 0.30 : 0.28),
                  palette[0].withValues(alpha: 0.0),
                ],
              ),
              _buildHalo(
                x: x2,
                y: y2,
                radius: 0.95,
                colors: [
                  palette[3].withValues(alpha: isDark ? 0.60 : 0.50),
                  palette[2].withValues(alpha: isDark ? 0.45 : 0.35),
                  palette[0].withValues(alpha: isDark ? 0.25 : 0.0),
                  palette[0].withValues(alpha: 0.0),
                ],
              ),
              child!,
            ],
          ),
        );
      },
    );
  }

  Widget _buildHalo({
    required double x,
    required double y,
    required double radius,
    required List<Color> colors,
  }) {
    return Positioned.fill(
      child: CustomPaint(
        painter: _HaloPainter(
          center: Alignment(
            x * 2.0 - 1.0,
            y * 2.0 - 1.0,
          ),
          radius: radius,
          colors: colors,
        ),
      ),
    );
  }
}

class _HaloPainter extends CustomPainter {
  final Alignment center;
  final double radius;
  final List<Color> colors;

  const _HaloPainter({
    required this.center,
    required this.radius,
    required this.colors,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    final paint = Paint()
      ..shader = RadialGradient(
        center: center,
        radius: radius,
        colors: colors,
        stops: const [
          0.0,
          0.30,
          0.65,
          1.0,
        ],
      ).createShader(rect);

    canvas.drawRect(rect, paint);
  }

  @override
  bool shouldRepaint(covariant _HaloPainter oldDelegate) {
    return oldDelegate.center != center || oldDelegate.radius != radius || oldDelegate.colors != colors;
  }
}