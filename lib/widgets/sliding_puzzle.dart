// lib/widgets/sliding_puzzle.dart
// MODIFIED

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:math' as math;
import '../models/game_state.dart';
import '../utils/sound_manager.dart';

class SlidingPuzzle extends StatefulWidget {
  final VoidCallback onComplete;
  const SlidingPuzzle({Key? key, required this.onComplete}) : super(key: key);

  @override
  // MODIFIED: State class is now public
  SlidingPuzzleState createState() => SlidingPuzzleState();
}

class SlidingPuzzleState extends State<SlidingPuzzle> with TickerProviderStateMixin {
  List<List<int>> grid = [];
  int gridSize = 3;
  int emptyRow = 0;
  int emptyCol = 0;
  int moves = 0;
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;
  bool isAnimating = false;
  String currentCatImage = '';

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(duration: const Duration(milliseconds: 200), vsync: this);
    _slideAnimation = Tween<Offset>(begin: Offset.zero, end: Offset.zero).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeInOut));
    _initializePuzzle();
  }
  
  // NEW: Hint method
  void showHint() {
    final validMoves = _getValidMoves();
    for (var move in validMoves) {
      int row = move['row']!;
      int col = move['col']!;
      int tileValue = grid[row][col];
      
      if (tileValue != (row * gridSize + col + 1)) {
        _moveTile(row, col);
        return;
      }
    }
    
    if (validMoves.isNotEmpty) {
      _moveTile(validMoves.first['row']!, validMoves.first['col']!);
    }
  }

  @override
  void dispose() {
    _slideController.dispose();
    super.dispose();
  }

 void _initializePuzzle() {
    final gameState = context.read<GameState>();
    gridSize = gameState.getPuzzleSize();
    
    // THE FIX: Changed from getCurrentCatImage to getRandomSlidingPuzzleImage
    currentCatImage = gameState.getRandomUnlockedCatImage();    
    emptyRow = gridSize - 1;
    emptyCol = gridSize - 1;
    
    grid = List.generate(gridSize, (i) => List.generate(gridSize, (j) => i * gridSize + j + 1));
    grid[emptyRow][emptyCol] = 0;
    
    Future.delayed(Duration.zero, () {
      _shufflePuzzle();
      setState(() {
        moves = 0;
      });
    });
  }
  void _shufflePuzzle() {
    final random = math.Random();
    for (int i = 0; i < 150; i++) {
      List<Map<String, int>> validMoves = _getValidMoves();
      if (validMoves.isNotEmpty) {
        var move = validMoves[random.nextInt(validMoves.length)];
        _moveTile(move['row']!, move['col']!, animate: false);
      }
    }
  }

  List<Map<String, int>> _getValidMoves() {
    List<Map<String, int>> validMoves = [];
    if (emptyRow > 0) validMoves.add({'row': emptyRow - 1, 'col': emptyCol});
    if (emptyRow < gridSize - 1) validMoves.add({'row': emptyRow + 1, 'col': emptyCol});
    if (emptyCol > 0) validMoves.add({'row': emptyRow, 'col': emptyCol - 1});
    if (emptyCol < gridSize - 1) validMoves.add({'row': emptyRow, 'col': emptyCol + 1});
    return validMoves;
  }

  void _moveTile(int row, int col, {bool animate = true}) {
    if ((row == emptyRow && (col == emptyCol - 1 || col == emptyCol + 1)) || (col == emptyCol && (row == emptyRow - 1 || row == emptyRow + 1))) {
      if (animate) {
        context.read<SoundManager>().playMove(context.read<GameState>());
      }
      setState(() {
        grid[emptyRow][emptyCol] = grid[row][col];
        grid[row][col] = 0;
        emptyRow = row;
        emptyCol = col;
        if (animate) moves++;
      });
      if (animate && mounted) _animateSlide();
      if (animate && _isPuzzleSolved()) {
        Future.delayed(const Duration(milliseconds: 300), widget.onComplete);
      }
    }
  }

  void _animateSlide() {
    if (!isAnimating) {
      isAnimating = true;
      _slideController.forward().then((_) {
        _slideController.reset();
        isAnimating = false;
      });
    }
  }

  bool _isPuzzleSolved() {
    for (int i = 0; i < gridSize; i++) {
      for (int j = 0; j < gridSize; j++) {
        if (i == gridSize - 1 && j == gridSize - 1) {
          if (grid[i][j] != 0) return false;
        } else {
          if (grid[i][j] != i * gridSize + j + 1) return false;
        }
      }
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const Text('Sliding Puzzle', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Container(height: 60, width: 60, decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.white, width: 2)), child: ClipRRect(borderRadius: BorderRadius.circular(6), child: Image.asset(currentCatImage, fit: BoxFit.cover))),
              Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), decoration: BoxDecoration(color: Colors.white.withOpacity(0.9), borderRadius: BorderRadius.circular(20)), child: Text('Moves: $moves', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.orange))),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: Container(
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.9), borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 5))]),
              child: Padding(padding: const EdgeInsets.all(16), child: AspectRatio(aspectRatio: 1, child: _buildGrid())),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(onPressed: () { context.read<SoundManager>().playClick(context.read<GameState>()); _initializePuzzle(); }, style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.orange, padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25))), child: const Text('New Puzzle', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }

  Widget _buildGrid() {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: gridSize, crossAxisSpacing: 4, mainAxisSpacing: 4),
      itemCount: gridSize * gridSize,
      itemBuilder: (context, index) {
        int row = index ~/ gridSize;
        int col = index % gridSize;
        int value = grid[row][col];
        if (value == 0) return Container(decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: Colors.grey.shade200));
        return GestureDetector(
          onTap: () => _moveTile(row, col),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.orange.shade400, width: 2), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4, offset: const Offset(0, 2))]),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _buildImageTile(value - 1),
                  Positioned(top: 4, left: 4, child: Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: Colors.black.withOpacity(0.6), borderRadius: BorderRadius.circular(4)), child: Text('$value', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)))),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildImageTile(int pieceIndex) {
    int correctRow = pieceIndex ~/ gridSize;
    int correctCol = pieceIndex % gridSize;
    double alignmentX = (correctCol / (gridSize - 1)) * 2 - 1;
    double alignmentY = (correctRow / (gridSize - 1)) * 2 - 1;
    return FittedBox(fit: BoxFit.cover, alignment: Alignment(alignmentX, alignmentY), child: Image.asset(currentCatImage));
  }
}