import 'package:flutter/material.dart';
import 'package:paws_and_puzzles/screens/settings_screen.dart';
import 'package:paws_and_puzzles/widgets/app_background.dart';
import 'package:provider/provider.dart';
import 'package:rive/rive.dart' hide LinearGradient;
import 'dart:async';
import 'dart:math';
import '../models/game_state.dart';
import 'game_screen.dart';
import '../utils/sound_manager.dart';
import '../widgets/cat_animation.dart';
import 'pet_store_screen.dart';

class PetHomeScreen extends StatefulWidget {
  const PetHomeScreen({Key? key}) : super(key: key);

  @override
  _PetHomeScreenState createState() => _PetHomeScreenState();
}

class _PetHomeScreenState extends State<PetHomeScreen> {
  StateMachineController? _riveController;
  SMIInput<bool>? _isHappyInput;
  SMIInput<bool>? _isSadInput;
  SMITrigger? _tapTrigger;

  bool _showYummyMessage = false;
   Key? _riveKey;

  @override
void initState() {
    super.initState();
    _riveKey = UniqueKey();
    context.read<GameState>().updatePetHappiness();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Intro dialog logic removed as requested
    });
  }

  void _triggerYummyMessage() {
    setState(() {
      _showYummyMessage = true;
    });
    Timer(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _showYummyMessage = false;
        });
      }
    });
  }

  void _showIntroDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Center(
            child: Text('Welcome!',
                style: TextStyle(fontFamily: 'Luckiest Guy', fontSize: 28)),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CatAnimation(
                  size: 80,
                  onTap: () => context
                      .read<SoundManager>()
                      .playMeow(context.read<GameState>())),
              const SizedBox(height: 20),
              const Text(
                'Your pet is waiting! Solve puzzles to earn treats and unlock new friends.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
            ],
          ),
          actions: [
            Center(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                ),
                child: const Text('Let\'s Play!',
                    style: TextStyle(fontSize: 18, color: Colors.white)),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        );
      },
    );
  }

  void _onRiveInit(Artboard artboard) {
    _riveController =
        StateMachineController.fromArtboard(artboard, 'State Machine 1');
    if (_riveController != null) {
      artboard.addController(_riveController!);
      _isHappyInput = _riveController!.findInput<bool>('isHappy');
      _isSadInput = _riveController!.findInput<bool>('isSad');
      _tapTrigger = _riveController!.findInput<bool>('tap') as SMITrigger?;
      final gameState = context.read<GameState>();
      _isHappyInput?.value = gameState.isPetHappy;
      _isSadInput?.value = gameState.isPetSad;
    }
  }
  void _onRiveStateChange(String stateMachineName, String stateName) {
    // You can add logic here to react to animation changes if needed
  }

  void _updateRiveState(GameState gameState) {
    if (_riveController != null) {
      _isHappyInput?.value = gameState.isPetHappy;
      _isSadInput?.value = gameState.isPetSad;
    }
  }

  @override
  Widget build(BuildContext context) {
    final gameState = context.watch<GameState>();
    _updateRiveState(gameState);
    if (_riveKey.toString() != gameState.activePet) {
      _riveKey = Key(gameState.activePet);
    }

    // final int currentHour = DateTime.now().hour;
    final int currentHour = 14;
    final bool isNight = currentHour >= 20 || currentHour < 6;

    final Color petBackgroundColor =
        isNight ? const Color(0xFF003566) : Color.fromARGB(255, 249, 186, 78);

    return AppBackground(
      isNight: isNight,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
body: SafeArea(
          // THE FIX: Wrap the main Column in a Stack.
          child: Stack(
            children: [
              // Layer 1: The floating cats are now in the background.
              _buildFloatingAnimations(),
              // Layer 2: The main UI content.
Column(
                children: [
                  const Spacer(flex: 2), // More space at the top
                  _buildStatusBubble(gameState),
                  _buildPetAnimation(petBackgroundColor),
                  const Spacer(flex: 1), // Less space between pet and buttons
                  _buildInteractionButtons(gameState),
                  const Spacer(flex: 2), // More space at the bottom
                ],
              ),
        ],
          ),
        ),     
         ),
    );
  }

