import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../../core/constants/app_colors.dart';

class AudioPronunciationScreen extends StatefulWidget {
  const AudioPronunciationScreen({super.key});

  @override
  State<AudioPronunciationScreen> createState() => _AudioPronunciationScreenState();
}

class _AudioPronunciationScreenState extends State<AudioPronunciationScreen> {
  String _selectedCategory = 'Animals';
  int _currentWordIndex = 0;
  bool _isPlaying = false;
  bool _isFavorite = false;

  final FlutterTts _flutterTts = FlutterTts();

  final List<String> _categories = ['Animals', 'Food', 'Colors', 'Numbers', 'Body Parts', 'Clothes', 'Weather', 'Family'];

  final Map<String, List<Map<String, dynamic>>> _words = {
    'Animals': [
      {'word': 'Cat', 'description': 'A small furry animal that says meow', 'emoji': '🐱'},
      {'word': 'Dog', 'description': 'A loyal animal that says woof', 'emoji': '🐶'},
      {'word': 'Elephant', 'description': 'A large animal with a long trunk', 'emoji': '🐘'},
      {'word': 'Lion', 'description': 'A big cat known as the king of the jungle', 'emoji': '🦁'},
      {'word': 'Tiger', 'description': 'A large cat with orange and black stripes', 'emoji': '🐯'},
    ],
    'Food': [
      {'word': 'Apple', 'description': 'A round red or green fruit', 'emoji': '🍎'},
      {'word': 'Banana', 'description': 'A yellow fruit that is long and curved', 'emoji': '🍌'},
      {'word': 'Bread', 'description': 'A food made from flour and water', 'emoji': '🍞'},
      {'word': 'Milk', 'description': 'A white drink that comes from cows', 'emoji': '🥛'},
      {'word': 'Pizza', 'description': 'A round food with cheese and toppings', 'emoji': '🍕'},
    ],
    'Colors': [
      {'word': 'Red', 'description': 'The color of an apple', 'emoji': '🔴'},
      {'word': 'Blue', 'description': 'The color of the sky', 'emoji': '🔵'},
      {'word': 'Green', 'description': 'The color of grass and leaves', 'emoji': '🟢'},
      {'word': 'Yellow', 'description': 'The color of the sun', 'emoji': '🟡'},
      {'word': 'Purple', 'description': 'The color of grapes', 'emoji': '🟣'},
    ],
    'Numbers': [
      {'word': 'One', 'description': 'The number after zero', 'emoji': '1️⃣'},
      {'word': 'Two', 'description': 'The number after one', 'emoji': '2️⃣'},
      {'word': 'Three', 'description': 'The number after two', 'emoji': '3️⃣'},
      {'word': 'Four', 'description': 'The number after three', 'emoji': '4️⃣'},
      {'word': 'Five', 'description': 'The number after four', 'emoji': '5️⃣'},
    ],
    'Body Parts': [
      {'word': 'Eyes', 'description': 'You use them to see', 'emoji': '👀'},
      {'word': 'Ears', 'description': 'You use them to hear', 'emoji': '👂'},
      {'word': 'Nose', 'description': 'You use it to smell', 'emoji': '👃'},
      {'word': 'Mouth', 'description': 'You use it to speak and eat', 'emoji': '👄'},
      {'word': 'Hands', 'description': 'You use them to grab things', 'emoji': '✋'},
    ],
    'Clothes': [
      {'word': 'Shirt', 'description': 'You wear it on your upper body', 'emoji': '👕'},
      {'word': 'Pants', 'description': 'You wear them on your legs', 'emoji': '👖'},
      {'word': 'Shoes', 'description': 'You wear them on your feet', 'emoji': '👟'},
      {'word': 'Hat', 'description': 'You wear it on your head', 'emoji': '🧢'},
      {'word': 'Gloves', 'description': 'You wear them on your hands in winter', 'emoji': '🧤'},
    ],
    'Weather': [
      {'word': 'Sunny', 'description': 'When the sun is shining bright', 'emoji': '☀️'},
      {'word': 'Rainy', 'description': 'When water falls from the sky', 'emoji': '🌧️'},
      {'word': 'Snowy', 'description': 'When white snow falls from the sky', 'emoji': '❄️'},
      {'word': 'Cloudy', 'description': 'When the sky is full of clouds', 'emoji': '☁️'},
      {'word': 'Windy', 'description': 'When the wind is blowing strong', 'emoji': '💨'},
    ],
    'Family': [
      {'word': 'Mother', 'description': 'Your mom', 'emoji': '👩'},
      {'word': 'Father', 'description': 'Your dad', 'emoji': '👨'},
      {'word': 'Sister', 'description': 'Your female sibling', 'emoji': '👧'},
      {'word': 'Brother', 'description': 'Your male sibling', 'emoji': '👦'},
      {'word': 'Grandma', 'description': 'Your grandmother', 'emoji': '👵'},
    ],
  };

  List<Map<String, dynamic>> get _currentWords => _words[_selectedCategory] ?? [];

  @override
  void initState() {
    super.initState();
    _initTts();
  }

