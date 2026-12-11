

import 'dart:math' as math;
import 'package:flutter/material.dart';

class WaterBottle extends StatefulWidget {
  final double progress;
  final bool animationEnabled;

  const WaterBottle({
    super.key,
    required this.progress,
    this.animationEnabled = true,
  });

  @override
  State<WaterBottle> createState() => _WaterBottleState();
}

class _WaterBottleState extends State<WaterBottle>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );

    if (widget.animationEnabled) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant WaterBottle oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.animationEnabled !=
        widget.animationEnabled) {
      if (widget.animationEnabled) {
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
    final reduceMotion =
        MediaQuery.of(context).disableAnimations ||
            !widget.animationEnabled;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(
        begin: 0,
        end: widget.progress.clamp(0.0, 1.0).toDouble(),
      ),
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 800),
      curve: Curves.easeInOut,
      builder: (context, level, child) {
        return AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return CustomPaint(
              size: const Size(150, 250),
              painter: BottlePainter(
                progress: level,
                wave: reduceMotion
                    ? 0
                    : _controller.value * 2 * math.pi,
              ),
            );
          },
        );
      },
    );
  }
}

class BottlePainter extends CustomPainter {
  final double progress;
  final double wave;

  BottlePainter({
    required this.progress,
    required this.wave,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Soft shadow beneath the bottle
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.96),
        width: w * 0.82,
        height: 15,
      ),
      Paint()
        ..color = const Color(0x50001A33)
        ..maskFilter =
        const MaskFilter.blur(BlurStyle.normal, 8),
    );

    // Bottle shape
    final bottle = Path()
      ..moveTo(w * 0.33, h * 0.15)
      ..lineTo(w * 0.67, h * 0.15)
      ..lineTo(w * 0.67, h * 0.23)
      ..quadraticBezierTo(
        w * 0.87, h * 0.26,
        w * 0.87, h * 0.38,
      )
      ..lineTo(w * 0.87, h * 0.84)
      ..quadraticBezierTo(
        w * 0.87, h * 0.93,
        w * 0.72, h * 0.93,
      )
      ..lineTo(w * 0.28, h * 0.93)
      ..quadraticBezierTo(
        w * 0.13, h * 0.93,
        w * 0.13, h * 0.84,
      )
      ..lineTo(w * 0.13, h * 0.38)
      ..quadraticBezierTo(
        w * 0.13, h * 0.26,
        w * 0.33, h * 0.23,
      )
      ..close();

    final bounds = bottle.getBounds();

    // Glass background
    canvas.drawPath(
      bottle,
      Paint()
        ..shader = const LinearGradient(
          colors: [
            Color(0x66FFFFFF),
            Color(0x1590E0EF),
            Color(0x10FFFFFF),
            Color(0x55FFFFFF),
          ],
        ).createShader(bounds),
    );

    canvas.save();
    canvas.clipPath(bottle);

    // Animated water level
    if (progress > 0) {
      final waterY = h * 0.93 - h * 0.70 * progress;

      final water = Path()
        ..moveTo(0, waterY);

      for (double x = 0; x <= w; x += 2) {
        final y = waterY +
            math.sin(x / w * 2 * math.pi + wave) * 5;

        water.lineTo(x, y);
      }

      water
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close();

      canvas.drawPath(
        water,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF90E0EF),
              Color(0xFF00B4D8),
              Color(0xFF0077B6),
            ],
          ).createShader(bounds),
      );
    }

    // Glass reflections
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          w * 0.20,
          h * 0.32,
          7,
          h * 0.48,
        ),
        const Radius.circular(8),
      ),
      Paint()..color = const Color(0x65FFFFFF),
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          w * 0.79,
          h * 0.38,
          3,
          h * 0.40,
        ),
        const Radius.circular(8),
      ),
      Paint()..color = const Color(0x45FFFFFF),
    );

    // Measurement markings
    for (int i = 0; i < 6; i++) {
      final y = h * 0.40 + i * 17;

      canvas.drawLine(
        Offset(w * 0.64, y),
        Offset(w * 0.76, y),
        Paint()
          ..color = const Color(0x70FFFFFF)
          ..strokeWidth = 1.5
          ..strokeCap = StrokeCap.round,
      );
    }

    canvas.restore();

    // Bottle outline
    canvas.drawPath(
      bottle,
      Paint()
        ..color = const Color(0xAAE5FAFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // Metallic bottle cap
    final cap = Rect.fromLTWH(
      w * 0.30,
      h * 0.05,
      w * 0.40,
      h * 0.11,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        cap,
        const Radius.circular(7),
      ),
      Paint()
        ..shader = const LinearGradient(
          colors: [
            Color(0xFF4989A8),
            Color(0xFFE3F7FF),
            Color(0xFF70B6D5),
            Color(0xFF39748F),
          ],
        ).createShader(cap),
    );

    for (int i = 1; i < 8; i++) {
      final x = cap.left + cap.width / 8 * i;

      canvas.drawLine(
        Offset(x, cap.top + 5),
        Offset(x, cap.bottom - 5),
        Paint()
          ..color = const Color(0x556198B2)
          ..strokeWidth = 1,
      );
    }
  }

  @override
  bool shouldRepaint(covariant BottlePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.wave != wave;
  }
}
