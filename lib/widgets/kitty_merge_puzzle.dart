// lib/widgets/kitty_merge_puzzle.dart
// MODIFIED

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:math';
import '../models/game_state.dart';
import '../utils/sound_manager.dart';

class KittyMergePuzzle extends StatefulWidget {
  final VoidCallback onComplete;
  const KittyMergePuzzle({Key? key, required this.onComplete})
      : super(key: key);

  @override
  _KittyMergePuzzleState createState() => _KittyMergePuzzleState();
}

class _KittyMergePuzzleState extends State<KittyMergePuzzle> {
  final int gridSize = 4;
  List<List<int>> _grid = [];
  int _score = 0;
  bool _isWinningTileCreated = false;

  final List<String> _icons = [
    'assets/icons/paw.png',
    'assets/icons/fishbone.png',
    'assets/icons/yarn.png',
    'assets/icons/mouse.png',
    'assets/icons/milk.png',
    'assets/icons/collar.png',
    'assets/avatars/white_kitten.png'
  ];

  @override
  void initState() {
    super.initState();
    _initializeGame();
  }

  void _initializeGame() {
    setState(() {
      _grid = List.generate(gridSize, (_) => List.filled(gridSize, 0));
      _score = 0;
      _isWinningTileCreated = false;
      _addNewTile();
      _addNewTile();
    });
  }

  // Returns true if a tile was added, false if the board is full
  bool _addNewTile() {
    List<Point<int>> emptyCells = [];
    for (int r = 0; r < gridSize; r++) {
      for (int c = 0; c < gridSize; c++) {
        if (_grid[r][c] == 0) {
          emptyCells.add(Point(r, c));
        }
      }
    }
    if (emptyCells.isNotEmpty) {
      final random = Random();
      final index = random.nextInt(emptyCells.length);
      final point = emptyCells[index];
      _grid[point.x][point.y] = 1;
      return true;
    }
    return false; // Board is full
  }

  // NEW: A method to check if the game is over
  bool _isGameOver() {
    for (var row in _grid) {
      if (row.contains(0)) return false;
    }
    for (int r = 0; r < gridSize; r++) {
      for (int c = 0; c < gridSize - 1; c++) {
        if (_grid[r][c] == _grid[r][c + 1]) return false;
      }
    }
    for (int c = 0; c < gridSize; c++) {
      for (int r = 0; r < gridSize - 1; r++) {
        if (_grid[r][c] == _grid[r + 1][c]) return false;
      }
    }
    return true;
  }

