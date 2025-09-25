import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

class SoundService {
  static final SoundService _instance = SoundService._internal();
  factory SoundService() => _instance;
  SoundService._internal();

  final AudioPlayer _effectsPlayer = AudioPlayer();
  final AudioPlayer _backgroundPlayer = AudioPlayer();
  
  bool _soundEnabled = true;
  bool get soundEnabled => _soundEnabled;

  void toggleSound() {
    _soundEnabled = !_soundEnabled;
    if (!_soundEnabled) {
      _effectsPlayer.stop();
      _backgroundPlayer.stop();
    }
  }

  Future<void> playLightUpSound() async {
    if (!_soundEnabled) return;
    
    try {
      // Play a light-up sound effect (bell chime)
      HapticFeedback.lightImpact();
      
      // For now, we'll use system sound
      // In a real app, you would add actual sound files to assets
      await SystemSound.play(SystemSoundType.click);
      
    } catch (e) {
      print('Error playing light-up sound: $e');
    }
  }

  Future<void> playCompletionSound() async {
    if (!_soundEnabled) return;
    
    try {
      // Play completion celebration sound
      HapticFeedback.heavyImpact();
      
      // Multiple system sounds for celebration effect
      for (int i = 0; i < 3; i++) {
        await Future.delayed(Duration(milliseconds: i * 200));
        await SystemSound.play(SystemSoundType.click);
      }
      
    } catch (e) {
      print('Error playing completion sound: $e');
    }
  }

  Future<void> playBackgroundMusic() async {
    if (!_soundEnabled) return;
    
    try {
      // In a real app, you would play soothing background music
      // await _backgroundPlayer.play(AssetSource('sounds/diwali_background.mp3'));
      // await _backgroundPlayer.setReleaseMode(ReleaseMode.loop);
      print('Background music would play here');
      
    } catch (e) {
      print('Error playing background music: $e');
    }
  }

  Future<void> stopBackgroundMusic() async {
    try {
      await _backgroundPlayer.stop();
    } catch (e) {
      print('Error stopping background music: $e');
    }
  }

  void dispose() {
    _effectsPlayer.dispose();
    _backgroundPlayer.dispose();
  }
}