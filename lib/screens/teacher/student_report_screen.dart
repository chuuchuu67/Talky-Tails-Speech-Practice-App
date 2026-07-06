import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';

class StudentReportScreen extends StatefulWidget {
  final Map<String, dynamic>? studentData;

  const StudentReportScreen({
    super.key,
    this.studentData,
  });

  @override
  State<StudentReportScreen> createState() => _StudentReportScreenState();
}

class _StudentReportScreenState extends State<StudentReportScreen> {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();

  bool _isLoading = true;
  List<Map<String, dynamic>> _allStudents = [];
  List<String> _studentNames = [];
  String _selectedStudent = '';
  Map<String, dynamic> _currentData = {};

  // Fake student data
  final Map<String, Map<String, dynamic>> _fakeStudentData = {
    'Ahmad Faiz': {
      'name': 'Ahmad Faiz',
      'class': 'Beginner Class',
      'progress': 85,
      'modules': 10,
      'totalModules': 12,
      'avgScore': 82,
      'practiceTime': '4h 30m',
      'activities': 28,
      'skills': {'Pronunciation': 85, 'Listening': 80, 'Vocabulary': 78, 'Fluency': 75},
      'badges': ['Speech Star', 'Quick Learner'],
      'teacherFeedback': 'Excellent participation in class activities.',
      'therapistFeedback': 'Great improvement in communication skills!',
      'isReal': false,
    },
    'Siti Nur': {
      'name': 'Siti Nur',
      'class': 'Beginner Class',
      'progress': 72,
      'modules': 8,
      'totalModules': 12,
      'avgScore': 70,
      'practiceTime': '3h 15m',
      'activities': 18,
      'skills': {'Pronunciation': 75, 'Listening': 80, 'Vocabulary': 65, 'Fluency': 60},
      'badges': ['Listening Pro'],
      'teacherFeedback': 'Good progress. Keep practicing!',
      'therapistFeedback': 'Showing steady improvement.',
      'isReal': false,
    },
    'Muhammad Adam': {
      'name': 'Muhammad Adam',
      'class': 'Intermediate Class',
      'progress': 90,
      'modules': 11,
      'totalModules': 12,
      'avgScore': 88,
      'practiceTime': '5h 45m',
      'activities': 35,
      'skills': {'Pronunciation': 92, 'Listening': 88, 'Vocabulary': 85, 'Fluency': 80},
      'badges': ['Speech Star', 'Quick Learner', 'Perfect Score'],
      'teacherFeedback': 'Outstanding performance!',
      'therapistFeedback': 'Excellent speech development.',
      'isReal': false,
    },
    'Nur Aisyah': {
      'name': 'Nur Aisyah',
      'class': 'Intermediate Class',
      'progress': 65,
      'modules': 6,
      'totalModules': 12,
      'avgScore': 62,
      'practiceTime': '2h 30m',
      'activities': 12,
      'skills': {'Pronunciation': 68, 'Listening': 72, 'Vocabulary': 60, 'Fluency': 55},
      'badges': [],
      'teacherFeedback': 'Needs more practice.',
      'therapistFeedback': 'Recommended daily practice sessions.',
      'isReal': false,
    },
  };

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final user = _authService.currentUser;
      if (user == null) {
        setState(() => _isLoading = false);
        return;
      }

      // Get REAL children from Firestore
      final realChildren = await _firestoreService.getAllChildren();

      // Build student data from real children
      final Map<String, Map<String, dynamic>> realStudentData = {};
      for (var child in realChildren) {
        final name = child['childName'] ?? 'Unknown';
        final childId = child['childId'] ?? '';
        final level = child['learningLevel'] ?? 'Beginner';
        final className = '$level Class';

        double progress = 0;
        int modules = 0;
        double avgScore = 0;
        int activities = 0;

        if (childId.isNotEmpty) {
          progress = await _firestoreService.getOverallProgress(childId);
          final history = await _firestoreService.getProgressByChild(childId);
          modules = history.length;
          avgScore = history.isEmpty ? 0 : history.map((p) => (p['score'] ?? 0) as num).reduce((a, b) => a + b) / history.length;
          activities = history.length * 2;
        }

        realStudentData[name] = {
          'name': name,
          'class': className,
          'progress': progress.round(),
          'modules': modules,
          'totalModules': 12,
          'avgScore': avgScore.round(),
          'practiceTime': '${(modules * 15) ~/ 60}h ${(modules * 15) % 60}m',
          'activities': activities,
          'skills': {
            'Pronunciation': (80 + (modules * 2)).clamp(0, 100),
            'Listening': (75 + (modules * 2)).clamp(0, 100),
            'Vocabulary': (70 + (modules * 2)).clamp(0, 100),
            'Fluency': (65 + (modules * 2)).clamp(0, 100),
          },
          'badges': progress >= 80 ? ['Speech Star', 'Quick Learner'] : [],
          'teacherFeedback': progress >= 70
              ? 'Good progress. Keep practicing!'
              : progress > 0 ? 'Needs more practice.' : 'No activity yet.',
          'therapistFeedback': 'Showing improvement in pronunciation.',
          'isReal': true,
        };
      }

