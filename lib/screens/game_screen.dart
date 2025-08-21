import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:confetti/confetti.dart';
import '../models/game_state.dart';
import '../screens/settings_screen.dart';
import '../utils/sound_manager.dart';
import '../widgets/game_menu.dart';
import '../widgets/kitty_merge_puzzle.dart';
import '../widgets/sliding_puzzle.dart';
import '../widgets/memory_game.dart';
import '../widgets/word_search_puzzle.dart';
import '../widgets/sudoku_puzzle.dart';
import '../widgets/cat_animation.dart';

class _GameScreenStateTracker {
  static bool hasShownIntroThisSession = false;
}

class GameScreen extends StatefulWidget {
  const GameScreen({Key? key}) : super(key: key);
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  final GlobalKey<SlidingPuzzleState> _slidingKey = GlobalKey();
  final GlobalKey<WordSearchPuzzleState> _wordSearchKey = GlobalKey();

  late ConfettiController _confettiController;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  bool _showingMenu = true;
  
  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
    _animationController = AnimationController(duration: const Duration(milliseconds: 300), vsync: this);
    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _animationController, curve: Curves.elasticOut));
    
    // THE FIX: Check the flag before showing the dialog.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_GameScreenStateTracker.hasShownIntroThisSession) {
        _showIntroDialog();
        // Mark it as shown so it doesn't appear again this session.
        _GameScreenStateTracker.hasShownIntroThisSession = true;
      }
      final gameState = context.read<GameState>();
      context.read<SoundManager>().playMusic(gameState);
    });
  }
  void _showIntroDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Center(child: Text('Welcome!', style: TextStyle(fontFamily: 'Luckiest Guy', fontSize: 28))),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CatAnimation(size: 80, onTap: () => context.read<SoundManager>().playMeow(context.read<GameState>())),
              const SizedBox(height: 20),
              const Text('Solve puzzles to earn treats and unlock new cats for your pet to play with!', textAlign: TextAlign.center, style: TextStyle(fontSize: 16)),
            ],
          ),
          actions: [Center(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)), padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15)), child: const Text('Let\'s Play!', style: TextStyle(fontSize: 18, color: Colors.white)), onPressed: () => Navigator.of(context).pop()))],
        );
      },
    );
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _animationController.dispose();
    super.dispose();
  }
  
  void _startGame(GameMode mode) {
    context.read<GameState>().resetScore();
    setState(() => _showingMenu = false);
    context.read<GameState>().setGameMode(mode);
    _animationController.forward();
  }

  void _showMenu() {
    setState(() => _showingMenu = true);
    _animationController.reset();
  }

  void _onPuzzleComplete() async {
    final gameState = context.read<GameState>();
    const int scoreReward = 100;
    const int tokenReward = 20;

    gameState.addScoreAndLevelUp(scoreReward);
    gameState.addFishTokens(tokenReward);
    
    _confettiController.play();
    context.read<SoundManager>().playSuccess(gameState);
    gameState.levelUp();
    
    await showDialog(
      context: context, barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('🎉 Puzzle Complete!'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CatAnimation(onTap: () => context.read<SoundManager>().playMeow(context.read<GameState>())),
              const SizedBox(height: 16),
              const Text('+100 Score!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.orange)),
              const Text('+20 Fish Tokens! 🐠', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blueAccent)),
            ],
          ),
          actions: [Center(child: TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Continue', style: TextStyle(fontSize: 16))))],
        );
      },
    );
    
    _showMenu();
  }

  void _onHintTapped() {
    final gameState = context.read<GameState>();
    if (gameState.useHint()) {
      context.read<SoundManager>().playClick(gameState);
      switch (gameState.currentMode) {
        case GameMode.sliding: _slidingKey.currentState?.showHint(); break;
        case GameMode.wordSearch: _wordSearchKey.currentState?.showHint(); break;
        default: break;
      }
    }
  }

  @override
Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (!_showingMenu) {
          _showMenu();
          return false;
        }
        return false;
      },
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter, end: Alignment.bottomCenter,
              colors: [Color(0xFFFFE082), Color(0xFFFFB74D), Color(0xFFFF9800)],
            ),
          ),
          child: Stack(
            children: [
              if (_showingMenu) _buildFloatingAnimations(),
              SafeArea(
                // THE FIX: Wrap the Column with Padding to push it down.
                child: Padding(
                  padding: const EdgeInsets.only(top: 20.0),
                  child: Column(
                    children: [
                      if (_showingMenu) _buildTopBar(context),
                      Expanded(
                        child: _showingMenu 
                          ? GameMenu(onGameSelected: _startGame) 
                          : _buildGameWidgetWithOverlay(),
                      ),
                    ],
                  ),
                ),
              ),
              Align(alignment: Alignment.topCenter, child: ConfettiWidget(confettiController: _confettiController, blastDirectionality: BlastDirectionality.explosive, colors: const [Colors.orange, Colors.yellow, Colors.pink, Colors.purple, Colors.blue])),
            ]
          ),
        ),
      ),
    );
  }

  Widget _buildFloatingAnimations() {
    void playMeowSound() { context.read<SoundManager>().playMeow(context.read<GameState>()); }
    return Stack(
      children: [
        Positioned(top: 10, left: 10, child: CatAnimation(size: 30, onTap: playMeowSound)),
        Positioned(top: 10, right:10, child: CatAnimation(size: 30, delay: 1, onTap: playMeowSound)),
        Positioned(bottom: 10, left: 20, child: CatAnimation(size: 35, delay: 2, onTap: playMeowSound)),
        Positioned(bottom: 10, right: 20, child: CatAnimation(size: 35, delay: 1.5, onTap: playMeowSound)),
      ],
    );
  }

 Widget _buildTopBar(BuildContext context) {
    void playMeowSound() { context.read<SoundManager>().playMeow(context.read<GameState>()); }
    
    // THE FIX: Using a Stack for robust alignment.
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 8.0),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // The centered title
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CatAnimation(size: 40, onTap: playMeowSound),
              const SizedBox(width: 8),
              Text('Paws and Puzzles', style: TextStyle(fontFamily: 'Luckiest Guy', fontSize: 24, color: Colors.white, letterSpacing: 1.5)),
              const SizedBox(width: 8),
              CatAnimation(size: 40, delay: 0.5, onTap: playMeowSound),
            ],
          ),
          // The settings button aligned to the right
          Align(
            alignment: Alignment.centerRight,
            child: IconButton(
              icon: const Icon(Icons.settings, color: Colors.white, size: 28),
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
              },
            ),
          ),
        ],
      ),
    );
  }
