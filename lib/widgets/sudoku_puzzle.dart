// lib/widgets/sudoku_puzzle.dart
// MODIFIED

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:math';
import '../models/game_state.dart';
import '../utils/sound_manager.dart';

class SudokuPuzzle extends StatefulWidget {
  final VoidCallback onComplete;
  const SudokuPuzzle({Key? key, required this.onComplete}) : super(key: key);

  @override
  _SudokuPuzzleState createState() => _SudokuPuzzleState();
}

class _SudokuPuzzleState extends State<SudokuPuzzle> {
  int gridSize = 4;
  int boxSize = 2;
  
  List<List<int>> _board = [];
  List<List<int>> _solution = [];
  List<List<bool>> _initialGivens = [];
  
  int? _selectedIndex;
  
  final List<String> _icons = [
    'assets/icons/paw.png', 'assets/icons/fishbone.png',
    'assets/icons/yarn.png', 'assets/icons/mouse.png',
    'assets/icons/milk.png', 'assets/icons/collar.png'
  ];

  @override
  void initState() {
    super.initState();
    _initializePuzzle();
  }

  void _initializePuzzle() {
    final gameState = context.read<GameState>();
    if (gameState.currentDifficulty == Difficulty.hard) {
      gridSize = 6;
      boxSize = 3; // For 3x2 boxes
    } else {
      gridSize = 4;
      boxSize = 2; // For 2x2 boxes
    }
    _generatePuzzle();
  }
  
  void _generatePuzzle() {
    List<List<int>> baseSolution;

    if (gridSize == 4) {
      baseSolution = [
        [1, 2, 3, 4],
        [3, 4, 1, 2],
        [2, 1, 4, 3],
        [4, 3, 2, 1],
      ];
    } else { // gridSize is 6
      // THE FIX: This is a mathematically correct 6x6 Sudoku solution.
      baseSolution = [
        [1, 2, 3, 4, 5, 6],
        [4, 5, 6, 2, 1, 3],
        [3, 1, 2, 6, 4, 5],
        [6, 4, 5, 3, 2, 1],
        [2, 3, 1, 5, 6, 4],
        [5, 6, 4, 1, 3, 2],
      ];
    }

    List<int> numbers = List.generate(gridSize, (i) => i + 1)..shuffle();
    _solution = List.generate(gridSize, (r) => List.generate(gridSize, (c) {
      return numbers[baseSolution[r][c] - 1];
    }));
    
    _board = List.generate(gridSize, (i) => List.from(_solution[i]));
    
    _removeDigits();
    setState(() {});
  }
  
  void _removeDigits() {
    int removalCount = (gridSize == 4) ? 8 : 18;
    _initialGivens = List.generate(gridSize, (_) => List.filled(gridSize, false));
    final random = Random();
    
    for (int i = 0; i < removalCount; i++) {
      int r = random.nextInt(gridSize);
      int c = random.nextInt(gridSize);
      if (_board[r][c] != 0) {
        _board[r][c] = 0;
      } else {
        i--;
      }
    }

    for (int r = 0; r < gridSize; r++) {
      for (int c = 0; c < gridSize; c++) {
        if (_board[r][c] != 0) {
          _initialGivens[r][c] = true;
        }
      }
    }
  }

  void _onCellTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  void _onNumberSelected(int iconIndex) {
    if (_selectedIndex == null) return;
    int row = _selectedIndex! ~/ gridSize;
    int col = _selectedIndex! % gridSize;
    if (!_initialGivens[row][col]) {
      setState(() {
        _board[row][col] = iconIndex;
        _selectedIndex = null;
      });
      context.read<SoundManager>().playClick(context.read<GameState>());
      if (_isBoardComplete()) _checkSolution();
    }
  }

  bool _isBoardComplete() {
    for (var row in _board) {
      for (var cell in row) {
        if (cell == 0) return false;
      }
    }
    return true;
  }

  void _checkSolution() {
    for (int i = 0; i < gridSize; i++) {
      for (int j = 0; j < gridSize; j++) {
        if (_board[i][j] != _solution[i][j]) {
          context.read<SoundManager>().playTimeUp(context.read<GameState>());
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text("Something's not quite right... Keep trying!"),
            backgroundColor: Colors.redAccent,
          ));
          return;
        }
      }
    }
    widget.onComplete();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        children: [
          const Text('Feline Sudoku', style: TextStyle(fontFamily: 'Luckiest Guy', fontSize: 34, color: Colors.white, letterSpacing: 1.5)),
          const SizedBox(height: 15),
          Expanded(child: Container(decoration: BoxDecoration(color: Colors.white.withOpacity(0.9), borderRadius: BorderRadius.circular(20)), child: Padding(padding: const EdgeInsets.all(8.0), child: _buildGrid()))),
          const SizedBox(height: 20),
          _buildNumberPad(),
        ],
      ),
    );
  }

  Widget _buildGrid() {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      itemCount: gridSize * gridSize,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: gridSize, crossAxisSpacing: 2, mainAxisSpacing: 2),
      itemBuilder: (context, index) {
        int row = index ~/ gridSize;
        int col = index % gridSize;
        int value = _board[row][col];
        bool isGiven = _initialGivens[row][col];
        bool isSelected = index == _selectedIndex;
        BorderSide thick = const BorderSide(color: Colors.orange, width: 2.0);
        BorderSide thin = const BorderSide(color: Colors.orange, width: 0.5);
        return GestureDetector(
          onTap: () => _onCellTapped(index),
          child: Container(
            decoration: BoxDecoration(
              color: isSelected ? Colors.orange.shade100 : (isGiven ? Colors.grey.shade200 : Colors.white),
              border: Border(
                top: row % boxSize == 0 ? thick : thin,
                bottom: row == gridSize - 1 ? thick : BorderSide.none,
                left: col % (gridSize == 6 ? 2 : boxSize) == 0 ? thick : thin,
                right: col == gridSize - 1 ? thick : BorderSide.none,
              ),
            ),
            child: Center(child: value == 0 ? const SizedBox.shrink() : Padding(padding: const EdgeInsets.all(4.0), child: Image.asset(_icons[value - 1]))),
          ),
        );
      },
    );
  }
  
  Widget _buildNumberPad() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.9), borderRadius: BorderRadius.circular(20)),
      child: Wrap(
        spacing: 8, runSpacing: 8, alignment: WrapAlignment.center,
        children: List.generate(gridSize, (index) {
          return InkWell(
            onTap: () => _onNumberSelected(index + 1),
            child: Container(
              width: 50, height: 50,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.orange.shade200)),
              child: Padding(padding: const EdgeInsets.all(6.0), child: Image.asset(_icons[index])),
            ),
          );
        }),
      ),
    );
  }
}