      // Combine real + fake data
      final allData = {...realStudentData, ..._fakeStudentData};
      _allStudents = allData.values.toList();
      _studentNames = allData.keys.toList();

      // If there's passed student data, select it
      if (widget.studentData != null && widget.studentData!['name'] != null) {
        final name = widget.studentData!['name'];
        if (_studentNames.contains(name)) {
          _selectedStudent = name;
        } else {
          _selectedStudent = _studentNames.isNotEmpty ? _studentNames[0] : '';
        }
      } else {
        _selectedStudent = _studentNames.isNotEmpty ? _studentNames[0] : '';
      }

      _currentData = allData[_selectedStudent] ?? {};

      setState(() => _isLoading = false);
    } catch (e) {
      // Use fake data on error
      final fakeData = _fakeStudentData;
      _allStudents = fakeData.values.toList();
      _studentNames = fakeData.keys.toList();
      _selectedStudent = _studentNames.isNotEmpty ? _studentNames[0] : '';
      _currentData = fakeData[_selectedStudent] ?? {};
      setState(() => _isLoading = false);
    }
  }

  void _switchStudent(String name) {
    setState(() {
      _selectedStudent = name;
      _currentData = _allStudents.firstWhere(
            (s) => s['name'] == name,
        orElse: () => {},
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final data = _currentData;
    final skills = data['skills'] as Map<String, dynamic>? ?? {};
    final badges = data['badges'] as List? ?? [];
    final isReal = data['isReal'] ?? false;

    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Student Report'),
          backgroundColor: Colors.transparent,
          foregroundColor: AppColors.textPrimary,
          elevation: 0,
        ),
        body: const Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryBlue),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Student Report',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.primaryBlue),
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Student Selector Dropdown
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.85),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.borderGrey,
                    width: 1.5,
                  ),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedStudent,
                    isExpanded: true,
                    icon: const Icon(
                      Icons.arrow_drop_down,
                      color: AppColors.primaryBlue,
                    ),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                    items: _studentNames.map((name) {
                      return DropdownMenuItem<String>(
                        value: name,
                        child: Text(name),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        _switchStudent(value);
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Student Info Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.85),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: AppColors.primaryBlue.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          (data['name'] ?? '?')[0],
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryBlue,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                data['name'] ?? 'Unknown',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              if (isReal) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryBlue.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: const Text(
                                    'Real',
                                    style: TextStyle(
                                      fontSize: 8,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primaryBlue,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          Text(
                            '${data['class'] ?? 'Beginner Class'} • ${data['progress'] ?? 0}% overall',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w400,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: (data['progress'] ?? 0) >= 70
                            ? AppColors.successGreen.withOpacity(0.12)
                            : AppColors.warningOrange.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${data['progress'] ?? 0}%',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: (data['progress'] ?? 0) >= 70
                              ? AppColors.successGreen
                              : AppColors.warningOrange,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Report Summary
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.85),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        _buildReportStat(
                          'Completed Modules',
                          '${data['modules'] ?? 0} / ${data['totalModules'] ?? 12}',
                          AppColors.primaryBlue,
                        ),
                        _buildReportStat(
                          'Average Score',
                          '${data['avgScore'] ?? 0}%',
                          AppColors.successGreen,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _buildReportStat(
                          'Practice Time',
                          data['practiceTime'] ?? '0h 0m',
                          AppColors.warningOrange,
                        ),
                        _buildReportStat(
                          'Activities',
                          '${data['activities'] ?? 0}',
                          AppColors.roleTherapist,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Skills Performance
              const Text(
                'Skills Performance',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              ...skills.entries.map((entry) {
                final progress = entry.value as int;
                return Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.85),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 100,
                        child: Text(
                          entry.key,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: progress / 100,
                            backgroundColor: AppColors.borderGrey,
                            color: progress >= 70
                                ? AppColors.successGreen
                                : AppColors.warningOrange,
                            minHeight: 6,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '$progress%',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: progress >= 70
                              ? AppColors.successGreen
                              : AppColors.warningOrange,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
              const SizedBox(height: 20),

              // Badges
              if (badges.isNotEmpty) ...[
                const Text(
                  'Badges Earned',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: badges.map((badge) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.warningOrange.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.warningOrange.withOpacity(0.2),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.emoji_events,
                            color: AppColors.warningOrange,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            badge,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.warningOrange,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
              ],

              // Feedback
              const Text(
                'Feedback',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              _buildFeedbackCard(
                'Teacher Feedback',
                data['teacherFeedback'] ?? 'No feedback yet.',
                AppColors.primaryBlue,
              ),
              const SizedBox(height: 8),
              _buildFeedbackCard(
                'Therapist Feedback',
                data['therapistFeedback'] ?? 'No feedback yet.',
                AppColors.roleTherapist,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReportStat(String label, String value, Color color) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w400,
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedbackCard(String title, String content, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.85),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.15),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 36,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
                Text(
                  content,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}