  // NEW: A dialog to show the Game Over message
  void _showGameOverDialog() {
    context.read<SoundManager>().playTimeUp(context.read<GameState>());
    // Update the high score before showing the dialog
    context.read<GameState>().addScoreAndLevelUp(_score);

    showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              title: const Text('😿 Game Over!', textAlign: TextAlign.center),
              content: Text(
                  'No more moves available.\nYour final score was: $_score',
                  textAlign: TextAlign.center),
              actions: [
                Center(
                  child: ElevatedButton(
                    child: const Text('Try Again'),
                    onPressed: () {
                      Navigator.of(context).pop();
                      _initializeGame();
                    },
                  ),
                ),
              ],
            ));
  }

  void _handleSwipe(DragEndDetails details) {
    if (_isWinningTileCreated) return;
    final velocity = details.velocity.pixelsPerSecond;
    const double minSwipeVelocity = 50;
    bool moved = false;

    if (velocity.dx.abs() > velocity.dy.abs()) {
      if (velocity.dx.abs() < minSwipeVelocity) return;
      if (velocity.dx > 0)
        moved = _moveRight();
      else
        moved = _moveLeft();
    } else {
      if (velocity.dy.abs() < minSwipeVelocity) return;
      if (velocity.dy > 0)
        moved = _moveDown();
      else
        moved = _moveUp();
    }

    if (moved) {
      // THE FIX: We use a post-frame callback to check for game over.
      setState(() {
        _addNewTile();
      });

      Future.delayed(Duration.zero, () {
        if (mounted && _isGameOver()) {
          _showGameOverDialog();
        }
      });

      context.read<SoundManager>().playMove(context.read<GameState>());
    }

for(var row in _grid) {
      if (row.contains(_icons.length)) {
        setState(() {
          _isWinningTileCreated = true;
        });
        // Wait for the animation to play before showing the dialog
        Future.delayed(const Duration(seconds: 2), () {
          context.read<GameState>().addScoreAndLevelUp(_score);
          widget.onComplete();
        });
      }
    }
  }

  bool _move(List<int> row) {
    bool moved = false;
    List<int> compactedRow = row.where((val) => val != 0).toList();
    List<int> newRow = List.filled(gridSize, 0);
    for (int i = 0; i < compactedRow.length - 1; i++) {
      if (compactedRow[i] != 0 &&
          compactedRow[i] == compactedRow[i + 1] &&
          compactedRow[i] < _icons.length) {
        compactedRow[i]++;
        _score += (1 << compactedRow[i]);
        compactedRow[i + 1] = 0;
        moved = true;
      }
    }
    compactedRow = compactedRow.where((val) => val != 0).toList();
    for (int i = 0; i < compactedRow.length; i++) {
      newRow[i] = compactedRow[i];
    }
    for (int i = 0; i < gridSize; i++) {
      if (row[i] != newRow[i]) moved = true;
      row[i] = newRow[i];
    }
    return moved;
  }

  bool _moveUp() {
    bool moved = false;
    for (int c = 0; c < gridSize; c++) {
      List<int> col = List.generate(gridSize, (r) => _grid[r][c]);
      if (_move(col)) moved = true;
      for (int r = 0; r < gridSize; r++) _grid[r][c] = col[r];
    }
    return moved;
  }

  bool _moveDown() {
    bool moved = false;
    for (int c = 0; c < gridSize; c++) {
      List<int> col =
          List.generate(gridSize, (r) => _grid[r][c]).reversed.toList();
      if (_move(col)) moved = true;
      col = col.reversed.toList();
      for (int r = 0; r < gridSize; r++) _grid[r][c] = col[r];
    }
    return moved;
  }

  bool _moveLeft() {
    bool moved = false;
    for (int r = 0; r < gridSize; r++) {
      if (_move(_grid[r])) moved = true;
    }
    return moved;
  }

  bool _moveRight() {
    bool moved = false;
    for (int r = 0; r < gridSize; r++) {
      List<int> reversedRow = _grid[r].reversed.toList();
      if (_move(reversedRow)) moved = true;
      _grid[r] = reversedRow.reversed.toList();
    }
    return moved;
  }

  @override
Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        children: [
          const Text('Kitty Merge', style: TextStyle(fontFamily: 'Luckiest Guy', fontSize: 34, color: Colors.white, letterSpacing: 1.5)),
          const SizedBox(height: 10),
          Text("Score: $_score", style: const TextStyle(fontSize: 20, color: Colors.white, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          // THE CHANGE: Use a ternary operator to switch between the game grid and the win screen
          _isWinningTileCreated
            ? _buildWinScreen()
            : _buildGameGrid(),
        ],
      ),
    );
  }

  // NEW: A widget to build the main game grid
  Widget _buildGameGrid() {
    return GestureDetector(
      onVerticalDragEnd: _handleSwipe,
      onHorizontalDragEnd: _handleSwipe,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: Colors.orange.shade200.withOpacity(0.8), borderRadius: BorderRadius.circular(12)),
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: gridSize * gridSize,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: gridSize, crossAxisSpacing: 8, mainAxisSpacing: 8),
          itemBuilder: (context, index) {
            int row = index ~/ gridSize;
            int col = index % gridSize;
            int value = _grid[row][col];
            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(color: value == 0 ? Colors.white.withOpacity(0.3) : Colors.white, borderRadius: BorderRadius.circular(8)),
              child: value == 0 ? const SizedBox.shrink() : Padding(padding: const EdgeInsets.all(4.0), child: Image.asset(_icons[value - 1], fit: BoxFit.contain)),
            );
          },
        ),
      ),
    );
  }
  
  // NEW: A widget to build the "You Win!" screen
  Widget _buildWinScreen() {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: Colors.green.shade200.withOpacity(0.8), borderRadius: BorderRadius.circular(12)),
      child: AspectRatio(
        aspectRatio: 1.0,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("YOU WIN!", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 20),
            SizedBox(
              width: 120,
              height: 120,
              child: Image.asset(_icons.last, fit: BoxFit.contain),
            ),
            const SizedBox(height: 20),
            const Text("You created the ultimate kitty!", style: TextStyle(fontSize: 18, color: Colors.white)),
          ],
        ),
      ),
    );
  }
}