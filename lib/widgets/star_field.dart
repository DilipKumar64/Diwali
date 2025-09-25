import 'package:flutter/material.dart';
import 'dart:math' as math;

class StarField extends StatefulWidget {
  const StarField({super.key});

  @override
  State<StarField> createState() => _StarFieldState();
}

class _StarFieldState extends State<StarField>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  List<Star> stars = [];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    )..repeat();

    // Generate random stars
    _generateStars();
  }

  void _generateStars() {
    stars.clear();
    for (int i = 0; i < 150; i++) {
      stars.add(Star(
        x: math.Random().nextDouble(),
        y: math.Random().nextDouble(),
        size: math.Random().nextDouble() * 2 + 1,
        twinkleSpeed: math.Random().nextDouble() * 2 + 1,
        brightness: math.Random().nextDouble(),
      ));
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return CustomPaint(
          painter: StarFieldPainter(
            stars: stars,
            animationValue: _animationController.value,
          ),
          size: Size.infinite,
        );
      },
    );
  }
}

class Star {
  final double x;
  final double y;
  final double size;
  final double twinkleSpeed;
  final double brightness;

  Star({
    required this.x,
    required this.y,
    required this.size,
    required this.twinkleSpeed,
    required this.brightness,
  });
}

class StarFieldPainter extends CustomPainter {
  final List<Star> stars;
  final double animationValue;

  StarFieldPainter({
    required this.stars,
    required this.animationValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill;

    for (final star in stars) {
      // Calculate twinkling effect
      final twinklePhase = animationValue * star.twinkleSpeed * 2 * math.pi;
      final twinkle = (math.sin(twinklePhase) + 1) / 2; // 0 to 1
      
      final opacity = star.brightness * 0.3 + twinkle * 0.7;
      
      paint.color = Colors.white.withOpacity(opacity);
      
      final starX = star.x * size.width;
      final starY = star.y * size.height;
      
      // Draw main star point
      canvas.drawCircle(
        Offset(starX, starY),
        star.size,
        paint,
      );
      
      // Draw star glow for larger stars
      if (star.size > 1.5) {
        paint.color = Colors.white.withOpacity(opacity * 0.3);
        canvas.drawCircle(
          Offset(starX, starY),
          star.size * 2,
          paint,
        );
      }
      
      // Draw cross pattern for bright stars
      if (twinkle > 0.8 && star.size > 1.8) {
        paint.color = Colors.white.withOpacity(opacity * 0.8);
        paint.strokeWidth = 0.5;
        paint.style = PaintingStyle.stroke;
        
        // Horizontal line
        canvas.drawLine(
          Offset(starX - star.size * 3, starY),
          Offset(starX + star.size * 3, starY),
          paint,
        );
        
        // Vertical line
        canvas.drawLine(
          Offset(starX, starY - star.size * 3),
          Offset(starX, starY + star.size * 3),
          paint,
        );
        
        paint.style = PaintingStyle.fill;
      }
    }
    
    // Draw some shooting stars occasionally
    if (animationValue > 0.7 && animationValue < 0.75) {
      _drawShootingStar(canvas, size, (animationValue - 0.7) / 0.05);
    }
  }
  
  void _drawShootingStar(Canvas canvas, Size size, double progress) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    
    final startX = size.width * 0.8;
    final startY = size.height * 0.2;
    final endX = size.width * 0.4;
    final endY = size.height * 0.6;
    
    final currentX = startX + (endX - startX) * progress;
    final currentY = startY + (endY - startY) * progress;
    
    // Create gradient for shooting star trail
    final gradient = LinearGradient(
      colors: [
        Colors.white.withOpacity(0.9),
        Colors.orange.withOpacity(0.5),
        Colors.transparent,
      ],
    );
    
    paint.shader = gradient.createShader(
      Rect.fromPoints(
        Offset(currentX - 30, currentY - 15),
        Offset(currentX, currentY),
      ),
    );
    
    // Draw the shooting star trail
    canvas.drawLine(
      Offset(currentX - 30, currentY - 15),
      Offset(currentX, currentY),
      paint,
    );
    
    // Draw the bright head
    paint.shader = null;
    paint.color = Colors.white;
    paint.style = PaintingStyle.fill;
    canvas.drawCircle(Offset(currentX, currentY), 3, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}