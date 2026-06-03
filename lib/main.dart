import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const VocabularyGameApp());

class VocabularyGameApp extends StatelessWidget {
  const VocabularyGameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vocabulary Game - 1000+ Words',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const GameScreen(),
    );
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  // Game variables
  int score = 0;
  int level = 1;
  int lives = 3;
  int currentWordIndex = 0;
  String scrambledWord = '';
  String userAnswer = '';
  String feedback = '';
  Color feedbackColor = Colors.green;
  bool isAnswered = false;
  bool gameOver = false;
  int currentWordLength = 3;
  
  late List<Map<String, dynamic>> wordsByLength;
  late List<Map<String, dynamic>> currentWords;
  List<String> letterTiles = [];
  List<bool> tileSelected = [];
  List<int> selectedOrderIndices = []; // Track the ORDER of selection by index

  // Generate words organized by length
  List<Map<String, dynamic>> generateWordsByLength() {
    List<Map<String, dynamic>> allWords = [];
    
    // 3-LETTER WORDS
    allWords.addAll([
      {'word': 'CAT', 'hint': '🐱 Small domestic pet', 'image': '🐱', 'length': 3},
      {'word': 'DOG', 'hint': '🐕 Loyal companion animal', 'image': '🐕', 'length': 3},
      {'word': 'SUN', 'hint': '☀️ Star that gives light', 'image': '☀️', 'length': 3},
      {'word': 'CAR', 'hint': '🚗 Vehicle with wheels', 'image': '🚗', 'length': 3},
      {'word': 'BUS', 'hint': '🚌 Large passenger vehicle', 'image': '🚌', 'length': 3},
      {'word': 'SAD', 'hint': '😢 Feeling unhappy', 'image': '😢', 'length': 3},
      {'word': 'BIG', 'hint': '📏 Large size', 'image': '📏', 'length': 3},
      {'word': 'HOT', 'hint': '🔥 High temperature', 'image': '🔥', 'length': 3},
      {'word': 'PEN', 'hint': '✒️ Writing instrument', 'image': '✒️', 'length': 3},
      {'word': 'RED', 'hint': '🔴 Color of apple', 'image': '🔴', 'length': 3},
      {'word': 'ANT', 'hint': '🐜 Small insect', 'image': '🐜', 'length': 3},
      {'word': 'BEE', 'hint': '🐝 Flying insect makes honey', 'image': '🐝', 'length': 3},
      {'word': 'COW', 'hint': '🐄 Farm animal gives milk', 'image': '🐄', 'length': 3},
      {'word': 'PIG', 'hint': '🐷 Pink farm animal', 'image': '🐷', 'length': 3},
      {'word': 'FLY', 'hint': '🪰 Flying insect', 'image': '🪰', 'length': 3},
      {'word': 'RUN', 'hint': '🏃 Move quickly', 'image': '🏃', 'length': 3},
      {'word': 'SIT', 'hint': '🧎 Rest on seat', 'image': '🧎', 'length': 3},
      {'word': 'EAT', 'hint': '🍽️ Consume food', 'image': '🍽️', 'length': 3},
      {'word': 'DRY', 'hint': '🏜️ No moisture', 'image': '🏜️', 'length': 3},
      {'word': 'WET', 'hint': '💧 Covered in liquid', 'image': '💧', 'length': 3},
      {'word': 'NEW', 'hint': '🆕 Recent', 'image': '🆕', 'length': 3},
      {'word': 'OLD', 'hint': '👴 Aged', 'image': '👴', 'length': 3},
      {'word': 'JOY', 'hint': '😊 Great happiness', 'image': '😊', 'length': 3},
      {'word': 'FUN', 'hint': '🎉 Enjoyment', 'image': '🎉', 'length': 3},
      {'word': 'SKY', 'hint': '🌤️ Atmosphere above earth', 'image': '🌤️', 'length': 3},
      {'word': 'SEA', 'hint': '🌊 Large body of water', 'image': '🌊', 'length': 3},
      {'word': 'TEA', 'hint': '🍵 Hot beverage', 'image': '🍵', 'length': 3},
      {'word': 'LEG', 'hint': '🦵 Body part for walking', 'image': '🦵', 'length': 3},
      {'word': 'ARM', 'hint': '💪 Body part from shoulder', 'image': '💪', 'length': 3},
      {'word': 'EYE', 'hint': '👁️ Organ for seeing', 'image': '👁️', 'length': 3},
      {'word': 'EAR', 'hint': '👂 Organ for hearing', 'image': '👂', 'length': 3},
      {'word': 'TOE', 'hint': '🦶 Finger on foot', 'image': '🦶', 'length': 3},
      {'word': 'CUP', 'hint': '🥤 Drinking vessel', 'image': '🥤', 'length': 3},
      {'word': 'MUG', 'hint': '☕ Large cup', 'image': '☕', 'length': 3},
      {'word': 'BED', 'hint': '🛏️ Furniture for sleeping', 'image': '🛏️', 'length': 3},
      {'word': 'BAG', 'hint': '👜 Container for items', 'image': '👜', 'length': 3},
      {'word': 'HAT', 'hint': '🧢 Headwear', 'image': '🧢', 'length': 3},
      {'word': 'MAP', 'hint': '🗺️ Geographic drawing', 'image': '🗺️', 'length': 3},
      {'word': 'KEY', 'hint': '🔑 Opens locks', 'image': '🔑', 'length': 3},
      {'word': 'BOX', 'hint': '📦 Rectangular container', 'image': '📦', 'length': 3},
      {'word': 'FOX', 'hint': '🦊 Cunning wild animal', 'image': '🦊', 'length': 3},
      {'word': 'EGG', 'hint': '🥚 Bird embryo', 'image': '🥚', 'length': 3},
      {'word': 'ICE', 'hint': '🧊 Frozen water', 'image': '🧊', 'length': 3},
      {'word': 'AIR', 'hint': '💨 Invisible gas', 'image': '💨', 'length': 3},
    ]);

    // 4-LETTER WORDS
    allWords.addAll([
      {'word': 'BIRD', 'hint': '🐦 Animal that flies', 'image': '🐦', 'length': 4},
      {'word': 'FISH', 'hint': '🐟 Lives in water', 'image': '🐟', 'length': 4},
      {'word': 'MOON', 'hint': '🌙 Earth satellite', 'image': '🌙', 'length': 4},
      {'word': 'STAR', 'hint': '⭐ Bright object in sky', 'image': '⭐', 'length': 4},
      {'word': 'TREE', 'hint': '🌳 Tall plant with trunk', 'image': '🌳', 'length': 4},
      {'word': 'COLD', 'hint': '❄️ Low temperature', 'image': '❄️', 'length': 4},
      {'word': 'FAST', 'hint': '⚡ Quick speed', 'image': '⚡', 'length': 4},
      {'word': 'SLOW', 'hint': '🐢 Not fast', 'image': '🐢', 'length': 4},
      {'word': 'BOOK', 'hint': '📖 Reading material', 'image': '📖', 'length': 4},
      {'word': 'BLUE', 'hint': '🔵 Color of sky', 'image': '🔵', 'length': 4},
      {'word': 'LION', 'hint': '🦁 King of the jungle', 'image': '🦁', 'length': 4},
      {'word': 'BEAR', 'hint': '🐻 Large furry animal', 'image': '🐻', 'length': 4},
      {'word': 'FROG', 'hint': '🐸 Amphibian that jumps', 'image': '🐸', 'length': 4},
      {'word': 'DUCK', 'hint': '🦆 Water bird that quacks', 'image': '🦆', 'length': 4},
      {'word': 'GOAT', 'hint': '🐐 Mountain farm animal', 'image': '🐐', 'length': 4},
      {'word': 'WOLF', 'hint': '🐺 Wild canine', 'image': '🐺', 'length': 4},
      {'word': 'DEER', 'hint': '🦌 Forest animal with antlers', 'image': '🦌', 'length': 4},
      {'word': 'ROSE', 'hint': '🌹 Red flower', 'image': '🌹', 'length': 4},
      {'word': 'LAMP', 'hint': '💡 Light source', 'image': '💡', 'length': 4},
      {'word': 'DOOR', 'hint': '🚪 Entry opening', 'image': '🚪', 'length': 4},
      {'word': 'WALL', 'hint': '🧱 Vertical divider', 'image': '🧱', 'length': 4},
      {'word': 'DESK', 'hint': '📚 Table for writing', 'image': '📚', 'length': 4},
      {'word': 'MILK', 'hint': '🥛 White beverage', 'image': '🥛', 'length': 4},
      {'word': 'RICE', 'hint': '🍚 Staple grain', 'image': '🍚', 'length': 4},
      {'word': 'SOUP', 'hint': '🥣 Liquid food', 'image': '🥣', 'length': 4},
      {'word': 'CAKE', 'hint': '🍰 Sweet dessert', 'image': '🍰', 'length': 4},
      {'word': 'MEAT', 'hint': '🍖 Animal flesh', 'image': '🍖', 'length': 4},
      {'word': 'SALT', 'hint': '🧂 Seasoning', 'image': '🧂', 'length': 4},
      {'word': 'HAND', 'hint': '🖐️ Body part', 'image': '🖐️', 'length': 4},
      {'word': 'FOOT', 'hint': '🦶 Body part', 'image': '🦶', 'length': 4},
      {'word': 'HEAD', 'hint': '🧠 Upper body part', 'image': '🧠', 'length': 4},
      {'word': 'NOSE', 'hint': '👃 Breathing organ', 'image': '👃', 'length': 4},
      {'word': 'HAIR', 'hint': '💇 Head strands', 'image': '💇', 'length': 4},
      {'word': 'FACE', 'hint': '😀 Front of head', 'image': '😀', 'length': 4},
      {'word': 'BODY', 'hint': '🧍 Physical structure', 'image': '🧍', 'length': 4},
      {'word': 'BACK', 'hint': '🔙 Rear side', 'image': '🔙', 'length': 4},
      {'word': 'HOME', 'hint': '🏠 Residence', 'image': '🏠', 'length': 4},
      {'word': 'WORK', 'hint': '💼 Employment', 'image': '💼', 'length': 4},
      {'word': 'BANK', 'hint': '🏦 Financial place', 'image': '🏦', 'length': 4},
      {'word': 'PARK', 'hint': '🏞️ Public green area', 'image': '🏞️', 'length': 4},
      {'word': 'FARM', 'hint': '🚜 Agricultural land', 'image': '🚜', 'length': 4},
      {'word': 'LAKE', 'hint': '🏞️ Still water', 'image': '🏞️', 'length': 4},
      {'word': 'HILL', 'hint': '⛰️ Small mountain', 'image': '⛰️', 'length': 4},
    ]);

    // 5-LETTER WORDS
    allWords.addAll([
      {'word': 'HAPPY', 'hint': '😊 Feeling joyful', 'image': '😊', 'length': 5},
      {'word': 'GREEN', 'hint': '🟢 Color of grass', 'image': '🟢', 'length': 5},
      {'word': 'APPLE', 'hint': '🍎 Red or green fruit', 'image': '🍎', 'length': 5},
      {'word': 'MANGO', 'hint': '🥭 Sweet tropical fruit', 'image': '🥭', 'length': 5},
      {'word': 'HONEY', 'hint': '🍯 Sweet bee product', 'image': '🍯', 'length': 5},
      {'word': 'MONEY', 'hint': '💰 Currency', 'image': '💰', 'length': 5},
      {'word': 'WATER', 'hint': '💧 Liquid for drinking', 'image': '💧', 'length': 5},
      {'word': 'TABLE', 'hint': '🪑 Furniture with flat top', 'image': '🪑', 'length': 5},
      {'word': 'HOUSE', 'hint': '🏠 Building for living', 'image': '🏠', 'length': 5},
      {'word': 'SMILE', 'hint': '😊 Happy expression', 'image': '😊', 'length': 5},
      {'word': 'LAUGH', 'hint': '😄 Express amusement', 'image': '😄', 'length': 5},
      {'word': 'DANCE', 'hint': '💃 Move to music', 'image': '💃', 'length': 5},
      {'word': 'STUDY', 'hint': '📚 Learn', 'image': '📚', 'length': 5},
      {'word': 'TEACH', 'hint': '👨‍🏫 Impart knowledge', 'image': '👨‍🏫', 'length': 5},
      {'word': 'LEARN', 'hint': '🧠 Gain knowledge', 'image': '🧠', 'length': 5},
      {'word': 'THINK', 'hint': '💭 Use mind', 'image': '💭', 'length': 5},
      {'word': 'DREAM', 'hint': '💭 Imaginative thoughts', 'image': '💭', 'length': 5},
      {'word': 'PEACE', 'hint': '🕊️ Calmness', 'image': '🕊️', 'length': 5},
      {'word': 'WORLD', 'hint': '🌍 Planet Earth', 'image': '🌍', 'length': 5},
      {'word': 'EARTH', 'hint': '🌎 Our planet', 'image': '🌎', 'length': 5},
      {'word': 'CLOUD', 'hint': '☁️ White sky mass', 'image': '☁️', 'length': 5},
      {'word': 'STORM', 'hint': '⛈️ Bad weather', 'image': '⛈️', 'length': 5},
      {'word': 'SUNNY', 'hint': '☀️ With sun', 'image': '☀️', 'length': 5},
      {'word': 'RAINY', 'hint': '🌧️ With rain', 'image': '🌧️', 'length': 5},
      {'word': 'WINDY', 'hint': '💨 With wind', 'image': '💨', 'length': 5},
      {'word': 'FRUIT', 'hint': '🍎 Natural sweet food', 'image': '🍎', 'length': 5},
      {'word': 'BREAD', 'hint': '🍞 Baked food', 'image': '🍞', 'length': 5},
      {'word': 'JUICE', 'hint': '🧃 Fruit drink', 'image': '🧃', 'length': 5},
      {'word': 'SALAD', 'hint': '🥗 Mixed vegetables', 'image': '🥗', 'length': 5},
      {'word': 'PASTA', 'hint': '🍝 Italian noodles', 'image': '🍝', 'length': 5},
      {'word': 'PIZZA', 'hint': '🍕 Italian dish', 'image': '🍕', 'length': 5},
      {'word': 'FRIES', 'hint': '🍟 Fried potatoes', 'image': '🍟', 'length': 5},
      {'word': 'CANDY', 'hint': '🍬 Sweet treat', 'image': '🍬', 'length': 5},
      {'word': 'PHONE', 'hint': '📱 Communication', 'image': '📱', 'length': 5},
      {'word': 'RADIO', 'hint': '📻 Sound device', 'image': '📻', 'length': 5},
      {'word': 'CLOCK', 'hint': '⏰ Time piece', 'image': '⏰', 'length': 5},
      {'word': 'WATCH', 'hint': '⌚ Wrist clock', 'image': '⌚', 'length': 5},
      {'word': 'BRUSH', 'hint': '🖌️ Hair or paint tool', 'image': '🖌️', 'length': 5},
    ]);

    print('Total words loaded: ${allWords.length}');
    return allWords;
  }

  List<Map<String, dynamic>> getWordsByLength(int length) {
    return wordsByLength.where((word) => word['length'] == length).toList();
  }

  @override
  void initState() {
    super.initState();
    wordsByLength = generateWordsByLength();
    currentWordLength = 3;
    _loadWordsForCurrentLength();
  }

  void _loadWordsForCurrentLength() {
    currentWords = getWordsByLength(currentWordLength);
    if (currentWords.isEmpty) {
      if (currentWordLength < 15) {
        currentWordLength++;
        _loadWordsForCurrentLength();
      } else {
        setState(() {
          gameOver = true;
          feedback = '🎉 Amazing! You completed all words! 🎉';
        });
      }
    } else {
      currentWords.shuffle();
      currentWordIndex = 0;
      _loadNewWord();
    }
  }

  void _loadNewWord() {
    if (currentWordIndex >= currentWords.length) {
      setState(() {
        currentWordLength++;
        feedback = '🎉 Congratulations! Moving to ${currentWordLength}-letter words! 🎉';
        feedbackColor = Colors.green;
      });
      
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (!mounted) return;
        _loadWordsForCurrentLength();
      });
      return;
    }

    String currentWord = currentWords[currentWordIndex]['word'];
    
    // Create scrambled version with spaces
    List<String> letters = currentWord.split('');
    letters.shuffle(Random());
    scrambledWord = letters.join(' ');
    
    // Initialize letter tiles
    letterTiles = currentWord.split('');
    letterTiles.shuffle(Random());
    tileSelected = List.filled(letterTiles.length, false);
    selectedOrderIndices = []; // Reset selection order
    
    setState(() {
      userAnswer = '';
      feedback = '';
      isAnswered = false;
    });
  }

  void _onLetterTap(int index) {
    if (isAnswered || gameOver) return;
    
    // Don't allow selecting the same letter twice
    if (tileSelected[index]) return;
    
    setState(() {
      tileSelected[index] = true;
      selectedOrderIndices.add(index); // Add to selection order
      _updateUserAnswer();
    });
  }

  void _updateUserAnswer() {
    // Build answer based on the ORDER of selection
    userAnswer = '';
    for (int orderIndex in selectedOrderIndices) {
      userAnswer += letterTiles[orderIndex];
    }
  }

  void _removeLastLetter() {
    if (isAnswered || gameOver) return;
    
    setState(() {
      if (selectedOrderIndices.isNotEmpty) {
        int lastIndex = selectedOrderIndices.removeLast();
        tileSelected[lastIndex] = false;
        _updateUserAnswer();
      }
    });
  }

  void _resetSelection() {
    if (isAnswered || gameOver) return;
    
    setState(() {
      for (int i = 0; i < tileSelected.length; i++) {
        tileSelected[i] = false;
      }
      selectedOrderIndices.clear();
      userAnswer = '';
    });
  }

  void _checkAnswer() {
    if (isAnswered || gameOver) return;
    
    String currentWord = currentWords[currentWordIndex]['word'];
    
    // Check if all letters are selected
    bool allSelected = true;
    for (int i = 0; i < tileSelected.length; i++) {
      if (!tileSelected[i]) {
        allSelected = false;
        break;
      }
    }
    
    if (!allSelected) {
      setState(() {
        feedback = '❌ Select all letters to form the word!';
        feedbackColor = Colors.orange;
      });
      return;
    }
    
    // Compare the selected letters in click order with the correct word
    if (userAnswer == currentWord) {
      // Correct answer
      int points = level * 10;
      score += points;
      
      setState(() {
        feedback = '✅ Correct! +$points points';
        feedbackColor = Colors.green;
        isAnswered = true;
      });
      
      if (score >= level * 100) {
        setState(() {
          level++;
          feedback += ' 🎉 Level Up! Now Level $level';
        });
      }
      
      Future.delayed(const Duration(milliseconds: 1000), () {
        if (!mounted) return;
        setState(() {
          currentWordIndex++;
          _loadNewWord();
        });
      });
    } else {
      // Wrong answer - lose a life
      setState(() {
        lives--;
        feedback = '❌ Wrong! The correct word is: $currentWord';
        feedbackColor = Colors.red;
        isAnswered = true;
      });
      
      if (lives <= 0) {
        setState(() {
          gameOver = true;
        });
      } else {
        Future.delayed(const Duration(milliseconds: 1500), () {
          if (!mounted) return;
          setState(() {
            currentWordIndex++;
            _loadNewWord();
          });
        });
      }
    }
  }

  void _restartGame() {
    setState(() {
      score = 0;
      level = 1;
      lives = 3;
      currentWordLength = 3;
      currentWordIndex = 0;
      gameOver = false;
      _loadWordsForCurrentLength();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      body: SafeArea(
        child: Stack(
          children: [
            if (!gameOver)
              SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    children: [
                      const SizedBox(height: 10),
                      
                      // Top Bar
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _infoCard('LEVEL', '$level', Colors.purple),
                          _infoCard('LETTERS', '$currentWordLength', Colors.orange),
                          _livesIndicator(),
                          _infoCard('SCORE', '$score', Colors.amber),
                          _infoCard('WORDS', '${currentWordIndex + 1}/${currentWords.length}', Colors.cyan),
                        ],
                      ),
                      
                      const SizedBox(height: 15),
                      
                      // Word Length Badge
                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.orange.shade700, Colors.deepOrange.shade700],
                            ),
                            borderRadius: BorderRadius.circular(25),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.orange.withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Text(
                            '⭐ ${currentWordLength}-LETTER WORDS ⭐',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 20),
                      
                      // Emoji Hint
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: const Color(0xFF16213E),
                          borderRadius: BorderRadius.circular(50),
                          border: Border.all(color: Colors.blue.withOpacity(0.5), width: 3),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.blue.withOpacity(0.2),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            currentWords[currentWordIndex]['image'],
                            style: const TextStyle(fontSize: 50),
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 12),
                      
                      // Hint Text
                      Container(
                        padding: const EdgeInsets.all(10),
                        margin: const EdgeInsets.symmetric(horizontal: 20),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F3460),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.blue.withOpacity(0.3)),
                        ),
                        child: Text(
                          currentWords[currentWordIndex]['hint'],
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 20),
                      
                      // Scrambled Word Display
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: const Color(0xFF16213E),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.blue.withOpacity(0.4)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 5,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 10,
                          runSpacing: 10,
                          children: scrambledWord.split('').map((letter) {
                            if (letter == ' ') return const SizedBox(width: 10);
                            return Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [Colors.blue.shade600, Colors.blue.shade800],
                                ),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Colors.blue.shade300, width: 2),
                              ),
                              child: Center(
                                child: Text(
                                  letter,
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      
                      const SizedBox(height: 15),
                      
                      // User Answer Display - Shows letters in click order
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F3460),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.green.withOpacity(0.3)),
                        ),
                        child: Column(
                          children: [
                            const Text(
                              'YOUR ANSWER (Click letters in order)',
                              style: TextStyle(
                                color: Colors.white54,
                                fontSize: 12,
                                letterSpacing: 2,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Text(
                                userAnswer.isEmpty ? '_____' : userAnswer,
                                style: TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                  color: userAnswer.isEmpty ? Colors.white38 : Colors.green.shade300,
                                  letterSpacing: 3,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 20),
                      
                      // Letter Tiles - Click in order to spell the word
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF16213E),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            const Text(
                              '🎯 Click letters IN ORDER to spell the word',
                              style: TextStyle(
                                color: Colors.yellow,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              alignment: WrapAlignment.center,
                              spacing: 10,
                              runSpacing: 10,
                              children: List.generate(letterTiles.length, (index) {
                                return GestureDetector(
                                  onTap: () => _onLetterTap(index),
                                  child: Container(
                                    width: 60,
                                    height: 60,
                                    decoration: BoxDecoration(
                                      gradient: tileSelected[index]
                                          ? const LinearGradient(
                                              colors: [Colors.grey, Colors.grey],
                                            )
                                          : const LinearGradient(
                                              colors: [Colors.blue, Colors.blueAccent],
                                            ),
                                      borderRadius: BorderRadius.circular(12),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black26,
                                          blurRadius: 4,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: Center(
                                      child: Text(
                                        letterTiles[index],
                                        style: TextStyle(
                                          fontSize: 28,
                                          fontWeight: FontWeight.bold,
                                          color: tileSelected[index] ? Colors.grey : Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Control Buttons
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _removeLastLetter,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: const Text(
                                '⌫ BACK (Last Letter)',
                                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _resetSelection,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.redAccent,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: const Text(
                                'RESET ALL',
                                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _checkAnswer,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: const Text(
                                '✓ CHECK',
                                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 12),
                      
                      // Feedback
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: feedbackColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: feedbackColor.withOpacity(0.3)),
                        ),
                        child: Text(
                          feedback,
                          style: TextStyle(
                            color: feedbackColor,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      
                      const SizedBox(height: 15),
                      
                      // Progress Bar
                      Column(
                        children: [
                          LinearProgressIndicator(
                            value: currentWordIndex / currentWords.length,
                            backgroundColor: Colors.grey[800],
                            color: Colors.blue,
                            borderRadius: BorderRadius.circular(5),
                            minHeight: 8,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Progress in ${currentWordLength}-letter words: ${((currentWordIndex / currentWords.length) * 100).toStringAsFixed(1)}%',
                            style: const TextStyle(color: Colors.white54, fontSize: 11),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            
            if (gameOver) _buildGameOver(),
          ],
        ),
      ),
    );
  }

  Widget _livesIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.2),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.red.withOpacity(0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(3, (index) {
          return Icon(
            index < lives ? Icons.favorite : Icons.favorite_border,
            color: index < lives ? Colors.red : Colors.white30,
            size: 18,
          );
        }),
      ),
    );
  }

  Widget _infoCard(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameOver() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              '🏆',
              style: TextStyle(fontSize: 80),
            ),
            const SizedBox(height: 20),
            const Text(
              'GAME OVER',
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF16213E),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.blue.withOpacity(0.3)),
              ),
              child: Column(
                children: [
                  Text(
                    'Final Score: $score',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.amber,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Level Reached: $level',
                    style: const TextStyle(
                      fontSize: 18,
                      color: Colors.blue,
                    ),
                  ),
                  Text(
                    'Word Length: $currentWordLength letters',
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.orange,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: _restartGame,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'PLAY AGAIN',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}