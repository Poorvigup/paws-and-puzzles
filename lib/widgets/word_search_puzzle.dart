// lib/widgets/word_search_puzzle.dart
// MODIFIED

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:math';
import '../models/game_state.dart';
import '../utils/sound_manager.dart';

// A small class to hold information about where a word was placed.
class WordPlacement {
  final String word;
  final int startIndex;
  final int direction; // 0: H, 1: V, 2: D
  WordPlacement(this.word, this.startIndex, this.direction);
}

class WordSearchPuzzle extends StatefulWidget {
  final VoidCallback onComplete;
  const WordSearchPuzzle({Key? key, required this.onComplete}) : super(key: key);

  @override
  // MODIFIED: State class is now public
  WordSearchPuzzleState createState() => WordSearchPuzzleState();
}

class WordSearchPuzzleState extends State<WordSearchPuzzle> {
  late int gridSize;
  late List<String> wordsToFind;
  late List<List<String>> grid;
  final Set<String> foundWords = {};
  final Set<int> foundIndices = {};
  final List<int> selectedIndices = [];
  int? panStartIndex;
  final GlobalKey _gridKey = GlobalKey();

  // Store placement info and the index for the hint
  final List<WordPlacement> _placements = [];
  int? _hintedIndex;

  @override
  void initState() {
    super.initState();
    _initializeGame();
  }
  
