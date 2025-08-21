// lib/utils/sound_manager.dart
// MODIFIED

import 'package:audioplayers/audioplayers.dart';
import '../models/game_state.dart';

class SoundManager {
  final AudioPlayer _rewardPlayer = AudioPlayer();
  final List<AudioPlayer> _sfxPlayers = [];
  int _sfxPlayerIndex = 0;
  static const int _sfxPlayerPoolSize = 8;
  final AudioPlayer _musicPlayer = AudioPlayer(); // NEW

  SoundManager() {
    for (int i = 0; i < _sfxPlayerPoolSize; i++) {
      _sfxPlayers.add(AudioPlayer()..setReleaseMode(ReleaseMode.stop));
    }
  }

  void _playSfx(String soundFile, GameState gameState) {
    if (!gameState.soundEnabled || _sfxPlayers.isEmpty) return;
    try {
      final player = _sfxPlayers[_sfxPlayerIndex];
      player.play(AssetSource('sounds/$soundFile'));
      _sfxPlayerIndex = (_sfxPlayerIndex + 1) % _sfxPlayerPoolSize;
    } catch (e) {
      print('Error playing SFX sound $soundFile: $e');
    }
  }
  
  Future<void> _playReward(String soundFile, GameState gameState) async {
    if (!gameState.soundEnabled) return;
    try {
      await _rewardPlayer.play(AssetSource('sounds/$soundFile'));
    } catch (e) {
      print('Error playing reward sound $soundFile: $e');
    }
  }

  // --- NEW: Music Control ---
  Future<void> playMusic(GameState gameState) async {
    if (!gameState.musicEnabled || _musicPlayer.state == PlayerState.playing) return;
    try {
      await _musicPlayer.setReleaseMode(ReleaseMode.loop);
      await _musicPlayer.play(AssetSource('music/background_music.mp3'));
    } catch (e) {
      print('Error playing music: $e');
    }
  }

  void stopMusic() {
    _musicPlayer.stop();
  }

  // --- SFX ---
  void playClick(GameState gameState) => _playSfx('click.mp3', gameState);
  void playMove(GameState gameState) => _playSfx('move.mp3', gameState);
  void playFlip(GameState gameState) => _playSfx('flip.mp3', gameState);
  void playMatch(GameState gameState) => _playSfx('match.mp3', gameState);
  void playTimeUp(GameState gameState) => _playSfx('time_up.mp3', gameState);
  void playMeow(GameState gameState) => _playSfx('meow.mp3', gameState);

  // --- Rewards ---
  void playSuccess(GameState gameState) => _playReward('success.mp3', gameState);
  void playUnlock(GameState gameState) => _playReward('unlock.mp3', gameState);

  void dispose() {
    _rewardPlayer.dispose();
    _musicPlayer.dispose(); // NEW
    for (final player in _sfxPlayers) {
      player.dispose();
    }
  }
}