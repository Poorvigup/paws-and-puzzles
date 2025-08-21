// lib/models/game_state.dart
// MODIFIED

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math';

enum GameMode { kittyMerge, sliding, memory, match, wordSearch, felineSudoku }
enum Difficulty { easy, medium, hard }

class GameState extends ChangeNotifier {
  final SharedPreferences prefs;
  GameState(this.prefs) { _loadSavedData(); }

  // --- VIRTUAL PET & PROFILE STATE ---
  String _playerAvatar = 'white_kitten';
  double _petHappiness = 1.0;
  int _fishTokens = 50;
  List<String> _unlockedPets = ['white_kitten'];
  String _activePet = 'white_kitten';

  // --- PUZZLE & PROGRESSION STATE ---
  GameMode _currentMode = GameMode.kittyMerge;
  Difficulty _currentDifficulty = Difficulty.easy;
  int _score = 0;
  Map<String, int> _highScores = {};
  int _currentLevel = 1;
  int _totalXp = 0;
  bool _soundEnabled = true;
  bool _musicEnabled = true;
  List<String> _unlockedCats = ['white_kitten'];
  int _hintCount = 3;
  final Random _random = Random();

  // --- Getters ---
  String get playerAvatar => _playerAvatar;
  double get petHappiness => _petHappiness;
  String get activePet => _activePet;
  List<String> get unlockedPets => _unlockedPets;

  // NEW: A getter for the Rive file path
  String getPetRivePath(String petName) {
    return 'assets/rive/$petName.riv';
  }
  bool get isPetHappy => _petHappiness >= 0.7;
  bool get isPetSad => _petHappiness <= 0.3;
  int get fishTokens => _fishTokens;
  int get hintCount => _hintCount;
  GameMode get currentMode => _currentMode;
  Difficulty get currentDifficulty => _currentDifficulty;
  int get score => _score;
  int get currentLevel => _currentLevel;
  int get totalXp => _totalXp;
  bool get soundEnabled => _soundEnabled;
  bool get musicEnabled => _musicEnabled;
   String getRandomUnlockedCatImage() {
    if (_unlockedCats.isEmpty) {
      // Provide a safe default if the list is ever empty.
      return 'assets/images/white_kitten.jpg';
    }
    final randomCatName = _unlockedCats[_random.nextInt(_unlockedCats.length)];
    return 'assets/images/$randomCatName.jpg';
  }
  List<String> get unlockedCats => _unlockedCats;
  int get overallBestScore { if (_highScores.isEmpty) return 0; return _highScores.values.reduce(max); }
  int get currentHighScore { final key = _getHighScoreKey(); return _highScores[key] ?? 0; }
  String _getHighScoreKey() { return '${_currentMode.name}_${_currentDifficulty.name}'; }
  List<String> get availableAvatars => ['white_kitten', 'kittens_group', 'brown_white_cat', 'tabby_cat', 'autumn_cat', 'sunglasses_cat', 'three_kittens', 'flower_kitten', 'floral_cat', 'cozy_room_cat'];
  List<String> get availableCats => ['white_kitten', 'kittens_group', 'brown_white_cat', 'tabby_cat', 'autumn_cat', 'sunglasses_cat', 'three_kittens', 'flower_kitten', 'floral_cat', 'cozy_room_cat'];
  Map<String, int> get catPrices => { 'kittens_group': 150, 'brown_white_cat': 200, 'tabby_cat': 200, 'autumn_cat': 250, 'sunglasses_cat': 300, 'three_kittens': 300, 'flower_kitten': 350, 'floral_cat': 400, 'cozy_room_cat': 500 };
  List<String> get availablePets => ['white_kitten', 'tabby_cat', 'brown_white_cat', 'three_kittens'];
  Map<String, int> get petPrices => {
    'tabby_cat': 2000,
    'brown_white_cat': 2000,
    'three_kittens': 2000,
  };
  Map<String, String> get petDisplayNames => {
    'white_kitten': 'Oreo',
    'tabby_cat': 'Bones',
    'brown_white_cat': 'Rocco',
    'three_kittens': 'Mochi',
  };
  Map<String, String> get catDisplayNames => {
    'white_kitten': 'Snowbell',
    'kittens_group': 'Twin Paws',
    'brown_white_cat': 'Doodle',
    'tabby_cat': 'Luffy',
    'autumn_cat': 'Eepy',
    'sunglasses_cat': 'Pitsy',
    'three_kittens': 'Peeky',
    'flower_kitten': 'Amora',
    'floral_cat': 'Furry Wave',
    'cozy_room_cat': 'Cloe & Carl'
  };
  String getCatImage(String catName) { return 'assets/images/$catName.jpg'; }
  String getCatGif(String catName) { return 'assets/gifs/$catName.gif'; }
  String getCatAvatar(String catName) { return 'assets/avatars/$catName.png'; }
   String getCatPortrait(String catName) {
    // Assuming the files are PNGs. If they are JPGs, change it to '.jpg'
    return 'assets/cat_portraits/$catName.jpeg';
  }
  String getStorePreview(String petName) {
    // Assuming the files are PNGs. If they are JPGs, change it to '.jpg'
    return 'assets/store_previews/$petName.png';
  }

