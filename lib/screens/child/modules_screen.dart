import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import 'activity_detail_screen.dart';

class ModulesScreen extends StatefulWidget {
  final Map<String, dynamic>? childData;

  const ModulesScreen({super.key, this.childData});

  @override
  State<ModulesScreen> createState() => _ModulesScreenState();
}

class _ModulesScreenState extends State<ModulesScreen> {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();

  bool _isLoading = true;
  List<Map<String, dynamic>> _activities = [];
  String _childId = '';

  @override
  void initState() {
    super.initState();
    _loadActivities();
  }

  Future<void> _loadActivities() async {
    setState(() => _isLoading = true);

    try {
      final user = _authService.currentUser;
      if (user == null) return;

      _childId = widget.childData?['childId'] ?? '';

      // Fetch all activities (for demo, all activities are shown)
      // In production, filter by assigned students
      final activities = await _firestoreService.getAllActivities();

      setState(() {
        _activities = activities;
        _isLoading = false;
      });
    } catch (e) {
      print('❌ Error loading activities: $e');
      setState(() => _isLoading = false);
    }
  }

  // For demo purposes, if no activities, show fake ones
  List<Map<String, dynamic>> get _displayActivities {
    if (_activities.isEmpty) {
      return [
        {
          'activityId': 'fake_1',
          'activityName': 'Animal Words',
          'activityCode': 'A001',
          'difficultyLevel': 'Beginner',
          'description': 'Practice animal words like Cat, Dog, Elephant, and Lion.',
          'status': 'active',
        },
        {
          'activityId': 'fake_2',
          'activityName': 'Daily Objects',
          'activityCode': 'A002',
          'difficultyLevel': 'Beginner',
          'description': 'Learn to say Table, Chair, Book, and Pencil.',
          'status': 'active',
        },
        {
          'activityId': 'fake_3',
          'activityName': 'Action Words',
          'activityCode': 'A003',
          'difficultyLevel': 'Intermediate',
          'description': 'Practice verbs like Run, Jump, Eat, and Sleep.',
          'status': 'active',
        },
      ];
    }
    return _activities;
  }

  @override
  Widget build(BuildContext context) {
    final childName = widget.childData?['childName'] ?? 'Child';
    final activities = _displayActivities;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "$childName's Modules",
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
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
          onRefresh: _loadActivities,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: ListView.separated(
              itemCount: activities.length,
              separatorBuilder: (context, index) =>
              const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final activity = activities[index];
                final isActive = activity['status'] != 'completed';
                final progress = 0; // Will be calculated later

                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ActivityDetailScreen(
                          activityData: activity,
                          childData: widget.childData,
                        ),
                      ),
                    );
                  },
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
                      border: isActive
                          ? null
                          : Border.all(
                        color: AppColors.successGreen,
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppColors.primaryBlue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            isActive
                                ? Icons.menu_book
                                : Icons.check_circle,
                            color: isActive
                                ? AppColors.primaryBlue
                                : AppColors.successGreen,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                activity['activityName'] ?? 'Activity',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                activity['description'] ??
                                    'No description',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                  color: AppColors.textSecondary,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryBlue
                                          .withOpacity(0.08),
                                      borderRadius:
                                      BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      activity['difficultyLevel'] ??
                                          'Beginner',
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.primaryBlue,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Code: ${activity['activityCode'] ?? '---'}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textTertiary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Column(
                          children: [
                            Text(
                              '$progress%',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: progress > 0
                                    ? AppColors.successGreen
                                    : AppColors.textTertiary,
                              ),
                            ),
                            Container(
                              width: 50,
                              height: 4,
                              decoration: BoxDecoration(
                                color: AppColors.borderGrey,
                                borderRadius: BorderRadius.circular(2),
                              ),
                              child: FractionallySizedBox(
                                widthFactor: progress / 100,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: progress > 0
                                        ? AppColors.successGreen
                                        : AppColors.textTertiary,
                                    borderRadius:
                                    BorderRadius.circular(2),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}