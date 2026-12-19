
import 'dart:math' as math;
import 'package:flutter/material.dart';

class MolecularBackground extends StatefulWidget {
  final Widget child;

  const MolecularBackground({
    super.key,
    required this.child,
  });

  @override
  State<MolecularBackground> createState() =>
      _MolecularBackgroundState();
}

class _MolecularBackgroundState
    extends State<MolecularBackground>
    with SingleTickerProviderStateMixin {

  late final AnimationController controller;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 24),
    )..repeat();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF080F1D),
      body: Stack(
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: controller,
              builder: (context, child) {
                return CustomPaint(
                  painter: MolecularPainter(
                    progress: controller.value,
                  ),
                );
              },
            ),
          ),

          Positioned.fill(
            child: widget.child,
          ),
        ],
      ),
    );
  }
}

class MolecularPainter extends CustomPainter {
  final double progress;

  MolecularPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    // Background gradient
    final background = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF080F1D),
          Color(0xFF101D32),
          Color(0xFF080F1D),
        ],
      ).createShader(rect);

    canvas.drawRect(rect, background);

    // Aurora glows
    _drawGlow(
      canvas,
      Offset(size.width * 0.12, size.height * 0.18),
      size.width * 0.48,
      const Color(0xFF087CA7),
    );

    _drawGlow(
      canvas,
      Offset(
        size.width * 0.88,
        size.height * 0.78,
      ),
      size.width * 0.50,
      const Color(0xFF5935A5),
    );

    // Molecular structures
    final scale = size.shortestSide / 400;

    _drawMolecule(
      canvas,
      Offset(
        size.width * 0.82,
        size.height * 0.19,
      ),
      48 * scale,
      progress,
    );

    _drawMolecule(
      canvas,
      Offset(
        size.width * 0.15,
        size.height * 0.78,
      ),
      55 * scale,
      -progress * 0.7,
    );

    _drawMolecule(
      canvas,
      Offset(
        size.width * 0.91,
        size.height * 0.88,
      ),
      28 * scale,
      progress * 0.5,
    );

    // Floating particles
    final random = math.Random(42);

    for (int i = 0; i < 75; i++) {
      final x = random.nextDouble() * size.width;
      final baseY = random.nextDouble() * size.height;

      final y = baseY +
          math.sin(progress * 2 * math.pi + i) * 7 * scale;

      final radius = random.nextDouble() * 1.8 + 0.5;

      final paint = Paint()
        ..color = const Color(0xFF75DFFF)
            .withValues(alpha: 0.12 + random.nextDouble() * 0.25);

      canvas.drawCircle(
        Offset(x, y),
        radius * scale,
        paint,
      );
    }
  }

  void _drawGlow(
    Canvas canvas,
    Offset center,
    double radius,
    Color color,
  ) {
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          color.withValues(alpha: 0.20),
          color.withValues(alpha: 0.07),
          color.withValues(alpha: 0),
        ],
      ).createShader(
        Rect.fromCircle(center: center, radius: radius),
      );

    canvas.drawCircle(center, radius, paint);
  }

  void _drawMolecule(
    Canvas canvas,
    Offset center,
    double radius,
    double rotation,
  ) {
    final points = <Offset>[];

    for (int i = 0; i < 6; i++) {
      final angle = rotation + (math.pi * 2 * i / 6);

      points.add(
        center +
            Offset(
              math.cos(angle) * radius,
              math.sin(angle) * radius,
            ),
      );
    }

    final linePaint = Paint()
      ..color = const Color(0xFF38BDF8).withValues(alpha: 0.20)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    // Molecular bonds
    for (int i = 0; i < 6; i++) {
      canvas.drawLine(
        points[i],
        points[(i + 1) % 6],
        linePaint,
      );

      if (i % 2 == 0) {
        canvas.drawLine(
          center,
          points[i],
          linePaint,
        );
      }
    }

    // Atoms
    for (int i = 0; i < 6; i++) {
      final atomPaint = Paint()
        ..color = i.isEven
            ? const Color(0xFF38BDF8).withValues(alpha: 0.55)
            : const Color(0xFF2DD4BF).withValues(alpha: 0.5);

      canvas.drawCircle(
        points[i],
        3.5,
        atomPaint,
      );

      final glowPaint = Paint()
        ..color = const Color(0xFF38BDF8)
            .withValues(alpha: 0.08)
        ..maskFilter = const MaskFilter.blur(
          BlurStyle.normal,
          8,
        );

      canvas.drawCircle(points[i], 9, glowPaint);
    }

    canvas.drawCircle(
      center,
      4,
      Paint()..color = const Color(0xFF2DD4BF),
    );
  }

  @override
  bool shouldRepaint(covariant MolecularPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
