// lib/screens/avatar_selection_screen.dart
// NEW FILE

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/game_state.dart';
import '../widgets/app_background.dart';

class AvatarSelectionScreen extends StatelessWidget {
  const AvatarSelectionScreen({Key? key}) : super(key: key);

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
          title: Text('Choose Your Avatar', style: TextStyle(fontFamily: 'Luckiest Guy', letterSpacing: 1.5, color: Colors.white)),
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3, // 3 avatars per row
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          itemCount: gameState.availableAvatars.length,
          itemBuilder: (context, index) {
            final catName = gameState.availableAvatars[index];
            final isSelected = gameState.playerAvatar == catName;

            return GestureDetector(
              onTap: () {
                context.read<GameState>().setPlayerAvatar(catName);
                // Go back to the profile screen after selecting
                Navigator.of(context).pop();
              },
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.8),
                  border: isSelected ? Border.all(color: Colors.green, width: 4) : null,
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 6, offset: const Offset(0,3))
                  ]
                ),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ClipOval(
                    child: Image.asset(gameState.getCatAvatar(catName)),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}