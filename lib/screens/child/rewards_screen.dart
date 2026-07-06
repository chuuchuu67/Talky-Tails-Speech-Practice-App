import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';

class RewardsScreen extends StatefulWidget {
  final Map<String, dynamic>? childData;

  const RewardsScreen({super.key, this.childData});

  @override
  State<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends State<RewardsScreen> {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();

  bool _isLoading = true;
  List<Map<String, dynamic>> _earnedBadges = [];
  int _totalBadges = 0;

  final List<Map<String, dynamic>> _badgeCatalog = [
    {'name': 'Speech Star', 'color': AppColors.warningOrange, 'emoji': '🌟'},
    {'name': 'Listening Pro', 'color': AppColors.primaryBlue, 'emoji': '👂'},
    {'name': 'Vocabulary Champ', 'color': AppColors.successGreen, 'emoji': '📚'},
    {'name': 'Fluency Master', 'color': AppColors.roleChild, 'emoji': '🗣️'},
    {'name': 'Perfect Score', 'color': AppColors.roleTherapist, 'emoji': '💯'},
    {'name': 'Practice Hero', 'color': AppColors.primaryBlueDark, 'emoji': '💪'},
    {'name': 'Bookworm', 'color': AppColors.warningOrange, 'emoji': '📖'},
    {'name': 'Super Speaker', 'color': AppColors.successGreen, 'emoji': '🎤'},
    {'name': 'Exercise Master', 'color': AppColors.primaryBlue, 'emoji': '🏆'},
    {'name': 'Animal Lover', 'color': AppColors.roleChild, 'emoji': '🐾'},
    {'name': 'Daily Learner', 'color': AppColors.roleTherapist, 'emoji': '📅'},
    {'name': 'Star Student', 'color': AppColors.warningOrange, 'emoji': '⭐'},
  ];

  @override
  void initState() {
    super.initState();
    _loadBadges();
  }

  Future<void> _loadBadges() async {
    setState(() => _isLoading = true);

    try {
      final childId = widget.childData?['childId'];
      if (childId == null) {
        setState(() => _isLoading = false);
        return;
      }

      final badges = await _firestoreService.getBadgesByChild(childId);
      setState(() {
        _earnedBadges = badges;
        _totalBadges = badges.length;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading badges: $e');
      setState(() => _isLoading = false);
    }
  }

  bool _isEarned(String badgeName) {
    return _earnedBadges.any((b) => b['badgeName'] == badgeName);
  }

  @override
  Widget build(BuildContext context) {
    final childName = widget.childData?['childName'] ?? 'Child';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "$childName's Rewards",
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
            onPressed: _loadBadges,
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
          onRefresh: _loadBadges,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Stats
                Row(
                  children: [
                    _buildStatCard('Badges Earned', '$_totalBadges', AppColors.warningOrange, Icons.emoji_events),
                    const SizedBox(width: 12),
                    _buildStatCard('Points', '${_totalBadges * 80}', AppColors.primaryBlue, Icons.star),
                    const SizedBox(width: 12),
                    _buildStatCard('Streak', '${_totalBadges > 0 ? 5 : 0} days', AppColors.successGreen, Icons.local_fire_department),
                  ],
                ),
                const SizedBox(height: 24),
                const Text(
                  'My Badges',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),
                // Badges Grid - Fixed overflow with flexible height
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.9,
                  ),
                  itemCount: _badgeCatalog.length,
                  itemBuilder: (context, index) {
                    final badge = _badgeCatalog[index];
                    final earned = _isEarned(badge['name'] as String);
                    final color = earned ? badge['color'] as Color : AppColors.textTertiary;
                    final emoji = badge['emoji'] as String;

                    return Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: earned
                            ? (badge['color'] as Color).withOpacity(0.12)
                            : AppColors.backgroundGrey,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: earned
                              ? (badge['color'] as Color).withOpacity(0.3)
                              : AppColors.borderGrey,
                          width: earned ? 1.5 : 1,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            emoji,
                            style: const TextStyle(fontSize: 28),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            badge['name'] as String,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: earned ? AppColors.textPrimary : AppColors.textTertiary,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: earned ? AppColors.successGreen.withOpacity(0.12) : AppColors.borderGrey,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              earned ? 'Earned!' : 'Locked',
                              style: TextStyle(
                                fontSize: 8,
                                fontWeight: FontWeight.w600,
                                color: earned ? AppColors.successGreen : AppColors.textTertiary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                // Upcoming Achievements
                if (_totalBadges < _badgeCatalog.length) ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.85),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.lightbulb_outline,
                          color: AppColors.primaryBlue,
                          size: 22,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Earn ${_badgeCatalog.length - _totalBadges} more badges to become a Speech Star! 🌟',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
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
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 2),
            Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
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