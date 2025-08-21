// lib/widgets/memory_game.dart
// MODIFIED

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import 'dart:math';
import '../models/game_state.dart';
import '../utils/sound_manager.dart';

class MemoryGame extends StatefulWidget {
  final VoidCallback onComplete;
  final VoidCallback? onTimeUp;
  final bool isTimed;

  const MemoryGame({
    Key? key, required this.onComplete, this.onTimeUp, this.isTimed = false,
  }) : super(key: key);

  @override
  State<MemoryGame> createState() => _MemoryGameState();
}

class _MemoryGameState extends State<MemoryGame> with TickerProviderStateMixin {
  List<MemoryCard> cards = [];
  List<int> flippedIndices = [];
  List<int> matchedIndices = [];
  int pairs = 6;
  int attempts = 0;
  bool canFlip = true;
  late AnimationController _flipController;
  late Animation<double> _flipAnimation;
  Timer? _timer;
  int _secondsRemaining = 45;

  final List<String> _gameIcons = [
    'assets/icons/paw.png', 'assets/icons/fishbone.png',
    'assets/icons/yarn.png', 'assets/icons/mouse.png',
    'assets/icons/milk.png', 'assets/icons/collar.png'
  ];

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(duration: const Duration(milliseconds: 600), vsync: this);
    _flipAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _flipController, curve: Curves.easeInOut));
    _initializeGame();
  }

  @override
  void dispose() {
    _flipController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void _initializeGame() {
    _timer?.cancel();
    final gameState = context.read<GameState>();
    
    switch (gameState.currentDifficulty) {
      case Difficulty.easy: pairs = 4; _secondsRemaining = 30; break;
      case Difficulty.medium: pairs = 5; _secondsRemaining = 45; break;
      case Difficulty.hard: pairs = 6; _secondsRemaining = 60; break;
    }
    
    cards = _generateCards();
    flippedIndices = [];
    matchedIndices = [];
    attempts = 0;
    canFlip = true;
    if (widget.isTimed) _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() => _secondsRemaining--);
      } else {
        _timer?.cancel();
        _showGameOverDialog();
      }
    });
  }
  
  void _showGameOverDialog() {
    context.read<SoundManager>().playTimeUp(context.read<GameState>());
    showDialog(
      context: context, barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text("⏰ Time's Up!"),
        content: const Text("You ran out of time. Try again!"),
        actions: [TextButton(onPressed: () { Navigator.of(context).pop(); widget.onTimeUp?.call(); }, child: const Text("Back to Menu"))],
      ),
    );
  }

  List<MemoryCard> _generateCards() {
    List<MemoryCard> cardList = [];
    List<String> availableIcons = List.from(_gameIcons)..shuffle();
    List<String> chosenIcons = availableIcons.take(pairs).toList();
    
    for (var iconPath in chosenIcons) {
      cardList.add(MemoryCard(id: cardList.length, imagePath: iconPath));
      cardList.add(MemoryCard(id: cardList.length, imagePath: iconPath));
    }
    
    cardList.shuffle();
    return cardList;
  }

  void _flipCard(int index) {
    if (!canFlip || flippedIndices.contains(index) || matchedIndices.contains(index)) return;
    context.read<SoundManager>().playFlip(context.read<GameState>());
    setState(() => flippedIndices.add(index));
    if (flippedIndices.length == 2) {
      canFlip = false;
      attempts++;
      Future.delayed(const Duration(milliseconds: 1000), _checkMatch);
    }
  }

  void _checkMatch() {
    if (flippedIndices.length == 2) {
      int first = flippedIndices[0];
      int second = flippedIndices[1];
      if (cards[first].imagePath == cards[second].imagePath) {
        context.read<SoundManager>().playMatch(context.read<GameState>());
        setState(() {
          matchedIndices.addAll(flippedIndices);
          flippedIndices.clear();
          canFlip = true;
        });
        if (matchedIndices.length == cards.length) {
          _timer?.cancel();
          Future.delayed(const Duration(milliseconds: 500), widget.onComplete);
        }
      } else {
        setState(() {
          flippedIndices.clear();
          canFlip = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    int crossAxisCount;
    if (pairs <= 4) crossAxisCount = 2;
    else if (pairs <= 6) crossAxisCount = 3;
    else crossAxisCount = 4;
    
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Text(widget.isTimed ? 'Quick Match' : 'Memory Game', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8.0,
            runSpacing: 8.0,
            alignment: WrapAlignment.center,
            children: [
              _buildStatBox('Attempts: $attempts', Colors.orange),
              _buildStatBox('Pairs: ${matchedIndices.length ~/ 2}/$pairs', Colors.green),
              if (widget.isTimed)
                _buildStatBox('Time: $_secondsRemaining', Colors.red, isTimer: true),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: Container(
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.9), borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 5))]),
              child: Padding(padding: const EdgeInsets.all(16), child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: crossAxisCount, crossAxisSpacing: 8, mainAxisSpacing: 8),
                itemCount: cards.length,
                itemBuilder: (context, index) => _buildCard(index),
              )),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => setState(_initializeGame),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.orange, padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25))),
            child: const Text('New Game', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildStatBox(String text, Color color, {bool isTimer = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.9), borderRadius: BorderRadius.circular(20)),
      child: Text(text, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isTimer && _secondsRemaining <= 10 ? Colors.red.shade800 : color)),
    );
  }

  Widget _buildCard(int index) {
    bool isFlipped = flippedIndices.contains(index) || matchedIndices.contains(index);
    bool isMatched = matchedIndices.contains(index);
    return GestureDetector(
      onTap: () => _flipCard(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: isMatched ? Colors.green.shade600 : Colors.orange.shade600, width: 2), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4, offset: const Offset(0, 2))]),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: isFlipped
            ? Padding(
                padding: const EdgeInsets.all(8.0),
                child: Image.asset(cards[index].imagePath, fit: BoxFit.contain),
              )
            : Container(
                decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Colors.orange.shade300, Colors.orange.shade500])),
                child: const Center(child: Icon(Icons.pets, size: 32, color: Colors.white)),
              ),
        ),
      ),
    );
  }
}

class MemoryCard {
  final int id;
  final String imagePath;
  MemoryCard({required this.id, required this.imagePath});
}