Widget _buildGameWidgetWithOverlay() {
    return Stack(
      children: [
        _buildGameWidget(),
        Positioned(top: 16, left: 16, child: BackButton(onPressed: _showMenu, color: Colors.white, style: IconButton.styleFrom(backgroundColor: Colors.black45))),
        Positioned(top: 16, right: 16, child: Consumer<GameState>(builder: (context, gameState, child) { return Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(20)), child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [Text('Score: ${gameState.score}', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)), Text('Best: ${gameState.currentHighScore}', style: const TextStyle(color: Colors.white70, fontSize: 14))])); })),
        
        // THE FIX: We only call the single, correct hint button builder here.
        _buildHintButton(),
      ],
    );
  }
  Widget _buildHintButton() {
    final hintableGames = [GameMode.sliding, GameMode.wordSearch];
    final showHintButton = hintableGames.contains(context.watch<GameState>().currentMode);
    if (!showHintButton) return const SizedBox.shrink();
    
    return Positioned(
      bottom: 16,
      left: 16,
      child: Consumer<GameState>(
        builder: (context, gameState, child) {
          return ElevatedButton(
            onPressed: gameState.hintCount > 0 ? _onHintTapped : null,
            style: ElevatedButton.styleFrom(
              shape: const CircleBorder(), // Makes the button round
              padding: const EdgeInsets.all(12), // Padding around the icon and text
              backgroundColor: Colors.purple.shade300,
              foregroundColor: Colors.white,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.lightbulb_outline, size: 24),
                const SizedBox(width: 4),
                Text(
                  '${gameState.hintCount}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildGameWidget() {
    final gameMode = context.watch<GameState>().currentMode;
    switch (gameMode) {
      case GameMode.kittyMerge: return KittyMergePuzzle(onComplete: _onPuzzleComplete);
      case GameMode.sliding: return SlidingPuzzle(key: _slidingKey, onComplete: _onPuzzleComplete);
      case GameMode.wordSearch: return WordSearchPuzzle(key: _wordSearchKey, onComplete: _onPuzzleComplete);
      case GameMode.memory: return MemoryGame(onComplete: _onPuzzleComplete, isTimed: false);
      case GameMode.match: return MemoryGame(onComplete: _onPuzzleComplete, onTimeUp: _showMenu, isTimed: true);
      case GameMode.felineSudoku: return SudokuPuzzle(onComplete: _onPuzzleComplete);
    }
  }
}