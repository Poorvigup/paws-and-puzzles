// lib/screens/profile_screen.dart
// MODIFIED

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/game_state.dart';
import '../widgets/app_background.dart';
import 'avatar_selection_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final gameState = context.watch<GameState>();
    final int currentHour = DateTime.now().hour;
    final bool isNight = currentHour >= 20 || currentHour < 6;

    return AppBackground(
      isNight: isNight,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text('Player Passport', style: TextStyle(fontFamily: 'Luckiest Guy', letterSpacing: 1.5, color: Colors.white)),
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const AvatarSelectionScreen()));
                  },
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      CircleAvatar(
                        radius: 75,
                        backgroundColor: Colors.white.withOpacity(0.8),
                        child: Padding(
                          padding: const EdgeInsets.all(5.0),
                          child: ClipOval(
                            child: Image.asset(gameState.getCatAvatar(gameState.playerAvatar)),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.blueAccent,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2)
                        ),
                        child: const Icon(Icons.edit, color: Colors.white, size: 20),
                      )
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                
                _buildLevelProgress(gameState),
                const SizedBox(height: 24),
                
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  // THE FIX: Changed childAspectRatio to 1.0 to make cards square,
                  // providing enough height to prevent overflow.
                  childAspectRatio: 1.0,
                  children: [
                    _buildStatCard(
                      icon: Icons.emoji_events_rounded, iconColor: Colors.amber,
                      title: 'Best Score', value: '${gameState.overallBestScore}',
                    ),
                    _buildStatCard(
                      icon: Icons.catching_pokemon, iconColor: Colors.blueAccent,
                      title: 'Fish Tokens', value: '${gameState.fishTokens}',
                    ),
                    _buildStatCard(
                      icon: Icons.pets, iconColor: Colors.green,
                      title: 'Cats Adopted', value: '${gameState.unlockedCats.length} / ${gameState.availableCats.length}',
                    ),
                    _buildStatCard(
                      icon: Icons.lightbulb_outline, iconColor: Colors.purple.shade300,
                      title: 'Hints Left', value: '${gameState.hintCount}',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLevelProgress(GameState gameState) {
    const int xpForNextLevel = 200;
    final int xpAtLevelStart = (gameState.currentLevel - 1) * xpForNextLevel;
    final int currentLevelXp = gameState.totalXp - xpAtLevelStart;
    final double progress = currentLevelXp / xpForNextLevel;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Level ${gameState.currentLevel}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                Text('$currentLevelXp / $xpForNextLevel XP', style: TextStyle(color: Colors.grey.shade600, fontSize: 16)),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 12,
                backgroundColor: Colors.grey.shade200,
                color: Colors.orange,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({required IconData icon, required Color iconColor, required String title, required String value}) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 25,
              backgroundColor: iconColor.withOpacity(0.15),
              child: Icon(icon, size: 30, color: iconColor),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}