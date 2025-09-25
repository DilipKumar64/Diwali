import 'package:flutter/material.dart';
import 'package:simple_animations/simple_animations.dart';
import 'dart:math' as math;

class DiyaWidget extends StatefulWidget {
  final bool isLit;
  final VoidCallback onTap;
  final double size;
  final Duration animationDuration;

  const DiyaWidget({
    super.key,
    required this.isLit,
    required this.onTap,
    this.size = 80.0,
    this.animationDuration = const Duration(milliseconds: 800),
  });

  @override
  State<DiyaWidget> createState() => _DiyaWidgetState();
}

class _DiyaWidgetState extends State<DiyaWidget>
    with TickerProviderStateMixin {
  late AnimationController _flameController;
  late AnimationController _glowController;
  late AnimationController _lightUpController;

  @override
  void initState() {
    super.initState();
    
    // Flame flickering animation
    _flameController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    
    // Glow pulsing animation
    _glowController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    
    // Light up animation
    _lightUpController = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );

    if (widget.isLit) {
      _startAnimations();
    }
  }

  @override
  void didUpdateWidget(DiyaWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isLit != oldWidget.isLit) {
      if (widget.isLit) {
        _startAnimations();
      } else {
        _stopAnimations();
      }
    }
  }

  void _startAnimations() {
    _lightUpController.forward();
    _flameController.repeat();
    _glowController.repeat(reverse: true);
  }

  void _stopAnimations() {
    _lightUpController.reverse();
    _flameController.stop();
    _glowController.stop();
  }

  @override
  void dispose() {
    _flameController.dispose();
    _glowController.dispose();
    _lightUpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: SizedBox(
        width: widget.size,
        height: widget.size * 1.5,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Glow effect
            if (widget.isLit)
              AnimatedBuilder(
                animation: _glowController,
                builder: (context, child) {
                  return Container(
                    width: widget.size * (1.5 + _glowController.value * 0.3),
                    height: widget.size * (1.5 + _glowController.value * 0.3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          Colors.orange.withOpacity(0.1 + _glowController.value * 0.2),
                          Colors.orange.withOpacity(0.05),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  );
                },
              ),
            
            // Diya base
            Positioned(
              bottom: 0,
              child: CustomPaint(
                size: Size(widget.size, widget.size * 0.6),
                painter: DiyaPainter(
                  isLit: widget.isLit,
                  lightUpProgress: _lightUpController.value,
                ),
              ),
            ),
            
            // Flame
            if (widget.isLit)
              Positioned(
                bottom: widget.size * 0.45,
                child: AnimatedBuilder(
                  animation: _flameController,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _lightUpController.value,
                      child: CustomPaint(
                        size: Size(widget.size * 0.3, widget.size * 0.8),
                        painter: FlamePainter(
                          flickerValue: _flameController.value,
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class DiyaPainter extends CustomPainter {
  final bool isLit;
  final double lightUpProgress;

  DiyaPainter({
    required this.isLit,
    required this.lightUpProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill;

    // Diya body gradient
    final diyaGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: isLit
          ? [
              Color.lerp(const Color(0xFF8D6E63), const Color(0xFFFFB74D), lightUpProgress)!,
              Color.lerp(const Color(0xFF5D4037), const Color(0xFFFF8F00), lightUpProgress)!,
            ]
          : [
              const Color(0xFF8D6E63),
              const Color(0xFF5D4037),
            ],
    );

    paint.shader = diyaGradient.createShader(
      Rect.fromLTWH(0, 0, size.width, size.height),
    );

    // Draw diya shape
    final path = Path();
    
    // Main bowl
    path.addOval(Rect.fromLTWH(
      size.width * 0.1,
      size.height * 0.3,
      size.width * 0.8,
      size.height * 0.4,
    ));
    
    // Spout
    final spoutPath = Path();
    spoutPath.moveTo(size.width * 0.85, size.height * 0.5);
    spoutPath.quadraticBezierTo(
      size.width * 0.95,
      size.height * 0.45,
      size.width * 0.9,
      size.height * 0.55,
    );
    spoutPath.lineTo(size.width * 0.85, size.height * 0.6);
    spoutPath.close();
    
    path.addPath(spoutPath, Offset.zero);
    
    canvas.drawPath(path, paint);

    // Rim highlight
    if (isLit) {
      paint.shader = null;
      paint.color = Colors.orange.withOpacity(0.6 * lightUpProgress);
      paint.strokeWidth = 2.0;
      paint.style = PaintingStyle.stroke;
      
      canvas.drawOval(
        Rect.fromLTWH(
          size.width * 0.1,
          size.height * 0.3,
          size.width * 0.8,
          size.height * 0.1,
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class FlamePainter extends CustomPainter {
  final double flickerValue;

  FlamePainter({required this.flickerValue});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill;

    // Flame gradient
    final flameGradient = LinearGradient(
      begin: Alignment.bottomCenter,
      end: Alignment.topCenter,
      colors: [
        Colors.red.withOpacity(0.8),
        Colors.orange,
        Colors.yellow,
        Colors.yellow.withOpacity(0.7),
      ],
    );

    paint.shader = flameGradient.createShader(
      Rect.fromLTWH(0, 0, size.width, size.height),
    );

    // Create flame shape with flicker effect
    final flickerOffset = (flickerValue * 2 * 3.14159);
    final flickerAmount = 0.1 + 0.05 * (1 + math.sin(flickerOffset));
    
    final path = Path();
    path.moveTo(size.width * 0.5, size.height);
    
    // Left side of flame with flicker
    path.quadraticBezierTo(
      size.width * (0.2 + flickerAmount * 0.3),
      size.height * (0.7 - flickerAmount * 0.1),
      size.width * (0.3 + flickerAmount * 0.2),
      size.height * (0.4 - flickerAmount * 0.1),
    );
    
    path.quadraticBezierTo(
      size.width * (0.4 - flickerAmount * 0.1),
      size.height * (0.2 + flickerAmount * 0.1),
      size.width * 0.5,
      size.height * (0.1 - flickerAmount * 0.05),
    );
    
    // Right side of flame with flicker
    path.quadraticBezierTo(
      size.width * (0.6 + flickerAmount * 0.1),
      size.height * (0.2 + flickerAmount * 0.1),
      size.width * (0.7 - flickerAmount * 0.2),
      size.height * (0.4 - flickerAmount * 0.1),
    );
    
    path.quadraticBezierTo(
      size.width * (0.8 - flickerAmount * 0.3),
      size.height * (0.7 - flickerAmount * 0.1),
      size.width * 0.5,
      size.height,
    );
    
    canvas.drawPath(path, paint);

    // Inner bright core
    paint.shader = null;
    paint.color = Colors.white.withOpacity(0.4);
    
    final innerPath = Path();
    innerPath.moveTo(size.width * 0.5, size.height * 0.8);
    innerPath.quadraticBezierTo(
      size.width * 0.45,
      size.height * 0.5,
      size.width * 0.5,
      size.height * 0.3,
    );
    innerPath.quadraticBezierTo(
      size.width * 0.55,
      size.height * 0.5,
      size.width * 0.5,
      size.height * 0.8,
    );
    
    canvas.drawPath(innerPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}