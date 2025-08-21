// lib/screens/settings_screen.dart
// NEW FILE

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/game_state.dart';
import '../utils/sound_manager.dart';
import '../widgets/app_background.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  void _showResetConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Are you sure?'),
        content: const Text('This will reset all your progress, including unlocked cats, high scores, and currency. This action cannot be undone.'),
        actions: [
          TextButton(
            child: const Text('Cancel'),
            onPressed: () => Navigator.of(ctx).pop(),
          ),
          TextButton(
            child: const Text('Reset', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
            onPressed: () {
              // This needs to listen: false because we are in a dialog
              final gameState = Provider.of<GameState>(context, listen: false);
              final soundManager = Provider.of<SoundManager>(context, listen: false);
              
              // Stop music before resetting
              soundManager.stopMusic();
              gameState.resetAllProgress().then((_) {
                // Restart music if it's enabled after reset
                soundManager.playMusic(gameState);
              });
              
              Navigator.of(ctx).pop(); // Close the dialog
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Game progress has been reset!'),
                  backgroundColor: Colors.green,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text('Settings', style: TextStyle(fontFamily: 'Luckiest Guy', letterSpacing: 1.5, color: Colors.white)),
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: Consumer<GameState>(
          builder: (context, gameState, child) {
            return ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                _buildCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionTitle('Audio'),
                      SwitchListTile(
                        title: const Text('Sound Effects', style: TextStyle(fontWeight: FontWeight.bold)),
                        value: gameState.soundEnabled,
                        onChanged: (value) {
                          gameState.toggleSound();
                        },
                        secondary: const Icon(Icons.volume_up, color: Colors.orange),
                      ),
                      SwitchListTile(
                        title: const Text('Music', style: TextStyle(fontWeight: FontWeight.bold)),
                        value: gameState.musicEnabled,
                        onChanged: (value) {
                          gameState.toggleMusic();
                          if (value) {
                            context.read<SoundManager>().playMusic(gameState);
                          } else {
                            context.read<SoundManager>().stopMusic();
                          }
                        },
                        secondary: const Icon(Icons.music_note, color: Colors.orange),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _buildCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionTitle('Game Data'),
                      ListTile(
                        leading: const Icon(Icons.warning_amber_rounded, color: Colors.red),
                        title: const Text('Reset All Progress', style: TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: const Text('Erase all scores, cats, and tokens.'),
                        onTap: () => _showResetConfirmation(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _buildCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionTitle('About'),
                      ListTile(
                        leading: const Icon(Icons.info_outline, color: Colors.orange),
                        title: const Text('Credits', style: TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('Paws and Puzzles by Poorvi Gupta'),
                        onTap: () {
                          showAboutDialog(
                            context: context,
                            applicationName: 'Paws and Puzzles',
                            applicationVersion: '1.0.0',
                            applicationIcon: Image.asset('assets/iconz.png', width: 60),
                            applicationLegalese: '©2024 Poorvi Gupta',
                            children: [
                              const SizedBox(height: 10),
                              const Text('Built with Flutter. Rive animations by Rive Community. Music and sounds from Pixabay.'),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: Colors.orange.shade800,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
  
  Widget _buildCard({required Widget child}) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: child,
    );
  }
}