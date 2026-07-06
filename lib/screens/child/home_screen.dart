import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../auth/login_screen.dart';
import 'modules_screen.dart';
import 'progress_screen.dart';
import 'rewards_screen.dart';
import 'audio_pronunciation_screen.dart';
import 'practice_screen.dart';
import 'exercises_screen.dart';

class HomeScreen extends StatefulWidget {
  final Map<String, dynamic>? childData;

  const HomeScreen({super.key, this.childData});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();

  double _progress = 0;
  int _badges = 0;
  int _streak = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() => _isLoading = true);

    try {
      final childId = widget.childData?['childId'];
      if (childId != null) {
        _progress = await _firestoreService.getOverallProgress(childId);
        final badges = await _firestoreService.getBadgesByChild(childId);
        _badges = badges.length;
        final history = await _firestoreService.getProgressByChild(childId);
        _streak = history.length > 3 ? 5 : history.length;
      }
    } catch (e) {
      print('Error loading stats: $e');
    }

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final String name = widget.childData?['childName'] ?? 'there';

    return Container(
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
              // Header with greeting and logout
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Hi, $name! 👋',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.primaryBlue.withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(
                        Icons.logout,
                        color: AppColors.primaryBlue,
                        size: 20,
                      ),
                      onPressed: () async {
                        await _authService.logout();
                        if (context.mounted) {
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const LoginScreen(),
                            ),
                                (route) => false,
                          );
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                "Let's learn and have fun!",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),

              // Stats Row - Show real data from Firebase
              if (_isLoading)
                const Center(
                  child: SizedBox(
                    height: 60,
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.primaryBlue,
                      ),
                    ),
                  ),
                )
              else
                Row(
                  children: [
                    _buildStatCard('Progress', '${_progress.round()}%', AppColors.primaryBlue, Icons.trending_up),
                    const SizedBox(width: 12),
                    _buildStatCard('Badges', '$_badges', AppColors.warningOrange, Icons.emoji_events),
                    const SizedBox(width: 12),
                    _buildStatCard('Streak', '$_streak days', AppColors.successGreen, Icons.local_fire_department),
                  ],
                ),
              const SizedBox(height: 20),

              // Quick Actions Grid - 6 cards
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.2,
                  children: [
                    _buildActionCard(
                      icon: Icons.menu_book_outlined,
                      label: 'Learning Modules',
                      color: AppColors.primaryBlue,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                ModulesScreen(childData: widget.childData),
                          ),
                        );
                      },
                    ),
                    _buildActionCard(
                      icon: Icons.volume_up_outlined,
                      label: 'Listen to Audio Pronunciation',
                      color: AppColors.roleTherapist,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                            const AudioPronunciationScreen(),
                          ),
                        );
                      },
                    ),
                    _buildActionCard(
                      icon: Icons.mic_outlined,
                      label: 'Practice Pronunciation',
                      color: AppColors.successGreen,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                PracticeScreen(childData: widget.childData),
                          ),
                        );
                      },
                    ),
                    _buildActionCard(
                      icon: Icons.quiz_outlined,
                      label: 'Interactive Exercises',
                      color: AppColors.roleChild,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                ExercisesScreen(childData: widget.childData),
                          ),
                        );
                      },
                    ),
                    _buildActionCard(
                      icon: Icons.assessment_outlined,
                      label: 'View My Progress',
                      color: AppColors.primaryBlue,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                ProgressScreen(childData: widget.childData),
                          ),
                        );
                      },
                    ),
                    _buildActionCard(
                      icon: Icons.emoji_events_outlined,
                      label: 'Rewards & Badges',
                      color: AppColors.warningOrange,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                RewardsScreen(childData: widget.childData),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color.withOpacity(0.15),
            width: 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: color,
              size: 20,
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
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

  Widget _buildActionCard({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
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
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: color,
                size: 28,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}