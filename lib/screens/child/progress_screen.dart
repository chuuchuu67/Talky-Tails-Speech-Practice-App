import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';

class ProgressScreen extends StatefulWidget {
  final Map<String, dynamic>? childData;

  const ProgressScreen({super.key, this.childData});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();

  bool _isLoading = true;
  bool _hasData = false;

  double _overallProgress = 0;
  int _badgeCount = 0;
  int _totalActivities = 0;
  int _completedActivities = 0;

  // Skills data (calculated from progress)
  Map<String, double> _skills = {
    'Pronunciation': 0,
    'Listening': 0,
    'Speaking': 0,
    'Vocabulary': 0,
  };

  List<Map<String, dynamic>> _recentActivities = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    try {
      final childId = widget.childData?['childId'];
      if (childId == null) {
        setState(() => _isLoading = false);
        return;
      }

      // Get overall progress
      _overallProgress = await _firestoreService.getOverallProgress(childId);

      // Get badges
      final badges = await _firestoreService.getBadgesByChild(childId);
      _badgeCount = badges.length;

      // Get progress history
      final progressHistory = await _firestoreService.getProgressByChild(childId);

      // Calculate activities count
      _totalActivities = progressHistory.length;
      _completedActivities = progressHistory.where((p) => (p['completionRate'] ?? 0) >= 80).length;

      // Calculate skills from progress data
      if (progressHistory.isNotEmpty) {
        double totalPronunciation = 0;
        double totalListening = 0;
        double totalSpeaking = 0;
        double totalVocabulary = 0;
        int count = 0;

        for (var p in progressHistory) {
          final score = (p['score'] ?? 0) as num;
          final rate = (p['completionRate'] ?? 0) as num;

          // Distribute scores across skills based on module type
          // This is a simple approximation
          totalPronunciation += score.toDouble() * 0.3 + rate.toDouble() * 0.2;
          totalListening += score.toDouble() * 0.25 + rate.toDouble() * 0.25;
          totalSpeaking += score.toDouble() * 0.2 + rate.toDouble() * 0.3;
          totalVocabulary += score.toDouble() * 0.25 + rate.toDouble() * 0.25;
          count++;
        }

        if (count > 0) {
          _skills = {
            'Pronunciation': (totalPronunciation / count).clamp(0, 100),
            'Listening': (totalListening / count).clamp(0, 100),
            'Speaking': (totalSpeaking / count).clamp(0, 100),
            'Vocabulary': (totalVocabulary / count).clamp(0, 100),
          };
        }
      }

      // Build recent activities from progress history
      _recentActivities = progressHistory.take(5).map((p) {
        final moduleId = p['moduleId'] ?? '';
        final moduleName = _getModuleName(moduleId);
        final score = (p['score'] ?? 0) as num;
        final rate = (p['completionRate'] ?? 0) as num;
        final isCompleted = rate >= 80;

        return {
          'title': moduleName,
          'subtitle': isCompleted ? 'Completed' : 'In Progress',
          'score': '${score}/${score > 0 ? 10 : 10}',
          'status': isCompleted ? 'Completed ✅' : 'In Progress 🔄',
        };
      }).toList();

      // If no recent activities, add placeholder
      if (_recentActivities.isEmpty) {
        _recentActivities = [
          {'title': 'No activities yet', 'subtitle': 'Start practicing!', 'score': '0/10', 'status': 'Not Started'},
        ];
      }

      _hasData = true;
    } catch (e) {
      print('Error loading progress: $e');
      _hasData = false;
    }

    setState(() => _isLoading = false);
  }

  String _getModuleName(String moduleId) {
    // Map module IDs to display names
    final Map<String, String> moduleNames = {
      'interactive_exercises_Animal Words': 'Animal Words',
      'interactive_exercises_Colors': 'Colors',
      'interactive_exercises_Numbers': 'Numbers',
      'interactive_exercises_Body Parts': 'Body Parts',
      'interactive_exercises_Food': 'Food',
      'interactive_exercises_Clothes': 'Clothes',
      'interactive_exercises_Weather': 'Weather',
      'interactive_exercises_Family': 'Family',
      'interactive_exercises_Shapes': 'Shapes',
      'interactive_exercises_Transportation': 'Transportation',
      'interactive_exercises_Pronunciation': 'Pronunciation Practice',
      'interactive_exercises_Listening': 'Listening Practice',
      'interactive_exercises_Phonics': 'Phonics',
      'interactive_exercises_Blends': 'Blends',
      'interactive_exercises_Word_Families': 'Word Families',
      'interactive_exercises_Minimal_Pairs': 'Minimal Pairs',
    };
    return moduleNames[moduleId] ?? 'Exercise ${moduleId.substring(moduleId.length - 4)}';
  }

  @override
  Widget build(BuildContext context) {
    final childName = widget.childData?['childName'] ?? 'My';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "$childName's Progress",
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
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
        child: _isLoading
            ? const Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(
              AppColors.primaryBlue,
            ),
          ),
        )
            : RefreshIndicator(
          onRefresh: _loadData,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Overall Progress Card
                Container(
                  padding: const EdgeInsets.all(20),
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
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Overall Progress',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.white70,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${_overallProgress.round()}%',
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(
                                  Icons.star,
                                  color: Colors.white,
                                  size: 16,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '$_badgeCount Badges Earned',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white.withOpacity(0.8),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '$_completedActivities/$_totalActivities Activities Completed',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                                color: Colors.white.withOpacity(0.7),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withOpacity(0.3),
                            width: 4,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            '${_overallProgress.round()}%',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Skills Section
                const Text(
                  'Skills',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),
                ..._skills.entries.map((entry) {
                  final progress = entry.value.round();
                  final color = progress >= 70 ? AppColors.successGreen : AppColors.warningOrange;
                  final status = progress >= 70 ? 'Good progress' : 'Needs practice';

                  return Container(
                    padding: const EdgeInsets.all(14),
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.85),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              entry.key,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              '$progress%',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: color,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: progress / 100,
                            backgroundColor: AppColors.borderGrey,
                            color: color,
                            minHeight: 8,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          status,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: color,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
                const SizedBox(height: 24),

                // Recent Activities
                const Text(
                  'Recent Activities',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                ..._recentActivities.map((activity) {
                  final isCompleted = activity['status'] == 'Completed ✅';
                  final color = isCompleted ? AppColors.successGreen : AppColors.warningOrange;

                  return Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.85),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                activity['title'] as String,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                activity['subtitle'] as String,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: color,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          activity['score'] as String,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryBlue,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}