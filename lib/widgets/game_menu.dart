import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/game_state.dart';
import '../screens/cat_collection_screen.dart';
import '../screens/pet_home_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/profile_screen.dart'; // Import SettingsScreen
import '../utils/sound_manager.dart';
import 'cat_animation.dart';

class GameMenu extends StatelessWidget {
  final Function(GameMode) onGameSelected;

  const GameMenu({Key? key, required this.onGameSelected}) : super(key: key);

  @override
Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // THE FIX: The passport button is now restyled to match the puzzle buttons.
          GestureDetector(
            onTap: () {
              context.read<SoundManager>().playClick(context.read<GameState>());
              Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen()));
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  )
                ],
              ),
              child: Consumer<GameState>(
                builder: (context, gameState, child) {
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: Colors.orange.shade100,
                        child: Padding(
                          padding: const EdgeInsets.all(3.0),
                          child: ClipOval(
                            child: Image.asset(gameState.getCatAvatar(gameState.playerAvatar)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Player Passport',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                          ),
                          Text(
                            'Level ${gameState.currentLevel}',
                            style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          
          const SizedBox(height: 20), // Reduced spacing slightly
          Expanded(
            child: SingleChildScrollView(
              child: Wrap(
                spacing: 16, runSpacing: 16, alignment: WrapAlignment.center,
                children: [
                   _buildGameModeButton(context, 'Kitty Merge', Icons.merge_type, GameMode.kittyMerge, 'Merge icons to level up!'),
                  _buildGameModeButton(context, 'Sliding Puzzle', Icons.grid_view, GameMode.sliding, 'Slide tiles to solve!'),
                  _buildGameModeButton(context, 'Memory Game', Icons.psychology, GameMode.memory, 'Match the cat pairs!'),
                  _buildGameModeButton(context, 'Quick Match', Icons.flash_on, GameMode.match, 'Fast-paced matching!'),
                  _buildGameModeButton(context, 'Word Search', Icons.search, GameMode.wordSearch, 'Find the hidden words!'),
                  _buildGameModeButton(context, 'Feline Sudoku', Icons.grid_on, GameMode.felineSudoku, 'Solve the logic puzzle!'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 16.0,
            runSpacing: 12.0,
            children: [
              _buildPetButton(context),
              _buildCollectionButton(context),
              _buildDifficultySelector(context),
            ],
          ),
        ],
      ),
    );
  }  
  Widget _buildPetButton(BuildContext context) {
    return GestureDetector(
      onTap: () {
        context.read<SoundManager>().playClick(context.read<GameState>());
        Navigator.push(context, MaterialPageRoute(builder: (context) => const PetHomeScreen()));
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 4, offset: const Offset(0, 2))]),
        child: const Icon(Icons.pets, color: Colors.orange, size: 24),
      ),
    );
  }

  Widget _buildGameModeButton(BuildContext context, String title, IconData icon, GameMode mode, String description) {
    final double buttonSize = (MediaQuery.of(context).size.width - 40 - 16 * 2) / 2.2;
    return GestureDetector(
      onTap: () {
        context.read<SoundManager>().playClick(context.read<GameState>());
        onGameSelected(mode);
      },
      child: SizedBox(
        width: buttonSize, height: buttonSize,
        child: Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 4))]),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 40, color: Colors.orange),
                const SizedBox(height: 8),
                Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87), textAlign: TextAlign.center),
                const SizedBox(height: 4),
                Text(description, style: const TextStyle(fontSize: 12, color: Colors.grey), textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCollectionButton(BuildContext context) { return GestureDetector(onTap: () { context.read<SoundManager>().playClick(context.read<GameState>()); Navigator.push(context, MaterialPageRoute(builder: (context) => const CatCollectionScreen())); }, child: Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 4, offset: const Offset(0, 2))]), child: const Icon(Icons.collections, color: Colors.orange, size: 24))); }
  Widget _buildDifficultySelector(BuildContext context) { return Consumer<GameState>(builder: (context, gameState, child) { return Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 4, offset: const Offset(0, 2))]), child: DropdownButton<Difficulty>(value: gameState.currentDifficulty, underline: const SizedBox(), icon: const Icon(Icons.keyboard_arrow_down, color: Colors.orange), items: Difficulty.values.map((difficulty) { String name = difficulty.name; return DropdownMenuItem(value: difficulty, child: Text(name[0].toUpperCase() + name.substring(1), style: const TextStyle(color: Colors.black87))); }).toList(), onChanged: (Difficulty? newDifficulty) { if (newDifficulty != null) { context.read<SoundManager>().playClick(gameState); gameState.setDifficulty(newDifficulty); } })); }); }
}