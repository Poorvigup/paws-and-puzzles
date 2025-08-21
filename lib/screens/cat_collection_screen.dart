// lib/screens/cat_collection_screen.dart
// MODIFIED

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:confetti/confetti.dart';
import '../models/game_state.dart';
import '../utils/sound_manager.dart';
import '../widgets/app_background.dart';

class CatCollectionScreen extends StatefulWidget {
  const CatCollectionScreen({Key? key}) : super(key: key);

  @override
  _CatCollectionScreenState createState() => _CatCollectionScreenState();
}

class _CatCollectionScreenState extends State<CatCollectionScreen> {
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  void _showCatPreviewDialog(BuildContext context, GameState gameState, String catName) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          contentPadding: const EdgeInsets.all(8.0),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                // THE CHANGE IS HERE: Use Image.asset with the getCatGif method
                child: Image.asset(gameState.getCatGif(catName)),
              ),
              const SizedBox(height: 12),
              Text(
                gameState.catDisplayNames[catName] ?? catName,
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.orange.shade800,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _handleAdoption(BuildContext context, GameState gameState, String catName) {
    if (gameState.adoptCat(catName)) {
      context.read<SoundManager>().playUnlock(gameState);
      _confettiController.play();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('You adopted ${gameState.catDisplayNames[catName]}!'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      context.read<SoundManager>().playTimeUp(gameState);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Not enough Fish Tokens! 🐠'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              title: Text('Cat Adoption Center', style: TextStyle(fontFamily: 'Luckiest Guy', letterSpacing: 1.5)),
              backgroundColor: Colors.transparent,
              elevation: 0,
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 16.0),
                  child: Center(
                    child: Chip(
                      avatar: const Icon(Icons.catching_pokemon, color: Colors.white),
                      label: Consumer<GameState>(
                        builder: (context, gs, child) => Text(
                          '${gs.fishTokens}',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                      backgroundColor: Colors.black.withOpacity(0.3),
                    ),
                  ),
                ),
              ],
            ),
            body: Consumer<GameState>(
              builder: (context, gameState, child) {
                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, crossAxisSpacing: 16, mainAxisSpacing: 16, childAspectRatio: 0.75,
                  ),
                  itemCount: gameState.availableCats.length,
                  itemBuilder: (context, index) {
                    String catName = gameState.availableCats[index];
                    return _buildCatCard(context, gameState, catName);
                  },
                );
              },
            ),
          ),
          ConfettiWidget(
            confettiController: _confettiController,
            blastDirectionality: BlastDirectionality.explosive,
          ),
        ],
      ),
    );
  }

  Widget _buildCatCard(BuildContext context, GameState gameState, String catName) {
    bool isUnlocked = gameState.unlockedCats.contains(catName);
    String imagePath = gameState.getCatPortrait(catName);
    String displayName = gameState.catDisplayNames[catName] ?? catName;
    int price = gameState.catPrices[catName] ?? 999;
    bool canAfford = gameState.fishTokens >= price;

    return GestureDetector(
      onTap: isUnlocked ? () {
        context.read<SoundManager>().playClick(gameState);
        _showCatPreviewDialog(context, gameState, catName);
      } : null,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: isUnlocked ? Border.all(color: Colors.orange.shade300, width: 3) : null,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 4))],
        ),
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(imagePath, fit: BoxFit.cover),
                      if (!isUnlocked)
                        Container(
                          decoration: BoxDecoration(color: Colors.black.withOpacity(0.5), borderRadius: BorderRadius.circular(12)),
                          child: const Icon(Icons.lock, color: Colors.white, size: 50),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
              child: Text(displayName, style: TextStyle(fontFamily: 'Fredoka', fontSize: 16, fontWeight: FontWeight.bold, color: Colors.orange.shade800), textAlign: TextAlign.center),
            ),
            isUnlocked
              ? const Chip(label: Text('Adopted!'), backgroundColor: Colors.green)
              : ElevatedButton.icon(
                  icon: const Icon(Icons.catching_pokemon, size: 18),
                  label: Text('$price'),
                  onPressed: canAfford ? () => _handleAdoption(context, gameState, catName) : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: canAfford ? Colors.orange : Colors.grey,
                    shape: const StadiumBorder(),
                  ),
                ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}