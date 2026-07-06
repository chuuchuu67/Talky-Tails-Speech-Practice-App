import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/constants/app_colors.dart';
import '../../services/firestore_service.dart';

class ExercisesScreen extends StatefulWidget {
  final Map<String, dynamic>? childData;

  const ExercisesScreen({super.key, this.childData});

  @override
  State<ExercisesScreen> createState() => _ExercisesScreenState();
}

class _ExercisesScreenState extends State<ExercisesScreen> {
  final FlutterTts _flutterTts = FlutterTts();
  final FirestoreService _firestoreService = FirestoreService();

  // Screen states
  String _screenState = 'category_selection';
  String _selectedCategory = '';
  int _currentQuestion = 0;
  int _score = 0;
  bool _isSaving = false;
  String? _selectedAnswer;

  // ============================================================
  // BEGINNER LEVEL - 10 Categories
  // ============================================================
  final List<Map<String, dynamic>> _beginnerCategories = [
    {
      'id': 'b_repeat',
      'icon': Icons.repeat,
      'name': 'Repeat After Me',
      'color': 0xFF5B8DEF,
      'description': 'Listen and repeat simple words',
      'questions': [
        {'question': 'Say this word: "Cat"', 'options': ['Cat', 'Dog', 'Cow', 'Duck'], 'correct': 0},
        {'question': 'Say this word: "Dog"', 'options': ['Dog', 'Cat', 'Cow', 'Duck'], 'correct': 0},
        {'question': 'Say this word: "Sun"', 'options': ['Sun', 'Dog', 'Cat', 'Cow'], 'correct': 0},
        {'question': 'Say this word: "Car"', 'options': ['Car', 'Dog', 'Cat', 'Cow'], 'correct': 0},
        {'question': 'Say this word: "Ball"', 'options': ['Ball', 'Dog', 'Cat', 'Cow'], 'correct': 0},
        {'question': 'Say this word: "Fish"', 'options': ['Fish', 'Dog', 'Cat', 'Cow'], 'correct': 0},
        {'question': 'Say this word: "Bed"', 'options': ['Bed', 'Dog', 'Cat', 'Cow'], 'correct': 0},
        {'question': 'Say this word: "Cup"', 'options': ['Cup', 'Dog', 'Cat', 'Cow'], 'correct': 0},
        {'question': 'Say this word: "Milk"', 'options': ['Milk', 'Dog', 'Cat', 'Cow'], 'correct': 0},
        {'question': 'Say this word: "Tree"', 'options': ['Tree', 'Dog', 'Cat', 'Cow'], 'correct': 0},
      ],
    },
    {
      'id': 'b_initial_sounds',
      'icon': Icons.volume_up,
      'name': 'Initial Sounds',
      'color': 0xFF4CAF50,
      'description': 'Find the word that starts with the sound',
      'questions': [
        {'question': 'Starts with "B" sound', 'options': ['Ball', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Starts with "C" sound', 'options': ['Cat', 'Dog', 'Fish', 'Ball'], 'correct': 0},
        {'question': 'Starts with "D" sound', 'options': ['Dog', 'Cat', 'Fish', 'Ball'], 'correct': 0},
        {'question': 'Starts with "M" sound', 'options': ['Milk', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Starts with "P" sound', 'options': ['Pig', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Starts with "S" sound', 'options': ['Sun', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Starts with "T" sound', 'options': ['Tree', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Starts with "R" sound', 'options': ['Run', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Starts with "L" sound', 'options': ['Log', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Starts with "F" sound', 'options': ['Fan', 'Cat', 'Dog', 'Fish'], 'correct': 0},
      ],
    },
    {
      'id': 'b_syllable_count',
      'icon': Icons.toc,
      'name': 'Syllable Count',
      'color': 0xFFFF9800,
      'description': 'How many syllables? (1-2 syllables)',
      'questions': [
        {'question': 'How many syllables in "Cat"?', 'options': ['1', '2', '3', '4'], 'correct': 0},
        {'question': 'How many syllables in "Dog"?', 'options': ['1', '2', '3', '4'], 'correct': 0},
        {'question': 'How many syllables in "Sun"?', 'options': ['1', '2', '3', '4'], 'correct': 0},
        {'question': 'How many syllables in "Ball"?', 'options': ['1', '2', '3', '4'], 'correct': 0},
        {'question': 'How many syllables in "Car"?', 'options': ['1', '2', '3', '4'], 'correct': 0},
        {'question': 'How many syllables in "Apple"?', 'options': ['2', '1', '3', '4'], 'correct': 0},
        {'question': 'How many syllables in "Happy"?', 'options': ['2', '1', '3', '4'], 'correct': 0},
        {'question': 'How many syllables in "Sunny"?', 'options': ['2', '1', '3', '4'], 'correct': 0},
        {'question': 'How many syllables in "Milk"?', 'options': ['1', '2', '3', '4'], 'correct': 0},
        {'question': 'How many syllables in "Fish"?', 'options': ['1', '2', '3', '4'], 'correct': 0},
      ],
    },
    {
      'id': 'b_listening',
      'icon': Icons.hearing,
      'name': 'Listening Comprehension',
      'color': 0xFF00BCD4,
      'description': 'Listen and choose the picture',
      'questions': [
        {'question': 'Find the word "Cat"', 'options': ['🐱', '🐶', '🐮', '🐥'], 'correct': 0},
        {'question': 'Find the word "Dog"', 'options': ['🐶', '🐱', '🐮', '🐥'], 'correct': 0},
        {'question': 'Find the word "Fish"', 'options': ['🐟', '🐱', '🐶', '🐮'], 'correct': 0},
        {'question': 'Find the word "Bird"', 'options': ['🐦', '🐱', '🐶', '🐟'], 'correct': 0},
        {'question': 'Find the word "Cow"', 'options': ['🐮', '🐱', '🐶', '🐥'], 'correct': 0},
        {'question': 'Find the word "Apple"', 'options': ['🍎', '🍌', '🍇', '🍊'], 'correct': 0},
        {'question': 'Find the word "Sun"', 'options': ['☀️', '⭐', '🌙', '🌈'], 'correct': 0},
        {'question': 'Find the word "Star"', 'options': ['⭐', '☀️', '🌙', '🌈'], 'correct': 0},
        {'question': 'Find the word "Moon"', 'options': ['🌙', '⭐', '☀️', '🌈'], 'correct': 0},
        {'question': 'Find the word "Rain"', 'options': ['🌧️', '⭐', '☀️', '🌈'], 'correct': 0},
      ],
    },
    {
      'id': 'b_blending',
      'icon': Icons.merge_type,
      'name': 'Blending Sounds',
      'color': 0xFFF44336,
      'description': 'Combine sounds to make a word',
      'questions': [
        {'question': 'Blend: C-A-T', 'options': ['Cat', 'Dog', 'Cow', 'Duck'], 'correct': 0},
        {'question': 'Blend: D-O-G', 'options': ['Dog', 'Cat', 'Cow', 'Duck'], 'correct': 0},
        {'question': 'Blend: S-U-N', 'options': ['Sun', 'Dog', 'Cat', 'Cow'], 'correct': 0},
        {'question': 'Blend: B-ALL', 'options': ['Ball', 'Dog', 'Cat', 'Cow'], 'correct': 0},
        {'question': 'Blend: C-AR', 'options': ['Car', 'Dog', 'Cat', 'Cow'], 'correct': 0},
        {'question': 'Blend: F-ISH', 'options': ['Fish', 'Dog', 'Cat', 'Cow'], 'correct': 0},
        {'question': 'Blend: B-ED', 'options': ['Bed', 'Dog', 'Cat', 'Cow'], 'correct': 0},
        {'question': 'Blend: C-UP', 'options': ['Cup', 'Dog', 'Cat', 'Cow'], 'correct': 0},
        {'question': 'Blend: M-ILK', 'options': ['Milk', 'Dog', 'Cat', 'Cow'], 'correct': 0},
        {'question': 'Blend: T-REE', 'options': ['Tree', 'Dog', 'Cat', 'Cow'], 'correct': 0},
      ],
    },
    {
      'id': 'b_minimal_pairs',
      'icon': Icons.compare_arrows,
      'name': 'Minimal Pairs',
      'color': 0xFF9C27B0,
      'description': 'Which word did you hear?',
      'questions': [
        {'question': 'Did you hear "bat" or "pat"?', 'options': ['Bat', 'Pat', 'Cat', 'Dog'], 'correct': 0},
        {'question': 'Did you hear "big" or "pig"?', 'options': ['Big', 'Pig', 'Dog', 'Cat'], 'correct': 0},
        {'question': 'Did you hear "cap" or "gap"?', 'options': ['Cap', 'Gap', 'Cat', 'Dog'], 'correct': 0},
        {'question': 'Did you hear "fan" or "van"?', 'options': ['Fan', 'Van', 'Cat', 'Dog'], 'correct': 0},
        {'question': 'Did you hear "tap" or "dap"?', 'options': ['Tap', 'Dap', 'Cat', 'Dog'], 'correct': 0},
        {'question': 'Did you hear "mat" or "pat"?', 'options': ['Mat', 'Pat', 'Cat', 'Dog'], 'correct': 0},
        {'question': 'Did you hear "bet" or "pet"?', 'options': ['Bet', 'Pet', 'Cat', 'Dog'], 'correct': 0},
        {'question': 'Did you hear "cup" or "gup"?', 'options': ['Cup', 'Gup', 'Cat', 'Dog'], 'correct': 0},
        {'question': 'Did you hear "pin" or "bin"?', 'options': ['Pin', 'Bin', 'Cat', 'Dog'], 'correct': 0},
        {'question': 'Did you hear "tin" or "din"?', 'options': ['Tin', 'Din', 'Cat', 'Dog'], 'correct': 0},
      ],
    },
    {
      'id': 'b_final_sounds',
      'icon': Icons.hearing,
      'name': 'Final Sounds',
      'color': 0xFF8BC34A,
      'description': 'What sound does the word end with?',
      'questions': [
        {'question': 'Ends with "T" sound: "Cat"', 'options': ['T', 'K', 'P', 'N'], 'correct': 0},
        {'question': 'Ends with "G" sound: "Dog"', 'options': ['G', 'T', 'K', 'P'], 'correct': 0},
        {'question': 'Ends with "SH" sound: "Fish"', 'options': ['SH', 'T', 'K', 'P'], 'correct': 0},
        {'question': 'Ends with "L" sound: "Ball"', 'options': ['L', 'T', 'K', 'P'], 'correct': 0},
        {'question': 'Ends with "N" sound: "Sun"', 'options': ['N', 'T', 'K', 'P'], 'correct': 0},
        {'question': 'Ends with "P" sound: "Cup"', 'options': ['P', 'T', 'K', 'N'], 'correct': 0},
        {'question': 'Ends with "K" sound: "Book"', 'options': ['K', 'T', 'P', 'N'], 'correct': 0},
        {'question': 'Ends with "D" sound: "Red"', 'options': ['D', 'T', 'K', 'P'], 'correct': 0},
        {'question': 'Ends with "M" sound: "Mum"', 'options': ['M', 'T', 'K', 'P'], 'correct': 0},
        {'question': 'Ends with "X" sound: "Fox"', 'options': ['X', 'T', 'K', 'P'], 'correct': 0},
      ],
    },
    {
      'id': 'b_rhyming',
      'icon': Icons.abc,
      'name': 'Rhyming Words',
      'color': 0xFFFF5722,
      'description': 'Which word rhymes?',
      'questions': [
        {'question': 'Rhymes with "Cat"', 'options': ['Hat', 'Dog', 'Fish', 'Tree'], 'correct': 0},
        {'question': 'Rhymes with "Dog"', 'options': ['Log', 'Cat', 'Fish', 'Tree'], 'correct': 0},
        {'question': 'Rhymes with "Sun"', 'options': ['Run', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Rhymes with "Book"', 'options': ['Cook', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Rhymes with "Car"', 'options': ['Star', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Rhymes with "Tree"', 'options': ['Bee', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Rhymes with "Boat"', 'options': ['Coat', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Rhymes with "Fly"', 'options': ['Sky', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Rhymes with "Bed"', 'options': ['Red', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Rhymes with "Fox"', 'options': ['Box', 'Cat', 'Dog', 'Fish'], 'correct': 0},
      ],
    },
    {
      'id': 'b_sound_substitution',
      'icon': Icons.swap_horiz,
      'name': 'Sound Substitution',
      'color': 0xFF673AB7,
      'description': 'Change one sound to make a new word',
      'questions': [
        {'question': 'Change "B" in "Bat" to "C"', 'options': ['Cat', 'Bat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Change "D" in "Dog" to "L"', 'options': ['Log', 'Dog', 'Cat', 'Fish'], 'correct': 0},
        {'question': 'Change "F" in "Fish" to "D"', 'options': ['Dish', 'Fish', 'Cat', 'Dog'], 'correct': 0},
        {'question': 'Change "C" in "Cat" to "H"', 'options': ['Hat', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Change "S" in "Sun" to "R"', 'options': ['Run', 'Sun', 'Cat', 'Dog'], 'correct': 0},
        {'question': 'Change "B" in "Big" to "P"', 'options': ['Pig', 'Big', 'Cat', 'Dog'], 'correct': 0},
        {'question': 'Change "M" in "Milk" to "S"', 'options': ['Silk', 'Milk', 'Cat', 'Dog'], 'correct': 0},
        {'question': 'Change "T" in "Tree" to "B"', 'options': ['Bee', 'Tree', 'Cat', 'Dog'], 'correct': 0},
        {'question': 'Change "R" in "Red" to "B"', 'options': ['Bed', 'Red', 'Cat', 'Dog'], 'correct': 0},
        {'question': 'Change "F" in "Fox" to "B"', 'options': ['Box', 'Fox', 'Cat', 'Dog'], 'correct': 0},
      ],
    },
    {
      'id': 'b_word_families',
      'icon': Icons.family_restroom,
      'name': 'Word Families',
      'color': 0xFFE91E63,
      'description': 'Find the word in the same family',
      'questions': [
        {'question': 'Which word belongs to the "at" family?', 'options': ['Cat', 'Dog', 'Fish', 'Tree'], 'correct': 0},
        {'question': 'Which word belongs to the "og" family?', 'options': ['Dog', 'Cat', 'Fish', 'Tree'], 'correct': 0},
        {'question': 'Which word belongs to the "un" family?', 'options': ['Sun', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Which word belongs to the "all" family?', 'options': ['Ball', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Which word belongs to the "ar" family?', 'options': ['Car', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Which word belongs to the "ish" family?', 'options': ['Fish', 'Cat', 'Dog', 'Ball'], 'correct': 0},
        {'question': 'Which word belongs to the "ed" family?', 'options': ['Bed', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Which word belongs to the "up" family?', 'options': ['Cup', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Which word belongs to the "ilk" family?', 'options': ['Milk', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Which word belongs to the "ee" family?', 'options': ['Tree', 'Cat', 'Dog', 'Fish'], 'correct': 0},
      ],
    },
  ];

  // ============================================================
  // INTERMEDIATE LEVEL - 10 Categories
  // ============================================================
  final List<Map<String, dynamic>> _intermediateCategories = [
    {
      'id': 'i_repeat',
      'icon': Icons.repeat,
      'name': 'Repeat After Me',
      'color': 0xFF5B8DEF,
      'description': 'Listen and repeat longer words',
      'questions': [
        {'question': 'Say this word: "Elephant"', 'options': ['Elephant', 'Dog', 'Cat', 'Fish'], 'correct': 0},
        {'question': 'Say this word: "Banana"', 'options': ['Banana', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Say this word: "Beautiful"', 'options': ['Beautiful', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Say this word: "Animal"', 'options': ['Animal', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Say this word: "Family"', 'options': ['Family', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Say this word: "Rainbow"', 'options': ['Rainbow', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Say this word: "Pencil"', 'options': ['Pencil', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Say this word: "Garden"', 'options': ['Garden', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Say this word: "Purple"', 'options': ['Purple', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Say this word: "Window"', 'options': ['Window', 'Cat', 'Dog', 'Fish'], 'correct': 0},
      ],
    },
    {
      'id': 'i_initial_sounds',
      'icon': Icons.volume_up,
      'name': 'Initial Sounds',
      'color': 0xFF4CAF50,
      'description': 'Find the word that starts with the sound',
      'questions': [
        {'question': 'Starts with "CH" sound', 'options': ['Chair', 'Dog', 'Cat', 'Fish'], 'correct': 0},
        {'question': 'Starts with "SH" sound', 'options': ['Ship', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Starts with "TH" sound', 'options': ['Think', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Starts with "WH" sound', 'options': ['What', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Starts with "PL" sound', 'options': ['Play', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Starts with "GR" sound', 'options': ['Green', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Starts with "BR" sound', 'options': ['Brown', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Starts with "CL" sound', 'options': ['Clean', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Starts with "SP" sound', 'options': ['Spider', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Starts with "ST" sound', 'options': ['Star', 'Cat', 'Dog', 'Fish'], 'correct': 0},
      ],
    },
    {
      'id': 'i_syllable_count',
      'icon': Icons.toc,
      'name': 'Syllable Count',
      'color': 0xFFFF9800,
      'description': 'How many syllables? (2-3 syllables)',
      'questions': [
        {'question': 'How many syllables in "Apple"?', 'options': ['2', '1', '3', '4'], 'correct': 0},
        {'question': 'How many syllables in "Banana"?', 'options': ['3', '1', '2', '4'], 'correct': 0},
        {'question': 'How many syllables in "Elephant"?', 'options': ['3', '1', '2', '4'], 'correct': 0},
        {'question': 'How many syllables in "Happy"?', 'options': ['2', '1', '3', '4'], 'correct': 0},
        {'question': 'How many syllables in "Family"?', 'options': ['3', '1', '2', '4'], 'correct': 0},
        {'question': 'How many syllables in "Rainbow"?', 'options': ['2', '1', '3', '4'], 'correct': 0},
        {'question': 'How many syllables in "Garden"?', 'options': ['2', '1', '3', '4'], 'correct': 0},
        {'question': 'How many syllables in "Purple"?', 'options': ['2', '1', '3', '4'], 'correct': 0},
        {'question': 'How many syllables in "Window"?', 'options': ['2', '1', '3', '4'], 'correct': 0},
        {'question': 'How many syllables in "Pencil"?', 'options': ['2', '1', '3', '4'], 'correct': 0},
      ],
    },
    {
      'id': 'i_blends',
      'icon': Icons.merge_type,
      'name': 'Blends Practice',
      'color': 0xFFF44336,
      'description': 'Identify the blend in the word',
      'questions': [
        {'question': 'What blend is in "Blue"?', 'options': ['BL', 'BR', 'CL', 'CR'], 'correct': 0},
        {'question': 'What blend is in "Green"?', 'options': ['GR', 'GL', 'BR', 'BL'], 'correct': 0},
        {'question': 'What blend is in "Brown"?', 'options': ['BR', 'BL', 'GR', 'GL'], 'correct': 0},
        {'question': 'What blend is in "Clean"?', 'options': ['CL', 'CR', 'BL', 'BR'], 'correct': 0},
        {'question': 'What blend is in "Crab"?', 'options': ['CR', 'CL', 'BR', 'BL'], 'correct': 0},
        {'question': 'What blend is in "Sleep"?', 'options': ['SL', 'SP', 'ST', 'SC'], 'correct': 0},
        {'question': 'What blend is in "Spider"?', 'options': ['SP', 'SL', 'ST', 'SC'], 'correct': 0},
        {'question': 'What blend is in "Star"?', 'options': ['ST', 'SP', 'SL', 'SC'], 'correct': 0},
        {'question': 'What blend is in "School"?', 'options': ['SC', 'ST', 'SP', 'SL'], 'correct': 0},
        {'question': 'What blend is in "Sled"?', 'options': ['SL', 'SP', 'ST', 'SC'], 'correct': 0},
      ],
    },
    {
      'id': 'i_word_families',
      'icon': Icons.family_restroom,
      'name': 'Word Families',
      'color': 0xFFE91E63,
      'description': 'Find the word that rhymes',
      'questions': [
        {'question': 'Rhymes with "Cat"', 'options': ['Hat', 'Dog', 'Fish', 'Tree'], 'correct': 0},
        {'question': 'Rhymes with "Dog"', 'options': ['Log', 'Cat', 'Fish', 'Tree'], 'correct': 0},
        {'question': 'Rhymes with "Sun"', 'options': ['Run', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Rhymes with "Book"', 'options': ['Cook', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Rhymes with "Car"', 'options': ['Star', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Rhymes with "Tree"', 'options': ['Bee', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Rhymes with "Boat"', 'options': ['Coat', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Rhymes with "Fly"', 'options': ['Sky', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Rhymes with "Bed"', 'options': ['Red', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Rhymes with "Fox"', 'options': ['Box', 'Cat', 'Dog', 'Fish'], 'correct': 0},
      ],
    },
    {
      'id': 'i_listening',
      'icon': Icons.hearing,
      'name': 'Listening Comprehension',
      'color': 0xFF00BCD4,
      'description': 'Listen and choose the picture',
      'questions': [
        {'question': 'Find the word "Elephant"', 'options': ['🐘', '🐱', '🐶', '🐟'], 'correct': 0},
        {'question': 'Find the word "Banana"', 'options': ['🍌', '🍎', '🍇', '🍊'], 'correct': 0},
        {'question': 'Find the word "Rainbow"', 'options': ['🌈', '☀️', '⭐', '🌙'], 'correct': 0},
        {'question': 'Find the word "Pencil"', 'options': ['✏️', '📚', '📝', '📖'], 'correct': 0},
        {'question': 'Find the word "Garden"', 'options': ['🌻', '🌸', '🌹', '🌺'], 'correct': 0},
        {'question': 'Find the word "Window"', 'options': ['🪟', '🚪', '🛏️', '🪑'], 'correct': 0},
        {'question': 'Find the word "Purple"', 'options': ['💜', '💙', '💚', '💛'], 'correct': 0},
        {'question': 'Find the word "Family"', 'options': ['👨‍👩‍👦', '👤', '👥', '👪'], 'correct': 0},
        {'question': 'Find the word "Beautiful"', 'options': ['🌸', '🌟', '💫', '✨'], 'correct': 0},
        {'question': 'Find the word "Animal"', 'options': ['🐾', '🐾', '🐾', '🐾'], 'correct': 0},
      ],
    },
    {
      'id': 'i_minimal_pairs',
      'icon': Icons.compare_arrows,
      'name': 'Minimal Pairs',
      'color': 0xFF9C27B0,
      'description': 'Which word did you hear?',
      'questions': [
        {'question': 'Did you hear "ship" or "sheep"?', 'options': ['Ship', 'Sheep', 'Cat', 'Dog'], 'correct': 0},
        {'question': 'Did you hear "chip" or "cheap"?', 'options': ['Chip', 'Cheap', 'Cat', 'Dog'], 'correct': 0},
        {'question': 'Did you hear "pin" or "pen"?', 'options': ['Pin', 'Pen', 'Cat', 'Dog'], 'correct': 0},
        {'question': 'Did you hear "tin" or "ten"?', 'options': ['Tin', 'Ten', 'Cat', 'Dog'], 'correct': 0},
        {'question': 'Did you hear "bin" or "been"?', 'options': ['Bin', 'Been', 'Cat', 'Dog'], 'correct': 0},
        {'question': 'Did you hear "fit" or "feet"?', 'options': ['Fit', 'Feet', 'Cat', 'Dog'], 'correct': 0},
        {'question': 'Did you hear "sit" or "seat"?', 'options': ['Sit', 'Seat', 'Cat', 'Dog'], 'correct': 0},
        {'question': 'Did you hear "hit" or "heat"?', 'options': ['Hit', 'Heat', 'Cat', 'Dog'], 'correct': 0},
        {'question': 'Did you hear "bit" or "beat"?', 'options': ['Bit', 'Beat', 'Cat', 'Dog'], 'correct': 0},
        {'question': 'Did you hear "pit" or "peat"?', 'options': ['Pit', 'Peat', 'Cat', 'Dog'], 'correct': 0},
      ],
    },
    {
      'id': 'i_sound_substitution',
      'icon': Icons.swap_horiz,
      'name': 'Sound Substitution',
      'color': 0xFF673AB7,
      'description': 'Change one sound to make a new word',
      'questions': [
        {'question': 'Change "B" in "Bat" to "C"', 'options': ['Cat', 'Bat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Change "D" in "Dog" to "L"', 'options': ['Log', 'Dog', 'Cat', 'Fish'], 'correct': 0},
        {'question': 'Change "F" in "Fish" to "D"', 'options': ['Dish', 'Fish', 'Cat', 'Dog'], 'correct': 0},
        {'question': 'Change "C" in "Cat" to "H"', 'options': ['Hat', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Change "S" in "Sun" to "R"', 'options': ['Run', 'Sun', 'Cat', 'Dog'], 'correct': 0},
        {'question': 'Change "B" in "Big" to "P"', 'options': ['Pig', 'Big', 'Cat', 'Dog'], 'correct': 0},
        {'question': 'Change "M" in "Milk" to "S"', 'options': ['Silk', 'Milk', 'Cat', 'Dog'], 'correct': 0},
        {'question': 'Change "T" in "Tree" to "B"', 'options': ['Bee', 'Tree', 'Cat', 'Dog'], 'correct': 0},
        {'question': 'Change "R" in "Red" to "B"', 'options': ['Bed', 'Red', 'Cat', 'Dog'], 'correct': 0},
        {'question': 'Change "F" in "Fox" to "B"', 'options': ['Box', 'Fox', 'Cat', 'Dog'], 'correct': 0},
      ],
    },
    {
      'id': 'i_rhyming',
      'icon': Icons.abc,
      'name': 'Rhyming Words',
      'color': 0xFFFF5722,
      'description': 'Which word rhymes?',
      'questions': [
        {'question': 'Rhymes with "Cat"', 'options': ['Hat', 'Dog', 'Fish', 'Tree'], 'correct': 0},
        {'question': 'Rhymes with "Dog"', 'options': ['Log', 'Cat', 'Fish', 'Tree'], 'correct': 0},
        {'question': 'Rhymes with "Sun"', 'options': ['Run', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Rhymes with "Book"', 'options': ['Cook', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Rhymes with "Car"', 'options': ['Star', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Rhymes with "Tree"', 'options': ['Bee', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Rhymes with "Boat"', 'options': ['Coat', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Rhymes with "Fly"', 'options': ['Sky', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Rhymes with "Bed"', 'options': ['Red', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Rhymes with "Fox"', 'options': ['Box', 'Cat', 'Dog', 'Fish'], 'correct': 0},
      ],
    },
    {
      'id': 'i_multi_syllable',
      'icon': Icons.text_fields,
      'name': 'Multi-syllable Words',
      'color': 0xFF795548,
      'description': 'Practice saying longer words',
      'questions': [
        {'question': 'Say this word: "Elephant"', 'options': ['Elephant', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Say this word: "Beautiful"', 'options': ['Beautiful', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Say this word: "Animal"', 'options': ['Animal', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Say this word: "Family"', 'options': ['Family', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Say this word: "Rainbow"', 'options': ['Rainbow', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Say this word: "Pencil"', 'options': ['Pencil', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Say this word: "Garden"', 'options': ['Garden', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Say this word: "Purple"', 'options': ['Purple', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Say this word: "Window"', 'options': ['Window', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Say this word: "Beautiful"', 'options': ['Beautiful', 'Cat', 'Dog', 'Fish'], 'correct': 0},
      ],
    },
  ];

  // ============================================================
  // ADVANCED LEVEL - 10 Categories
  // ============================================================
  final List<Map<String, dynamic>> _advancedCategories = [
    {
      'id': 'a_repeat',
      'icon': Icons.repeat,
      'name': 'Repeat After Me',
      'color': 0xFF5B8DEF,
      'description': 'Listen and repeat complex words',
      'questions': [
        {'question': 'Say this word: "Elephant"', 'options': ['Elephant', 'Dog', 'Cat', 'Fish'], 'correct': 0},
        {'question': 'Say this word: "Beautiful"', 'options': ['Beautiful', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Say this word: "Animal"', 'options': ['Animal', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Say this word: "Family"', 'options': ['Family', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Say this word: "Rainbow"', 'options': ['Rainbow', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Say this word: "Pencil"', 'options': ['Pencil', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Say this word: "Garden"', 'options': ['Garden', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Say this word: "Purple"', 'options': ['Purple', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Say this word: "Window"', 'options': ['Window', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Say this word: "Beautiful"', 'options': ['Beautiful', 'Cat', 'Dog', 'Fish'], 'correct': 0},
      ],
    },
    {
      'id': 'a_phonics',
      'icon': Icons.text_fields,
      'name': 'Phonics Practice',
      'color': 0xFFFF9800,
      'description': 'Identify the sound pattern',
      'questions': [
        {'question': 'What sound does "AI" make?', 'options': ['"A"', '"E"', '"I"', '"O"'], 'correct': 0},
        {'question': 'What sound does "EA" make?', 'options': ['"E"', '"A"', '"I"', '"O"'], 'correct': 0},
        {'question': 'What sound does "OU" make?', 'options': ['"O"', '"A"', '"E"', '"I"'], 'correct': 0},
        {'question': 'What sound does "IE" make?', 'options': ['"I"', '"A"', '"E"', '"O"'], 'correct': 0},
        {'question': 'What sound does "CH" make?', 'options': ['"Ch"', '"Sh"', '"Th"', '"Wh"'], 'correct': 0},
        {'question': 'What sound does "SH" make?', 'options': ['"Sh"', '"Ch"', '"Th"', '"Wh"'], 'correct': 0},
        {'question': 'What sound does "TH" make?', 'options': ['"Th"', '"Ch"', '"Sh"', '"Wh"'], 'correct': 0},
        {'question': 'What sound does "WH" make?', 'options': ['"Wh"', '"Ch"', '"Sh"', '"Th"'], 'correct': 0},
        {'question': 'What sound does "PH" make?', 'options': ['"F"', '"P"', '"H"', '"Ph"'], 'correct': 0},
        {'question': 'What sound does "CK" make?', 'options': ['"K"', '"C"', '"CK"', '"Ch"'], 'correct': 0},
      ],
    },
    {
      'id': 'a_blends',
      'icon': Icons.merge_type,
      'name': 'Advanced Blends',
      'color': 0xFFF44336,
      'description': 'Identify the blend in the word',
      'questions': [
        {'question': 'What blend is in "Spring"?', 'options': ['SP', 'PR', 'ING', 'NG'], 'correct': 0},
        {'question': 'What blend is in "Scratch"?', 'options': ['SCR', 'SC', 'ST', 'STR'], 'correct': 0},
        {'question': 'What blend is in "Splash"?', 'options': ['SPL', 'SP', 'PL', 'SH'], 'correct': 0},
        {'question': 'What blend is in "Strong"?', 'options': ['STR', 'ST', 'TR', 'ONG'], 'correct': 0},
        {'question': 'What blend is in "Crisp"?', 'options': ['CR', 'IS', 'SP', 'P'], 'correct': 0},
        {'question': 'What blend is in "Drink"?', 'options': ['DR', 'IN', 'NK', 'K'], 'correct': 0},
        {'question': 'What blend is in "Crawl"?', 'options': ['CR', 'AW', 'WL', 'L'], 'correct': 0},
        {'question': 'What blend is in "Scream"?', 'options': ['SCR', 'SC', 'CR', 'CRE'], 'correct': 0},
        {'question': 'What blend is in "Twist"?', 'options': ['TW', 'WI', 'IS', 'ST'], 'correct': 0},
        {'question': 'What blend is in "Scrunch"?', 'options': ['SCR', 'CR', 'UN', 'NCH'], 'correct': 0},
      ],
    },
    {
      'id': 'a_syllable_count',
      'icon': Icons.toc,
      'name': 'Syllable Count',
      'color': 0xFFFF9800,
      'description': 'How many syllables? (3-4 syllables)',
      'questions': [
        {'question': 'How many syllables in "Elephant"?', 'options': ['3', '2', '4', '5'], 'correct': 0},
        {'question': 'How many syllables in "Beautiful"?', 'options': ['3', '2', '4', '5'], 'correct': 0},
        {'question': 'How many syllables in "Animal"?', 'options': ['3', '2', '4', '5'], 'correct': 0},
        {'question': 'How many syllables in "Family"?', 'options': ['3', '2', '4', '5'], 'correct': 0},
        {'question': 'How many syllables in "Rainbow"?', 'options': ['2', '3', '4', '5'], 'correct': 0},
        {'question': 'How many syllables in "Pencil"?', 'options': ['2', '3', '4', '5'], 'correct': 0},
        {'question': 'How many syllables in "Garden"?', 'options': ['2', '3', '4', '5'], 'correct': 0},
        {'question': 'How many syllables in "Purple"?', 'options': ['2', '3', '4', '5'], 'correct': 0},
        {'question': 'How many syllables in "Window"?', 'options': ['2', '3', '4', '5'], 'correct': 0},
        {'question': 'How many syllables in "Beautiful"?', 'options': ['3', '2', '4', '5'], 'correct': 0},
      ],
    },
    {
      'id': 'a_word_families',
      'icon': Icons.family_restroom,
      'name': 'Word Families',
      'color': 0xFFE91E63,
      'description': 'Find the word that rhymes',
      'questions': [
        {'question': 'Rhymes with "Cat"', 'options': ['Hat', 'Dog', 'Fish', 'Tree'], 'correct': 0},
        {'question': 'Rhymes with "Dog"', 'options': ['Log', 'Cat', 'Fish', 'Tree'], 'correct': 0},
        {'question': 'Rhymes with "Sun"', 'options': ['Run', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Rhymes with "Book"', 'options': ['Cook', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Rhymes with "Car"', 'options': ['Star', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Rhymes with "Tree"', 'options': ['Bee', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Rhymes with "Boat"', 'options': ['Coat', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Rhymes with "Fly"', 'options': ['Sky', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Rhymes with "Bed"', 'options': ['Red', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Rhymes with "Fox"', 'options': ['Box', 'Cat', 'Dog', 'Fish'], 'correct': 0},
      ],
    },
    {
      'id': 'a_listening',
      'icon': Icons.hearing,
      'name': 'Listening Comprehension',
      'color': 0xFF00BCD4,
      'description': 'Listen and choose the picture',
      'questions': [
        {'question': 'Find the word "Elephant"', 'options': ['🐘', '🐱', '🐶', '🐟'], 'correct': 0},
        {'question': 'Find the word "Beautiful"', 'options': ['🌸', '🌟', '💫', '✨'], 'correct': 0},
        {'question': 'Find the word "Animal"', 'options': ['🐾', '🐾', '🐾', '🐾'], 'correct': 0},
        {'question': 'Find the word "Family"', 'options': ['👨‍👩‍👦', '👤', '👥', '👪'], 'correct': 0},
        {'question': 'Find the word "Rainbow"', 'options': ['🌈', '☀️', '⭐', '🌙'], 'correct': 0},
        {'question': 'Find the word "Pencil"', 'options': ['✏️', '📚', '📝', '📖'], 'correct': 0},
        {'question': 'Find the word "Garden"', 'options': ['🌻', '🌸', '🌹', '🌺'], 'correct': 0},
        {'question': 'Find the word "Purple"', 'options': ['💜', '💙', '💚', '💛'], 'correct': 0},
        {'question': 'Find the word "Window"', 'options': ['🪟', '🚪', '🛏️', '🪑'], 'correct': 0},
        {'question': 'Find the word "Beautiful"', 'options': ['🌸', '🌟', '💫', '✨'], 'correct': 0},
      ],
    },
    {
      'id': 'a_minimal_pairs',
      'icon': Icons.compare_arrows,
      'name': 'Minimal Pairs',
      'color': 0xFF9C27B0,
      'description': 'Which word did you hear?',
      'questions': [
        {'question': 'Did you hear "ship" or "sheep"?', 'options': ['Ship', 'Sheep', 'Cat', 'Dog'], 'correct': 0},
        {'question': 'Did you hear "chip" or "cheap"?', 'options': ['Chip', 'Cheap', 'Cat', 'Dog'], 'correct': 0},
        {'question': 'Did you hear "pin" or "pen"?', 'options': ['Pin', 'Pen', 'Cat', 'Dog'], 'correct': 0},
        {'question': 'Did you hear "tin" or "ten"?', 'options': ['Tin', 'Ten', 'Cat', 'Dog'], 'correct': 0},
        {'question': 'Did you hear "bin" or "been"?', 'options': ['Bin', 'Been', 'Cat', 'Dog'], 'correct': 0},
        {'question': 'Did you hear "fit" or "feet"?', 'options': ['Fit', 'Feet', 'Cat', 'Dog'], 'correct': 0},
        {'question': 'Did you hear "sit" or "seat"?', 'options': ['Sit', 'Seat', 'Cat', 'Dog'], 'correct': 0},
        {'question': 'Did you hear "hit" or "heat"?', 'options': ['Hit', 'Heat', 'Cat', 'Dog'], 'correct': 0},
        {'question': 'Did you hear "bit" or "beat"?', 'options': ['Bit', 'Beat', 'Cat', 'Dog'], 'correct': 0},
        {'question': 'Did you hear "pit" or "peat"?', 'options': ['Pit', 'Peat', 'Cat', 'Dog'], 'correct': 0},
      ],
    },
    {
      'id': 'a_sound_substitution',
      'icon': Icons.swap_horiz,
      'name': 'Sound Substitution',
      'color': 0xFF673AB7,
      'description': 'Change one sound to make a new word',
      'questions': [
        {'question': 'Change "B" in "Bat" to "C"', 'options': ['Cat', 'Bat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Change "D" in "Dog" to "L"', 'options': ['Log', 'Dog', 'Cat', 'Fish'], 'correct': 0},
        {'question': 'Change "F" in "Fish" to "D"', 'options': ['Dish', 'Fish', 'Cat', 'Dog'], 'correct': 0},
        {'question': 'Change "C" in "Cat" to "H"', 'options': ['Hat', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Change "S" in "Sun" to "R"', 'options': ['Run', 'Sun', 'Cat', 'Dog'], 'correct': 0},
        {'question': 'Change "B" in "Big" to "P"', 'options': ['Pig', 'Big', 'Cat', 'Dog'], 'correct': 0},
        {'question': 'Change "M" in "Milk" to "S"', 'options': ['Silk', 'Milk', 'Cat', 'Dog'], 'correct': 0},
        {'question': 'Change "T" in "Tree" to "B"', 'options': ['Bee', 'Tree', 'Cat', 'Dog'], 'correct': 0},
        {'question': 'Change "R" in "Red" to "B"', 'options': ['Bed', 'Red', 'Cat', 'Dog'], 'correct': 0},
        {'question': 'Change "F" in "Fox" to "B"', 'options': ['Box', 'Fox', 'Cat', 'Dog'], 'correct': 0},
      ],
    },
    {
      'id': 'a_rhyming',
      'icon': Icons.abc,
      'name': 'Rhyming Words',
      'color': 0xFFFF5722,
      'description': 'Which word rhymes?',
      'questions': [
        {'question': 'Rhymes with "Cat"', 'options': ['Hat', 'Dog', 'Fish', 'Tree'], 'correct': 0},
        {'question': 'Rhymes with "Dog"', 'options': ['Log', 'Cat', 'Fish', 'Tree'], 'correct': 0},
        {'question': 'Rhymes with "Sun"', 'options': ['Run', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Rhymes with "Book"', 'options': ['Cook', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Rhymes with "Car"', 'options': ['Star', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Rhymes with "Tree"', 'options': ['Bee', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Rhymes with "Boat"', 'options': ['Coat', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Rhymes with "Fly"', 'options': ['Sky', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Rhymes with "Bed"', 'options': ['Red', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Rhymes with "Fox"', 'options': ['Box', 'Cat', 'Dog', 'Fish'], 'correct': 0},
      ],
    },
    {
      'id': 'a_multi_syllable',
      'icon': Icons.text_fields,
      'name': 'Multi-syllable Words',
      'color': 0xFF795548,
      'description': 'Practice saying complex words',
      'questions': [
        {'question': 'Say this word: "Elephant"', 'options': ['Elephant', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Say this word: "Beautiful"', 'options': ['Beautiful', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Say this word: "Animal"', 'options': ['Animal', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Say this word: "Family"', 'options': ['Family', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Say this word: "Rainbow"', 'options': ['Rainbow', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Say this word: "Pencil"', 'options': ['Pencil', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Say this word: "Garden"', 'options': ['Garden', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Say this word: "Purple"', 'options': ['Purple', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Say this word: "Window"', 'options': ['Window', 'Cat', 'Dog', 'Fish'], 'correct': 0},
        {'question': 'Say this word: "Beautiful"', 'options': ['Beautiful', 'Cat', 'Dog', 'Fish'], 'correct': 0},
      ],
    },
  ];

  // ============================================================
  // METHODS
  // ============================================================

  List<Map<String, dynamic>> _getCategoriesForLevel(String level) {
    if (level == 'Beginner') return _beginnerCategories;
    if (level == 'Intermediate') return _intermediateCategories;
    return _advancedCategories;
  }

  void _selectCategory(Map<String, dynamic> category) {
    setState(() {
      _selectedCategory = category['id'];
      _currentQuestion = 0;
      _score = 0;
      _selectedAnswer = null;
      _screenState = 'playing';
    });
    _speakCurrentPrompt(category);
  }

  void _speakCurrentPrompt(Map<String, dynamic> category) {
    final questions = category['questions'] as List;
    final q = questions[_currentQuestion];
    final word = q['question'].replaceAll('Say this word: ', '').replaceAll('Starts with "', '').replaceAll('"', '');
    _flutterTts.speak(word);
  }

  void _handleAnswer(int index, Map<String, dynamic> category) {
    if (_selectedAnswer != null) return;

    final questions = category['questions'] as List;
    final q = questions[_currentQuestion];
    final isCorrect = index == q['correct'];

    setState(() {
      _selectedAnswer = q['options'][index];
      if (isCorrect) _score++;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isCorrect ? '✅ Great job! 🎉' : '❌ The answer was: ${q['options'][q['correct']]}',
        ),
        backgroundColor: isCorrect ? AppColors.successGreen : AppColors.errorRed,
        duration: const Duration(milliseconds: 1000),
      ),
    );

    Future.delayed(const Duration(milliseconds: 1200), () async {
      if (!mounted) return;
      if (_currentQuestion < questions.length - 1) {
        setState(() {
          _currentQuestion++;
          _selectedAnswer = null;
        });
        _speakCurrentPrompt(category);
      } else {
        setState(() => _screenState = 'completed');
        await _saveResults(category);
      }
    });
  }

  Future<void> _saveResults(Map<String, dynamic> category) async {
    final childId = widget.childData?['childId'];
    if (childId == null) return;

    final questions = category['questions'] as List;

    setState(() => _isSaving = true);
    try {
      final completionRate = (_score / questions.length) * 100;

      await _firestoreService.saveProgress(
        childId: childId,
        moduleId: 'exercise_${category['id']}',
        score: _score,
        completionRate: completionRate,
      );

      if (completionRate >= 80) {
        final alreadyHasBadge = await _firestoreService.hasBadge(childId, 'Exercise Master');
        if (!alreadyHasBadge) {
          await _firestoreService.awardBadge(
            childId: childId,
            badgeName: 'Exercise Master',
            badgeDescription: 'Scored 80% or higher on Interactive Exercises',
          );
        }
      }
    } catch (e) {
      // ignore: avoid_print
      print('Error saving exercise results: $e');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _goBackToCategories() {
    setState(() {
      _screenState = 'category_selection';
      _selectedCategory = '';
      _currentQuestion = 0;
      _score = 0;
      _selectedAnswer = null;
    });
  }

  void _resetQuiz(Map<String, dynamic> category) {
    setState(() {
      _currentQuestion = 0;
      _score = 0;
      _selectedAnswer = null;
      _screenState = 'playing';
    });
    _speakCurrentPrompt(category);
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final level = widget.childData?['learningLevel'] ?? 'Beginner';
    final categories = _getCategoriesForLevel(level);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _screenState == 'category_selection'
              ? 'Interactive Exercises • $level'
              : _selectedCategory.replaceAll('_', ' ').toUpperCase(),
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        actions: [
          if (_screenState != 'category_selection')
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: _goBackToCategories,
            ),
        ],
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/bg_dashboard.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: _screenState == 'category_selection'
                ? _buildCategorySelection(categories)
                : _screenState == 'completed'
                ? _buildCompletionScreen()
                : _buildQuestionScreen(),
          ),
        ),
      ),
    );
  }

  Widget _buildCategorySelection(List<Map<String, dynamic>> categories) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Choose an Exercise 🎯',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Select a category to practice your speech skills',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 24),
        Expanded(
          child: GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.1,
            children: categories.map((category) {
              final color = Color(category['color'] as int);
              return GestureDetector(
                onTap: () => _selectCategory(category),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.85),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        category['icon'] as IconData,
                        size: 36,
                        color: color,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        category['name'] as String,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: color,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        category['description'] as String,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w400,
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildQuestionScreen() {
    final level = widget.childData?['learningLevel'] ?? 'Beginner';
    final categories = _getCategoriesForLevel(level);
    final category = categories.firstWhere((c) => c['id'] == _selectedCategory);
    final questions = category['questions'] as List;
    final q = questions[_currentQuestion];
    final progress = ((_currentQuestion + 1) / questions.length) * 100;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${_currentQuestion + 1} of ${questions.length}',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
            Text(
              '⭐ $_score',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryBlue,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: progress / 100,
            backgroundColor: AppColors.borderGrey,
            color: AppColors.primaryBlue,
            minHeight: 6,
          ),
        ),
        const SizedBox(height: 24),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(category['color'] as int),
                Color(category['color'] as int).withOpacity(0.7),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Text(
                q['question'] as String,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              IconButton(
                icon: const Icon(Icons.volume_up, color: Colors.white, size: 32),
                onPressed: () => _flutterTts.speak(q['question']),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Choose your answer:',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        ...List.generate(q['options'].length, (index) {
          final option = q['options'][index];
          final isSelected = _selectedAnswer == option;
          final isCorrect = index == q['correct'];
          Color cardColor = Colors.white;
          if (isSelected) {
            cardColor = isCorrect ? AppColors.successGreen : AppColors.errorRed;
          }

          return GestureDetector(
            onTap: _selectedAnswer == null ? () => _handleAnswer(index, category) : null,
            child: Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isSelected ? cardColor.withOpacity(0.08) : Colors.white.withOpacity(0.85),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? cardColor : AppColors.borderGrey,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: isSelected ? cardColor : AppColors.borderGrey,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        String.fromCharCode(65 + index),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: isSelected ? Colors.white : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      option.toString(),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: isSelected ? cardColor : AppColors.textPrimary,
                      ),
                    ),
                  ),
                  if (isSelected)
                    Icon(
                      isCorrect ? Icons.check_circle : Icons.cancel,
                      color: isCorrect ? AppColors.successGreen : AppColors.errorRed,
                      size: 22,
                    ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildCompletionScreen() {
    final level = widget.childData?['learningLevel'] ?? 'Beginner';
    final categories = _getCategoriesForLevel(level);
    final category = categories.firstWhere((c) => c['id'] == _selectedCategory);
    final questions = category['questions'] as List;
    final percentage = (_score / questions.length) * 100;

    String message = '';
    String emoji = '';
    Color color = AppColors.primaryBlue;

    if (percentage >= 80) {
      message = '🌟 Amazing speech practice!';
      emoji = '🌟';
      color = AppColors.warningOrange;
    } else if (percentage >= 60) {
      message = '💪 Good job! Keep practicing your speech!';
      emoji = '💪';
      color = AppColors.successGreen;
    } else {
      message = '📚 Keep practicing! You\'ll improve your speech!';
      emoji = '📚';
      color = AppColors.primaryBlue;
    }

    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 64)),
            const SizedBox(height: 16),
            const Text(
              '🎉 Exercise Complete!',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              decoration: BoxDecoration(
                color: color.withOpacity(0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: color.withOpacity(0.2)),
              ),
              child: Column(
                children: [
                  Text(
                    '$_score/${questions.length}',
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.w800,
                      color: color,
                    ),
                  ),
                  Text(
                    '${percentage.round()}%',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
            if (_isSaving) ...[
              const SizedBox(height: 16),
              const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
            ],
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _resetQuiz(category),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.primaryBlue, width: 1.5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text(
                      '🔄 Try Again',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: PrimaryButton(
                    text: '📋 More Exercises',
                    onPressed: _goBackToCategories,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}