  // NEW: Hint method
  void showHint() {
    final unfoundPlacements = _placements.where((p) => !foundWords.contains(p.word)).toList();
    if (unfoundPlacements.isNotEmpty) {
      unfoundPlacements.shuffle();
      setState(() {
        _hintedIndex = unfoundPlacements.first.startIndex;
      });
      // The hint will disappear after a few seconds
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) {
          setState(() { _hintedIndex = null; });
        }
      });
    }
  }

  void _initializeGame() {
    setState(() {
      final gameState = context.read<GameState>();
      switch (gameState.currentDifficulty) {
        case Difficulty.easy: gridSize = 10; break;
        case Difficulty.medium: gridSize = 12; break;
        case Difficulty.hard: gridSize = 15; break;
      }
      wordsToFind = _getWordsForPuzzle(gameState);
      foundWords.clear();
      foundIndices.clear();
      selectedIndices.clear();
      panStartIndex = null;
      grid = _generateGrid(wordsToFind);
    });
  }
  
  List<String> _getWordsForPuzzle(GameState gameState) {
    List<String> potentialWords = ["MEOW", "PAWS", "PURR", "TREATS", "KITTEN", "CLAW", "FURRY", "CATNIP"];
    for (var catName in gameState.unlockedCats) {
      String simplifiedName = gameState.catDisplayNames[catName]!.toUpperCase().replaceAll(' ', '');
      if (simplifiedName.length <= gridSize) potentialWords.add(simplifiedName);
    }
    potentialWords.shuffle();
    return potentialWords.take(5).toList();
  }

  List<List<String>> _generateGrid(List<String> words) {
    List<List<String>> tempGrid = List.generate(gridSize, (_) => List.filled(gridSize, ''));
    _placements.clear();
    final random = Random();
    for (var word in words) {
      bool placed = false;
      int attempts = 0;
      while (!placed && attempts < 50) {
        int direction = random.nextInt(3);
        int row = random.nextInt(gridSize);
        int col = random.nextInt(gridSize);
        if (_canPlaceWord(tempGrid, word, row, col, direction)) {
          _placeWord(tempGrid, word, row, col, direction);
          _placements.add(WordPlacement(word, row * gridSize + col, direction));
          placed = true;
        }
        attempts++;
      }
    }
    for (int i = 0; i < gridSize; i++) {
      for (int j = 0; j < gridSize; j++) {
        if (tempGrid[i][j] == '') {
          tempGrid[i][j] = String.fromCharCode(random.nextInt(26) + 65);
        }
      }
    }
    return tempGrid;
  }
  
  bool _canPlaceWord(List<List<String>> grid, String word, int row, int col, int direction) {
    for (int i = 0; i < word.length; i++) {
      int r = row, c = col;
      if (direction == 0) c += i;
      else if (direction == 1) r += i;
      else { r += i; c += i; }
      if (r >= gridSize || c >= gridSize) return false;
      if (grid[r][c] != '' && grid[r][c] != word[i]) return false;
    }
    return true;
  }
  
  void _placeWord(List<List<String>> grid, String word, int row, int col, int direction) {
    for (int i = 0; i < word.length; i++) {
      if (direction == 0) grid[row][col + i] = word[i];
      else if (direction == 1) grid[row + i][col] = word[i];
      else grid[row + i][col + i] = word[i];
    }
  }

  void _onPanStart(DragStartDetails details) {
    final RenderBox? gridBox = _gridKey.currentContext?.findRenderObject() as RenderBox?;
    if (gridBox == null) return;
    final Offset localPosition = gridBox.globalToLocal(details.globalPosition);
    final double cellSize = gridBox.size.width / gridSize;
    final int col = (localPosition.dx / cellSize).floor();
    final int row = (localPosition.dy / cellSize).floor();
    if (row < 0 || row >= gridSize || col < 0 || col >= gridSize) return;
    setState(() {
      panStartIndex = row * gridSize + col;
      selectedIndices.clear();
      selectedIndices.add(panStartIndex!);
    });
  }
  
  void _onPanUpdate(DragUpdateDetails details) {
    if (panStartIndex == null) return;
    final RenderBox? gridBox = _gridKey.currentContext?.findRenderObject() as RenderBox?;
    if (gridBox == null) return;
    final Offset localPosition = gridBox.globalToLocal(details.globalPosition);
    final double cellSize = gridBox.size.width / gridSize;
    final int col = (localPosition.dx / cellSize).floor().clamp(0, gridSize - 1);
    final int row = (localPosition.dy / cellSize).floor().clamp(0, gridSize - 1);
    int newIndex = row * gridSize + col;
    final List<int> line = _getLineIndices(panStartIndex!, newIndex);
    setState(() {
      selectedIndices.clear();
      selectedIndices.addAll(line);
    });
  }

  void _onPanEnd(DragEndDetails details) {
    if (selectedIndices.isEmpty) return;
    String forwardWord = selectedIndices.map((index) => grid[index ~/ gridSize][index % gridSize]).join();
    String backwardWord = forwardWord.split('').reversed.join();
    if ((wordsToFind.contains(forwardWord) && !foundWords.contains(forwardWord)) ||
        (wordsToFind.contains(backwardWord) && !foundWords.contains(backwardWord))) {
      String found = wordsToFind.contains(forwardWord) ? forwardWord : backwardWord;
      setState(() {
        foundWords.add(found);
        foundIndices.addAll(selectedIndices);
      });
      context.read<SoundManager>().playMatch(context.read<GameState>());
      if (foundWords.length == wordsToFind.length) {
        widget.onComplete();
      }
    }
    setState(() {
      selectedIndices.clear();
      panStartIndex = null;
    });
  }

  List<int> _getLineIndices(int start, int end) {
    List<int> line = [];
    int startRow = start ~/ gridSize, startCol = start % gridSize;
    int endRow = end ~/ gridSize, endCol = end % gridSize;
    int dx = endCol - startCol;
    int dy = endRow - startRow;
    int stepX = dx.sign;
    int stepY = dy.sign;
    if (dx.abs() != dy.abs() && dx != 0 && dy != 0) {
      if (dx.abs() > dy.abs()) { stepY = 0; }
      else { stepX = 0; }
    }
    int currentRow = startRow;
    int currentCol = startCol;
    while (true) {
      line.add(currentRow * gridSize + currentCol);
      if (currentRow == startRow + dy.sign * dy.abs() && currentCol == startCol + dx.sign * dx.abs()) break;
      if (line.length > gridSize) break;
      currentRow += stepY;
      currentCol += stepX;
    }
    return line;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const Text('Word Whiskers', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 15),
          Expanded(
            child: Container(
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.9), borderRadius: BorderRadius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: GestureDetector(
                  key: _gridKey,
                  onPanStart: _onPanStart,
                  onPanUpdate: _onPanUpdate,
                  onPanEnd: _onPanEnd,
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: gridSize * gridSize,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: gridSize, crossAxisSpacing: 2, mainAxisSpacing: 2),
                    itemBuilder: (context, index) {
                      bool isSelected = selectedIndices.contains(index);
                      bool isFound = foundIndices.contains(index);
                      bool isHinted = index == _hintedIndex;
                      
                      Color cellColor = Colors.transparent;
                      if (isSelected) {
                        cellColor = Colors.orange.shade300;
                      } else if (isHinted) {
                        cellColor = Colors.blue.shade200;
                      } else if (isFound) {
                        cellColor = Colors.green.shade200;
                      }

                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        decoration: BoxDecoration(color: cellColor, borderRadius: BorderRadius.circular(4)),
                        child: Center(
                          child: Text(
                            grid[index ~/ gridSize][index % gridSize],
                            style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold,
                              color: isFound ? Colors.green.shade800 : Colors.black87,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          _buildWordList(),
        ],
      ),
    );
  }

  Widget _buildWordList() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.9), borderRadius: BorderRadius.circular(20)),
      child: Wrap(
        spacing: 16, runSpacing: 8, alignment: WrapAlignment.center,
        children: wordsToFind.map((word) {
          final isFound = foundWords.contains(word);
          return Text(
            word,
            style: TextStyle(
              fontSize: 18, fontWeight: FontWeight.bold,
              color: isFound ? Colors.green.shade700 : Colors.grey.shade700,
              decoration: isFound ? TextDecoration.lineThrough : TextDecoration.none,
              decorationThickness: 2.5,
            ),
          );
        }).toList(),
      ),
    );
  }
}