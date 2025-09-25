import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math' as math;
import '../widgets/diya_widget.dart';
import '../widgets/star_field.dart';
import '../services/sound_service.dart';

class DiwaliCeremonyScreen extends StatefulWidget {
  const DiwaliCeremonyScreen({super.key});

  @override
  State<DiwaliCeremonyScreen> createState() => _DiwaliCeremonyScreenState();
}

class _DiwaliCeremonyScreenState extends State<DiwaliCeremonyScreen>
    with TickerProviderStateMixin {
  List<bool> _diyaStates = List.generate(9, (index) => false);
  late AnimationController _titleAnimationController;
  late AnimationController _ceremonyController;
  bool _ceremonyStarted = false;
  int _currentDiyaIndex = 0;
  final SoundService _soundService = SoundService();
  
  // Predefined positions for diyas in a beautiful arrangement
  final List<Offset> _diyaPositions = [
    const Offset(0.5, 0.7), // Center bottom
    const Offset(0.3, 0.6), // Left middle
    const Offset(0.7, 0.6), // Right middle
    const Offset(0.2, 0.45), // Left top
    const Offset(0.8, 0.45), // Right top
    const Offset(0.5, 0.45), // Center top
    const Offset(0.1, 0.3), // Far left
    const Offset(0.9, 0.3), // Far right
    const Offset(0.5, 0.25), // Top center
  ];

  @override
  void initState() {
    super.initState();
    _titleAnimationController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    
    _ceremonyController = AnimationController(
      duration: const Duration(seconds: 10),
      vsync: this,
    );
    
    _titleAnimationController.forward();
  }

  @override
  void dispose() {
    _titleAnimationController.dispose();
    _ceremonyController.dispose();
    super.dispose();
  }

  void _lightDiya(int index) {
    if (!_diyaStates[index]) {
      _soundService.playLightUpSound();
      setState(() {
        _diyaStates[index] = true;
      });
      
      // Check if all diyas are lit for completion sound
      Future.delayed(const Duration(milliseconds: 300), () {
        if (_litDiyasCount == _diyaPositions.length) {
          _soundService.playCompletionSound();
        }
      });
    }
  }

  void _startAutoCeremony() {
    setState(() {
      _ceremonyStarted = true;
      _diyaStates = List.generate(9, (index) => false);
      _currentDiyaIndex = 0;
    });

    _ceremonyController.reset();
    _ceremonyController.forward();
    
    // Light diyas one by one with intervals
    for (int i = 0; i < _diyaPositions.length; i++) {
      Future.delayed(Duration(milliseconds: 800 * (i + 1)), () {
        if (mounted) {
          _lightDiya(i);
        }
      });
    }
  }

  void _resetCeremony() {
    setState(() {
      _ceremonyStarted = false;
      _diyaStates = List.generate(9, (index) => false);
      _currentDiyaIndex = 0;
    });
    _ceremonyController.reset();
  }

  int get _litDiyasCount => _diyaStates.where((lit) => lit).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(
              _soundService.soundEnabled ? Icons.volume_up : Icons.volume_off,
              color: Colors.orange.shade300,
            ),
            onPressed: () {
              setState(() {
                _soundService.toggleSound();
              });
            },
            tooltip: 'Toggle Sound',
          ),
        ],
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.2,
            colors: [
              Color(0xFF1A237E),
              Color(0xFF0D1421),
              Color(0xFF000000),
            ],
          ),
        ),
        child: Stack(
          children: [
            // Animated star field background
            const StarField(),
            
            // Rangoli pattern decoration
            Positioned.fill(
              child: CustomPaint(
                painter: RangoliPainter(),
              ),
            ),
            
            // Main content
            SafeArea(
              child: Column(
                children: [
                  // Title section
                  AnimatedBuilder(
                    animation: _titleAnimationController,
                    builder: (context, child) {
                      return Transform.translate(
                        offset: Offset(0, -50 * (1 - _titleAnimationController.value)),
                        child: Opacity(
                          opacity: _titleAnimationController.value,
                          child: Padding(
                            padding: const EdgeInsets.all(20.0),
                            child: Column(
                              children: [
                                Text(
                                  'शुभ दीपावली',
                                  style: TextStyle(
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.orange.shade300,
                                    shadows: [
                                      Shadow(
                                        color: Colors.orange.withOpacity(0.5),
                                        blurRadius: 10,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Digital Diya Lighting Ceremony',
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.orange.shade100,
                                    fontWeight: FontWeight.w300,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Tap each diya to light them up',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey.shade400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  
                  // Progress indicator
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 40),
                    child: LinearProgressIndicator(
                      value: _litDiyasCount / _diyaPositions.length,
                      backgroundColor: Colors.grey.shade800,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Colors.orange.shade400,
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 10),
                  
                  Text(
                    '$_litDiyasCount/${_diyaPositions.length} Diyas Lit',
                    style: TextStyle(
                      color: Colors.orange.shade200,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  
                  // Diya arrangement area
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      child: Stack(
                        children: [
                          // Diyas
                          ...List.generate(_diyaPositions.length, (index) {
                            final position = _diyaPositions[index];
                            return AnimatedPositioned(
                              duration: Duration(milliseconds: 500 + index * 100),
                              curve: Curves.elasticOut,
                              left: (MediaQuery.of(context).size.width - 40) * position.dx - 40,
                              top: (MediaQuery.of(context).size.height * 0.4) * position.dy,
                              child: DiyaWidget(
                                isLit: _diyaStates[index],
                                onTap: () => _lightDiya(index),
                                size: 80,
                                animationDuration: const Duration(milliseconds: 600),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                  
                  // Control buttons
                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton.icon(
                          onPressed: _ceremonyStarted ? null : _startAutoCeremony,
                          icon: const Icon(Icons.auto_awesome),
                          label: const Text('Auto Ceremony'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange.shade700,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                          ),
                        ),
                        
                        ElevatedButton.icon(
                          onPressed: _resetCeremony,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Reset'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.grey.shade700,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                          ),
                        ),
                        
                        ElevatedButton.icon(
                          onPressed: _litDiyasCount > 0 ? _shareCeremony : null,
                          icon: const Icon(Icons.share),
                          label: const Text('Share'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue.shade700,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Blessing message
                  if (_litDiyasCount == _diyaPositions.length)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 800),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Text(
                            '🎉 दीपों की रोशनी से भर उठा आपका घर! 🎉',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.orange.shade200,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'May the light of diyas illuminate your life with happiness and prosperity!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.orange.shade100,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _shareCeremony() {
    if (_litDiyasCount == 0) return;
    
    final message = _litDiyasCount == _diyaPositions.length 
        ? '🎉 I just completed the Digital Diwali Ceremony! All $_litDiyasCount diyas are glowing beautifully. शुभ दीपावली! ✨\n\nMay the light of diyas illuminate your life with happiness and prosperity!\n\n#Diwali #DigitalDiwali #Flutter #HappyDiwali'
        : '🪔 Lighting up the Digital Diwali Ceremony... $_litDiyasCount/${_diyaPositions.length} diyas lit so far! ✨\n\n#Diwali #DigitalDiwali #Flutter #ShubhDeepavali';
    
    // For now, show the message that would be shared
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A237E),
        title: Text(
          'Share Your Ceremony',
          style: TextStyle(color: Colors.orange.shade300),
        ),
        content: SingleChildScrollView(
          child: Text(
            message,
            style: const TextStyle(color: Colors.white),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Close',
              style: TextStyle(color: Colors.orange.shade300),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              // In a real app, you would use share_plus package here:
              // Share.share(message);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Message copied to clipboard!'),
                  backgroundColor: Colors.orange.shade700,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange.shade700,
            ),
            child: const Text('Copy Message'),
          ),
        ],
      ),
    );
  }
}

class RangoliPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final center = Offset(size.width * 0.5, size.height * 0.8);
    
    // Draw subtle rangoli pattern
    for (int i = 0; i < 8; i++) {
      final angle = (i * math.pi * 2) / 8;
      final startRadius = 50.0;
      final endRadius = 120.0;
      
      paint.color = Colors.orange.withOpacity(0.1);
      
      // Draw radiating lines
      canvas.drawLine(
        Offset(
          center.dx + math.cos(angle) * startRadius,
          center.dy + math.sin(angle) * startRadius,
        ),
        Offset(
          center.dx + math.cos(angle) * endRadius,
          center.dy + math.sin(angle) * endRadius,
        ),
        paint,
      );
    }
    
    // Draw concentric circles
    for (int i = 1; i <= 3; i++) {
      paint.color = Colors.orange.withOpacity(0.05 * i);
      canvas.drawCircle(center, 40.0 * i, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}