  Future<void> _initTts() async {
    await _flutterTts.setLanguage('en-US');
    await _flutterTts.setSpeechRate(0.35);
    await _flutterTts.setPitch(1.1);
    _flutterTts.setCompletionHandler(() {
      if (mounted) setState(() => _isPlaying = false);
    });
    _flutterTts.setCancelHandler(() {
      if (mounted) setState(() => _isPlaying = false);
    });
    _flutterTts.setErrorHandler((msg) {
      if (mounted) setState(() => _isPlaying = false);
    });
  }

  Future<void> _speak(String word) async {
    setState(() => _isPlaying = true);
    await _flutterTts.speak(word);
  }

  Future<void> _stopSpeaking() async {
    await _flutterTts.stop();
    setState(() => _isPlaying = false);
  }

  @override
  void dispose() {
    _flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Audio Pronunciation'),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite_border),
            onPressed: () {
              setState(() => _isFavorite = !_isFavorite);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(_isFavorite ? '⭐ Added to favorites!' : 'Removed from favorites'),
                  backgroundColor: _isFavorite ? AppColors.successGreen : AppColors.textTertiary,
                  duration: const Duration(seconds: 1),
                ),
              );
            },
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
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Stats
                Row(
                  children: [
                    _buildStatCard('Words', '${_currentWords.length}', AppColors.primaryBlue, Icons.book),
                    const SizedBox(width: 12),
                    _buildStatCard('Category', _selectedCategory, AppColors.successGreen, Icons.category),
                    const SizedBox(width: 12),
                    _buildStatCard('Progress', '${((_currentWordIndex + 1) / (_currentWords.length)) * 100 ~/ 1}%', AppColors.warningOrange, Icons.trending_up),
                  ],
                ),
                const SizedBox(height: 16),
                // Category Selection
                SizedBox(
                  height: 40,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _categories.length,
                    separatorBuilder: (context, index) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final category = _categories[index];
                      final isSelected = _selectedCategory == category;
                      return GestureDetector(
                        onTap: () async {
                          await _stopSpeaking();
                          setState(() {
                            _selectedCategory = category;
                            _currentWordIndex = 0;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.primaryBlue : Colors.white.withOpacity(0.85),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isSelected ? AppColors.primaryBlue : AppColors.borderGrey,
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              category,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: isSelected ? Colors.white : AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),
                // Word Card
                if (_currentWords.isNotEmpty) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primaryBlue,
                          AppColors.primaryBlueDark,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Text(
                          _currentWords[_currentWordIndex]['emoji'] ?? '📚',
                          style: const TextStyle(fontSize: 48),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _currentWords[_currentWordIndex]['word'],
                          style: const TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _currentWords[_currentWordIndex]['description'],
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: Colors.white.withOpacity(0.9),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            GestureDetector(
                              onTap: () {
                                if (_isPlaying) {
                                  _stopSpeaking();
                                } else {
                                  _speak(_currentWords[_currentWordIndex]['word']);
                                }
                              },
                              child: Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.3),
                                    width: 2,
                                  ),
                                ),
                                child: Icon(
                                  _isPlaying ? Icons.stop : Icons.volume_up,
                                  color: Colors.white,
                                  size: 28,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  _isFavorite = !_isFavorite;
                                });
                              },
                              child: Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  _isFavorite ? Icons.favorite : Icons.favorite_border,
                                  color: _isFavorite ? Colors.red : Colors.white,
                                  size: 24,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _isPlaying ? 'Tap to stop' : 'Listen to pronunciation',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: Colors.white.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Navigation Controls
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        onPressed: _currentWordIndex > 0
                            ? () async {
                          await _stopSpeaking();
                          setState(() {
                            _currentWordIndex--;
                          });
                        }
                            : null,
                        icon: const Icon(Icons.chevron_left),
                        color: _currentWordIndex > 0
                            ? AppColors.primaryBlue
                            : AppColors.textTertiary,
                        iconSize: 32,
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.85),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${_currentWordIndex + 1} of ${_currentWords.length}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: _currentWordIndex < _currentWords.length - 1
                            ? () async {
                          await _stopSpeaking();
                          setState(() {
                            _currentWordIndex++;
                          });
                        }
                            : null,
                        icon: const Icon(Icons.chevron_right),
                        color: _currentWordIndex < _currentWords.length - 1
                            ? AppColors.primaryBlue
                            : AppColors.textTertiary,
                        iconSize: 32,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Word List
                  const Text(
                    'All words in this category',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: ListView.separated(
                      itemCount: _currentWords.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 6),
                      itemBuilder: (context, index) {
                        final word = _currentWords[index];
                        final isSelected = index == _currentWordIndex;
                        return GestureDetector(
                          onTap: () async {
                            await _stopSpeaking();
                            setState(() {
                              _currentWordIndex = index;
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primaryBlue.withOpacity(0.08)
                                  : Colors.white.withOpacity(0.85),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primaryBlue
                                    : AppColors.borderGrey,
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Text(
                                  word['emoji'] ?? '📚',
                                  style: const TextStyle(fontSize: 20),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  word['word'],
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: isSelected
                                        ? AppColors.primaryBlue
                                        : AppColors.textPrimary,
                                  ),
                                ),
                                const Spacer(),
                                IconButton(
                                  icon: Icon(
                                    Icons.volume_up,
                                    color: isSelected
                                        ? AppColors.primaryBlue
                                        : AppColors.textTertiary,
                                    size: 20,
                                  ),
                                  onPressed: () => _speak(word['word']),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.85),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(height: 2),
            Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}