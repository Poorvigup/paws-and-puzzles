// lib/main.dart
// MODIFIED

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/game_screen.dart'; // Import GameScreen
import 'models/game_state.dart';
import 'utils/sound_manager.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(MyApp(prefs: prefs));
}

class MyApp extends StatelessWidget {
  final SharedPreferences prefs;
  
  const MyApp({Key? key, required this.prefs}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => GameState(prefs)),
        ProxyProvider<GameState, SoundManager>(
          create: (_) => SoundManager(),
          update: (context, gameState, soundManager) {
            if (soundManager == null) return SoundManager();
            if (gameState.musicEnabled) {
              soundManager.playMusic(gameState);
            } else {
              soundManager.stopMusic();
            }
            return soundManager;
          },
          dispose: (_, soundManager) => soundManager.dispose(),
        ),
      ],
      child: MaterialApp(
        title: 'Paws and Puzzles',
        theme: ThemeData(primarySwatch: Colors.orange),
        // THE CHANGE: The home is now GameScreen
        home: const GameScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}