  // --- State Modifiers ---
  void setPlayerAvatar(String catName) { _playerAvatar = catName; prefs.setString('player_avatar', catName); notifyListeners(); }
  void feedPet() { if (_fishTokens >= 10 && _petHappiness < 1.0) { _fishTokens -= 10; _petHappiness += 0.4; if (_petHappiness > 1.0) _petHappiness = 1.0; _savePetData(); notifyListeners(); } }
  void updatePetHappiness() { _petHappiness = max(0.0, _petHappiness - 0.05); _savePetData(); }
  void addFishTokens(int amount) { _fishTokens += amount; _savePetData(); }
  bool adoptCat(String catName) { int price = catPrices[catName] ?? 9999; if (_fishTokens >= price && !_unlockedCats.contains(catName)) { _fishTokens -= price; _unlockedCats.add(catName); _savePetData(); _saveUnlockedCats(); notifyListeners(); return true; } return false; }
  // void onPuzzleComplete() { addScore(100); addFishTokens(20); }
  // void levelUp() { _currentLevel++; if (_currentLevel % 5 == 0) { addFishTokens(100); } if (_currentLevel % 3 == 0) { addHints(1); } notifyListeners(); }
  void setGameMode(GameMode mode) { _currentMode = mode; notifyListeners(); }
  void setDifficulty(Difficulty difficulty) { _currentDifficulty = difficulty; notifyListeners(); }
  void addScoreAndLevelUp(int points) {
    _score += points;

    // THE FIX: Add score to total XP and check for level up
    int oldLevel = _currentLevel;
    _totalXp += points;
    _currentLevel = (_totalXp / 200).floor() + 1; // 200 XP per level

    // Check if a level up just happened
    if (_currentLevel > oldLevel) {
      levelUp();
    }

    _updateHighScore();
    notifyListeners();
  }
  void setActivePet(String petName) {
    if (_unlockedPets.contains(petName)) {
      _activePet = petName;
      prefs.setString('active_pet', petName);
      notifyListeners();
    }
  }
   bool adoptPet(String petName) {
    int price = petPrices[petName] ?? 9999;
    if (_fishTokens >= price && !_unlockedPets.contains(petName)) {
      _fishTokens -= price;
      _unlockedPets.add(petName);
      _savePetData();
      _saveUnlockedPets();
      notifyListeners();
      return true;
    }
    return false;
  }

  // NEW: A private method to handle level up rewards.
  void levelUp() {
    // Award 1 hint every 3 levels
    if (_currentLevel % 3 == 0) {
      addHints(1);
    }
    // Award bonus tokens every 5 levels
    if (_currentLevel % 5 == 0) {
      addFishTokens(100);
    }
    // We can add a sound or special effect for leveling up here in the future
  }
  void resetScore() { _score = 0; notifyListeners(); }
  void toggleSound() { _soundEnabled = !_soundEnabled; prefs.setBool('sound_enabled', _soundEnabled); notifyListeners(); }
  void toggleMusic() { _musicEnabled = !_musicEnabled; prefs.setBool('music_enabled', _musicEnabled); notifyListeners(); }
  int getPuzzleSize() { switch (_currentDifficulty) { case Difficulty.easy: return 3; case Difficulty.medium: return 4; case Difficulty.hard: return 5; } }
  bool useHint() { if (_hintCount > 0) { _hintCount--; _saveHintCount(); notifyListeners(); return true; } return false; }
  void addHints(int amount) { _hintCount += amount; _saveHintCount(); notifyListeners(); }

  Future<void> resetAllProgress() async {
    _playerAvatar = 'white_kitten';
    _petHappiness = 1.0;
    _fishTokens = 50;
    _highScores = {};
    _totalXp = 0;
    _currentLevel = 1;
    _unlockedCats = ['white_kitten'];
    _hintCount = 3;
    await prefs.clear();
    prefs.setBool('sound_enabled', _soundEnabled);
    prefs.setBool('music_enabled', _musicEnabled);
    notifyListeners();
  }

  // --- Saving and Loading ---
  void _updateHighScore() { final key = _getHighScoreKey(); final currentBest = _highScores[key] ?? 0; if (_score > currentBest) { _highScores[key] = _score; _saveHighScores(); } }

  // THE FIX: Merged the two functions into one.
  void _loadSavedData() {
    _activePet = prefs.getString('active_pet') ?? 'white_kitten';
    _unlockedPets = prefs.getStringList('unlocked_pets') ?? ['white_kitten'];
    _playerAvatar = prefs.getString('player_avatar') ?? 'white_kitten';
    _petHappiness = prefs.getDouble('pet_happiness') ?? 1.0;
    _fishTokens = prefs.getInt('fish_tokens') ?? 50;
    _hintCount = prefs.getInt('hint_count') ?? 3;
    _soundEnabled = prefs.getBool('sound_enabled') ?? true;
    _musicEnabled = prefs.getBool('music_enabled') ?? true;
    _unlockedCats = prefs.getStringList('unlocked_cats') ?? ['white_kitten'];
    final savedScores = prefs.getStringList('high_scores') ?? [];
    _highScores = {};
    for (String entry in savedScores) {
      final parts = entry.split(':');
      if (parts.length == 2) {
        _highScores[parts[0]] = int.tryParse(parts[1]) ?? 0;
      }
    }
     _totalXp = prefs.getInt('total_xp') ?? 0;
    _currentLevel = (_totalXp / 200).floor() + 1;
  }
  void _saveUnlockedPets() {
    prefs.setStringList('unlocked_pets', _unlockedPets);
  }
  void _savePetData() { prefs.setDouble('pet_happiness', _petHappiness); prefs.setInt('fish_tokens', _fishTokens); }
  void _saveHintCount() { prefs.setInt('hint_count', _hintCount); }
  void _saveHighScores() {
    prefs.setInt('total_xp', _totalXp); // NEW: Save the total XP
    final List<String> scoreList = [];
    _highScores.forEach((key, value) {
      scoreList.add('$key:$value');
    });
    prefs.setStringList('high_scores', scoreList);
  }
  void _saveUnlockedCats() { prefs.setStringList('unlocked_cats', _unlockedCats); }
}