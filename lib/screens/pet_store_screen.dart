// lib/screens/pet_store_screen.dart
// NEW FILE

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/game_state.dart';
import '../widgets/app_background.dart';
import '../utils/sound_manager.dart';

class PetStoreScreen extends StatelessWidget {
  const PetStoreScreen({Key? key}) : super(key: key);

  void _handlePurchase(BuildContext context, GameState gameState, String petName) {
    if (gameState.adoptPet(petName)) {
      context.read<SoundManager>().playUnlock(gameState);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('You adopted a new pet!'), backgroundColor: Colors.green),
      );
    } else {
      context.read<SoundManager>().playTimeUp(gameState);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: const Text('Not enough Fish Tokens! 🐠'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final gameState = context.watch<GameState>();
    final isNight = DateTime.now().hour >= 20 || DateTime.now().hour < 6;

    return AppBackground(
      isNight: isNight,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text('Pet Store', style: TextStyle(fontFamily: 'Luckiest Guy', letterSpacing: 1.5, color: Colors.white)),
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, crossAxisSpacing: 16, mainAxisSpacing: 16, childAspectRatio: 0.75,
          ),
          itemCount: gameState.availablePets.length,
          itemBuilder: (context, index) {
            final petName = gameState.availablePets[index];
            final isUnlocked = gameState.unlockedPets.contains(petName);
            final isSelected = gameState.activePet == petName;
            final price = gameState.petPrices[petName] ?? 0;
            final canAfford = gameState.fishTokens >= price;

            return Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 4,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(gameState.getStorePreview(petName), fit: BoxFit.cover), // Show the avatar as a preview
                      ),
                    ),
                  ),
                  Text(gameState.petDisplayNames[petName] ?? petName, style: TextStyle(fontWeight: FontWeight.bold)),
                  
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: isUnlocked
                      ? ElevatedButton.icon(
                          onPressed: isSelected ? null : () => gameState.setActivePet(petName),
                          icon: Icon(isSelected ? Icons.check_circle : Icons.pets),
                          label: Text(isSelected ? 'Active' : 'Select'),
                          style: ElevatedButton.styleFrom(backgroundColor: isSelected ? Colors.green : Colors.blueAccent),
                        )
                      : ElevatedButton.icon(
                          onPressed: canAfford ? () => _handlePurchase(context, gameState, petName) : null,
                          icon: Icon(Icons.catching_pokemon),
                          label: Text('$price'),
                          style: ElevatedButton.styleFrom(backgroundColor: canAfford ? Colors.orange : Colors.grey),
                        ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}