Widget _buildFloatingAnimations() {
    void playMeowSound() { context.read<SoundManager>().playMeow(context.read<GameState>()); }
    return Stack(
      children: [
        Positioned(top: 20, left: 25, child: CatAnimation(size: 30, onTap: playMeowSound)),
        Positioned(top: 30, right: 30, child: CatAnimation(size: 25, delay: 1, onTap: playMeowSound)),
        Positioned(bottom: 30, left: 40, child: CatAnimation(size: 35, delay: 2, onTap: playMeowSound)),
        Positioned(bottom: 20, right: 50, child: CatAnimation(size: 28, delay: 1.5, onTap: playMeowSound)),
      ],
    );
  }

  Widget _buildStarryNight(bool isNight) {
    if (!isNight) return const SizedBox.shrink();

    return Stack(
      children: List.generate(50, (index) {
        final random = Random();
        return Positioned(
          left: random.nextDouble() * MediaQuery.of(context).size.width,
          top: random.nextDouble() * MediaQuery.of(context).size.height,
          child: CircleAvatar(
            radius: random.nextDouble() * 1.5,
            backgroundColor: Colors.white.withOpacity(random.nextDouble()),
          ),
        );
      }),
    );
  }

  Widget _buildStatusBubble(GameState gameState) {
    String message;
    IconData icon;
    if (_showYummyMessage) {
      message = "Yummy! Thank you!";
      icon = Icons.favorite;
    } else if (gameState.isPetHappy) {
      message = "Feeling Pawsome! ✨";
      icon = Icons.sentiment_very_satisfied_rounded;
    } else if (gameState.isPetSad) {
      message = "A little hungry... 😿";
      icon = Icons.sentiment_dissatisfied_rounded;
    } else {
      message = "Ready to play!";
      icon = Icons.sentiment_satisfied_alt_rounded;
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 6,
                offset: const Offset(0, 3))
          ]),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: Colors.orange.shade800, size: 20),
        const SizedBox(width: 8),
        Text(message,
            style: TextStyle(
                fontFamily: 'Fredoka',
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Colors.orange.shade900)),
      ]),
    );
  }

  Widget _buildTopBar(GameState gameState) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildInfoChip(
              Icons.stars_rounded, 'Level ${gameState.currentLevel}'),
          Row(
            children: [
              _buildInfoChip(Icons.emoji_events_rounded,
                  'Best: ${gameState.overallBestScore}'),
              // NEW: Settings Button
              IconButton(
                icon: const Icon(Icons.settings, color: Colors.white, size: 28),
                onPressed: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const SettingsScreen()));
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPetAnimation(Color backgroundColor) {
     final gameState = context.read<GameState>();
    // THE CHANGE: The Rive path is now dynamic
    final String riveAssetPath = gameState.getPetRivePath(gameState.activePet);
    return Container(
      height: MediaQuery.of(context).size.width * 1.0,
      width: MediaQuery.of(context).size.width * 1.0,
      decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(0),
          border: Border.all(color: Colors.white.withOpacity(0.5), width: 2),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 10,
                offset: Offset(0, 5))
          ]),
      child: GestureDetector(
        onTap: () {
          _tapTrigger?.fire();
          context.read<SoundManager>().playMeow(context.read<GameState>());
        },
        child: RiveAnimation.asset(
          riveAssetPath,
          key: _riveKey, // Use the key here
          onInit: _onRiveInit,
          fit: BoxFit.contain,
        ),
      ),
    );
  }

Widget _buildInteractionButtons(GameState gameState) {
    return Column(
      children: [
        // THE FIX: The Row is replaced with a Wrap to prevent overflow.
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 12.0, // Space between buttons
            runSpacing: 12.0, // Space if they wrap to a new line
            children: [
              _buildActionButton(icon: Icons.restaurant_menu_rounded, label: 'Feed (${gameState.fishTokens})', onPressed: () { context.read<SoundManager>().playClick(gameState); if (gameState.fishTokens >= 10) _triggerYummyMessage(); gameState.feedPet(); }),
              _buildActionButton(icon: Icons.gamepad_rounded, label: 'Puzzles', onPressed: () { Navigator.push(context, MaterialPageRoute(builder: (_) => const GameScreen())); }),
              _buildActionButton(icon: Icons.store_rounded, label: 'Pets', onPressed: () { Navigator.push(context, MaterialPageRoute(builder: (_) => const PetStoreScreen())); }),
            ],
          ),
        ),        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40.0),
          child: Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: gameState.petHappiness,
                  backgroundColor: Colors.black26,
                  color: gameState.isPetHappy
                      ? Colors.green
                      : (gameState.isPetSad ? Colors.red : Colors.yellow),
                  minHeight: 12,
                ),
              ),
              const SizedBox(height: 4),
              const Text("Happiness",
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.2),
          borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(width: 8),
          Text(label,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildActionButton(
      {required IconData icon,
      required String label,
      required VoidCallback onPressed}) {
    return ElevatedButton.icon(
      icon: Icon(icon),
      label: Text(label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: Colors.orange.shade800,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
