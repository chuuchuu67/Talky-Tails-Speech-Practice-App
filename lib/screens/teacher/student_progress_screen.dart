import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import 'student_report_screen.dart';

class StudentProgressScreen extends StatefulWidget {
  const StudentProgressScreen({super.key});

  @override
  State<StudentProgressScreen> createState() => _StudentProgressScreenState();
}

class _StudentProgressScreenState extends State<StudentProgressScreen> {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();

  bool _isLoading = true;
  List<Map<String, dynamic>> _students = [];
  String _searchQuery = '';

  final List<Map<String, dynamic>> _fakeStudents = [
    {'name': 'Ahmad Faiz', 'class': 'Beginner Class', 'progress': 85, 'status': 'Excellent', 'activities': 12},
    {'name': 'Siti Nur', 'class': 'Beginner Class', 'progress': 72, 'status': 'Good', 'activities': 8},
    {'name': 'Muhammad Adam', 'class': 'Intermediate Class', 'progress': 90, 'status': 'Excellent', 'activities': 15},
    {'name': 'Nur Aisyah', 'class': 'Intermediate Class', 'progress': 65, 'status': 'Average', 'activities': 6},
    {'name': 'Haziq Daniel', 'class': 'Advanced Class', 'progress': 78, 'status': 'Good', 'activities': 10},
    {'name': 'Aina Sofea', 'class': 'Advanced Class', 'progress': 55, 'status': 'Needs Improvement', 'activities': 4},
  ];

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

      final allChildren = await _firestoreService.getAllChildren();

      final List<Map<String, dynamic>> realStudents = [];

      for (var child in allChildren) {
        final childId = child['childId'] ?? '';
        final name = child['childName'] ?? 'Unknown';
        final level = child['learningLevel'] ?? 'Beginner';
        String className = '$level Class';

        double progress = 0;
        int activities = 0;

        if (childId.isNotEmpty) {
          progress = await _firestoreService.getOverallProgress(childId);
          final history = await _firestoreService.getProgressByChild(childId);
          activities = history.length;
        }

        String status;
        if (progress >= 80) {
          status = 'Excellent';
        } else if (progress >= 60) {
          status = 'Good';
        } else if (progress >= 40) {
          status = 'Average';
        } else {
          status = 'Needs Improvement';
        }

        realStudents.add({
          'name': name,
          'class': className,
          'progress': progress.round(),
          'status': status,
          'activities': activities,
          'isReal': true,
          'childId': childId,
          'age': child['age'] ?? '?',
          'level': level,
        });
      }

      setState(() {
        _students = [...realStudents, ..._fakeStudents];
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading students: $e');
      setState(() {
        _students = _fakeStudents;
        _isLoading = false;
      });
    }
  }

  List<Map<String, dynamic>> get _filteredStudents {
    if (_searchQuery.isEmpty) return _students;
    return _students.where((student) {
      final name = student['name'] as String;
      return name.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
  }

  void _viewStudentDetails(Map<String, dynamic> student) {
    final studentName = student['name'] as String;
    final isReal = student['isReal'] ?? false;
    final progress = student['progress'] ?? 0;

    Map<String, dynamic> reportData;

    if (isReal) {
      reportData = {
        'name': studentName,
        'class': student['class'] ?? 'Beginner Class',
        'progress': progress,
        'modules': student['activities'] ?? 0,
        'totalModules': 12,
        'avgScore': progress > 0 ? (progress - 5).clamp(0, 100) : 0,
        'practiceTime': '${(student['activities'] ?? 0) * 2 ~/ 60}h ${(student['activities'] ?? 0) * 2 % 60}m',
        'activities': student['activities'] ?? 0,
        'skills': {
          'Pronunciation': (progress + 5).clamp(0, 100),
          'Listening': (progress - 2).clamp(0, 100),
          'Vocabulary': (progress - 5).clamp(0, 100),
          'Fluency': (progress - 10).clamp(0, 100),
        },
        'badges': progress >= 80 ? ['Speech Star', 'Quick Learner'] : [],
        'teacherFeedback': progress >= 70
            ? 'Good progress. Keep practicing!'
            : progress > 0 ? 'Needs more practice.' : 'No activity yet.',
        'therapistFeedback': 'Showing improvement in pronunciation.',
        'isReal': true,
      };
    } else {
      reportData = {
        'name': studentName,
        'class': student['class'] ?? 'Beginner Class',
        'progress': progress,
        'modules': student['activities'] ?? 0,
        'totalModules': 12,
        'avgScore': progress - 5,
        'practiceTime': '${(student['activities'] ?? 0) * 2 ~/ 60}h ${(student['activities'] ?? 0) * 2 % 60}m',
        'activities': student['activities'] ?? 0,
        'skills': {
          'Pronunciation': (progress + 5).clamp(0, 100),
          'Listening': (progress - 2).clamp(0, 100),
          'Vocabulary': (progress - 5).clamp(0, 100),
          'Fluency': (progress - 10).clamp(0, 100),
        },
        'badges': progress >= 80 ? ['Speech Star', 'Quick Learner'] : ['Listening Pro'],
        'teacherFeedback': student['status'] == 'Excellent'
            ? 'Excellent participation in class activities.'
            : 'Good progress. Keep practicing!',
        'therapistFeedback': 'Showing improvement in pronunciation.',
        'isReal': false,
      };
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StudentReportScreen(
          studentData: reportData,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Student Progress',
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
        child: _isLoading
            ? const Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryBlue),
          ),
        )
            : Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.85),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.borderGrey,
                    width: 1.5,
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.search,
                      color: AppColors.textTertiary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        onChanged: (value) {
                          setState(() {
                            _searchQuery = value;
                          });
                        },
                        decoration: const InputDecoration(
                          hintText: 'Search student by name...',
                          border: InputBorder.none,
                          hintStyle: TextStyle(
                            color: AppColors.textTertiary,
                            fontSize: 14,
                          ),
                        ),
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    if (_searchQuery.isNotEmpty)
                      IconButton(
                        icon: const Icon(
                          Icons.clear,
                          color: AppColors.textTertiary,
                          size: 20,
                        ),
                        onPressed: () {
                          setState(() {
                            _searchQuery = '';
                          });
                        },
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _buildStatCard('Total Students', '${_filteredStudents.length}', AppColors.primaryBlue),
                  const SizedBox(width: 8),
                  _buildStatCard('Active', '${_filteredStudents.where((s) => s['progress'] > 0).length}', AppColors.successGreen),
                  const SizedBox(width: 8),
                  _buildStatCard('Avg Progress', '${_filteredStudents.isNotEmpty ? (_filteredStudents.map((s) => s['progress'] as int).reduce((a, b) => a + b) ~/ _filteredStudents.length) : 0}%', AppColors.warningOrange),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _filteredStudents.isEmpty
                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.person_search,
                      size: 64,
                      color: AppColors.textTertiary.withOpacity(0.5),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'No students found',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Try searching with a different name',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              )
                  : RefreshIndicator(
                onRefresh: _loadData,
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _filteredStudents.length,
                  itemBuilder: (context, index) {
                    final student = _filteredStudents[index];
                    return _buildStudentCard(student);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.85),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStudentCard(Map<String, dynamic> student) {
    final name = student['name'] as String;
    final className = student['class'] as String;
    final progress = student['progress'] as int;
    final status = student['status'] as String;
    final activities = student['activities'] as int;

    Color statusColor;
    switch (status) {
      case 'Excellent':
        statusColor = AppColors.successGreen;
        break;
      case 'Good':
        statusColor = AppColors.primaryBlue;
        break;
      case 'Average':
        statusColor = AppColors.warningOrange;
        break;
      default:
        statusColor = AppColors.errorRed;
    }

    final colors = [
      AppColors.primaryBlue,
      AppColors.successGreen,
      AppColors.warningOrange,
      AppColors.roleChild,
      AppColors.roleTherapist,
    ];

    return GestureDetector(
      onTap: () => _viewStudentDetails(student),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.92),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: colors[name.length % colors.length].withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  name[0],
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: colors[name.length % colors.length],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          status,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: statusColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Text(
                        className,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '$activities activities',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$progress%',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: progress >= 70 ? AppColors.successGreen : AppColors.warningOrange,
                  ),
                ),
                const SizedBox(height: 4),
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
                        color: progress >= 70 ? AppColors.successGreen : AppColors.warningOrange,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlue.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'Tap to view',
                    style: TextStyle(
                      fontSize: 8,
                      fontWeight: FontWeight.w500,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.chevron_right,
              color: AppColors.textTertiary,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}