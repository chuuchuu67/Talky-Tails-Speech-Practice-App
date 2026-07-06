import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../auth/login_screen.dart';
import 'create_activity_screen.dart';
import 'student_progress_screen.dart';
import 'student_report_screen.dart';
import 'search_student_screen.dart';
import 'edit_activity_screen.dart';

class TeacherDashboard extends StatefulWidget {
  const TeacherDashboard({super.key});

  @override
  State<TeacherDashboard> createState() => _TeacherDashboardState();
}

class _TeacherDashboardState extends State<TeacherDashboard> {
  final AuthService _auth = AuthService();
  final FirestoreService _fs = FirestoreService();

  int _currentIndex = 0;
  bool _loading = true;
  String _teacherName = 'Teacher';
  int _studentCount = 24;
  int _activityCount = 0;
  double _avgProgress = 72;
  List<Map<String, dynamic>> _activities = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final user = _auth.currentUser;
      if (user == null) return;

      final data = await _fs.getUserData(user.uid);
      if (data != null) _teacherName = data['name'] ?? 'Teacher';

      final activities = await _fs.getActivitiesByTeacher(user.uid);
      _activities = activities;
      _activityCount = activities.length;

      _studentCount = 24;
      _avgProgress = 72;
    } catch (e) {
      // ignore
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Teacher Dashboard',
            style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await _auth.logout();
              if (context.mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              }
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
        child: _loading
            ? const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue))
            : IndexedStack(
          index: _currentIndex,
          children: [
            _buildHome(),
            _buildActivitiesTab(),
            _buildProgressTab(),
            _buildReportsTab(),
            _buildProfileTab(),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: AppColors.primaryBlue,
        unselectedItemColor: AppColors.textTertiary,
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.task_alt_outlined), label: 'Activities'),
          BottomNavigationBarItem(icon: Icon(Icons.assessment_outlined), label: 'Progress'),
          BottomNavigationBarItem(icon: Icon(Icons.description_outlined), label: 'Reports'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }

  // ==================== HOME TAB ====================
  Widget _buildHome() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hi, $_teacherName! 👋',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 4),
          const Text("Let's help kids shine today!",
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.textSecondary)),
          const SizedBox(height: 20),
          // Stats
          Row(
            children: [
              _statCard('Students', '$_studentCount', AppColors.primaryBlue, Icons.people),
              _statCard('Activities', '$_activityCount', AppColors.successGreen, Icons.task_alt),
              _statCard('Progress', '${_avgProgress.round()}%', AppColors.warningOrange, Icons.trending_up),
            ],
          ),
          const SizedBox(height: 24),
          // Recent Activities
          const Text('Recent Activities',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(height: 12),
          if (_activities.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.85),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Center(
                child: Text('No activities yet. Create one!',
                    style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
              ),
            )
          else
            ..._activities.take(3).map((activity) => _activityCard(activity)),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => setState(() => _currentIndex = 1),
            child: const Text('View All Activities'),
          ),
          const SizedBox(height: 24),
          // Quick Access
          const Text('Quick Access',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(height: 12),
          Row(
            children: [
              _quickAction('Manage Activities', Icons.list_alt, AppColors.primaryBlue,
                      () => setState(() => _currentIndex = 1)),
              _quickAction('Create Activity', Icons.add_circle, AppColors.successGreen,
                      () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateActivityScreen()))),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _quickAction('Student Progress', Icons.assessment, AppColors.warningOrange,
                      () => setState(() => _currentIndex = 2)),
              _quickAction('Student Reports', Icons.description, AppColors.roleTherapist,
                      () => setState(() => _currentIndex = 3)),
            ],
          ),
        ],
      ),
    );
  }

  // ==================== ACTIVITIES TAB ====================
  Widget _buildActivitiesTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              const Text('Manage Activities',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.add_circle, color: AppColors.primaryBlue),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CreateActivityScreen()),
                ).then((_) => _loadData()),
              ),
              IconButton(
                icon: const Icon(Icons.refresh, color: AppColors.primaryBlue),
                onPressed: _loadData,
              ),
              IconButton(
                icon: const Icon(Icons.search, color: AppColors.primaryBlue),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SearchStudentScreen()),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _activities.isEmpty
              ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.task_alt, size: 64, color: AppColors.textTertiary.withOpacity(0.5)),
                const SizedBox(height: 16),
                const Text('No activities created yet',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                const SizedBox(height: 8),
                const Text('Tap + to create your first activity',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.textTertiary)),
              ],
            ),
          )
              : ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: _activities.length,
            itemBuilder: (context, index) => _activityCardWithButtons(_activities[index]),
          ),
        ),
      ],
    );
  }

  // ==================== PROGRESS TAB ====================
  Widget _buildProgressTab() {
    return const StudentProgressScreen();
  }

  // ==================== REPORTS TAB ====================
  Widget _buildReportsTab() {
    return const StudentReportScreen();
  }

  // ==================== PROFILE TAB ====================
  Widget _buildProfileTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 20),
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.primaryBlue.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                _teacherName.isNotEmpty ? _teacherName[0].toUpperCase() : 'T',
                style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: AppColors.primaryBlue),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(_teacherName,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primaryBlue.withOpacity(0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text('Teacher',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primaryBlue)),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () async {
                await _auth.logout();
                if (context.mounted) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  );
                }
              },
              icon: const Icon(Icons.logout, color: AppColors.errorRed),
              label: const Text('Logout', style: TextStyle(color: AppColors.errorRed)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.errorRed),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==================== HELPERS ====================

  Widget _statCard(String label, String value, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.85),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: color)),
            Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _activityCard(Map<String, dynamic> activity) {
    final name = activity['activityName'] ?? 'Untitled';
    final level = activity['difficultyLevel'] ?? 'Beginner';
    final code = activity['activityCode'] ?? '---';
    final status = activity['status'] ?? 'active';
    final isActive = status == 'active';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.85),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primaryBlue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.task_alt, color: AppColors.primaryBlue),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primaryBlue.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(level, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: AppColors.primaryBlue)),
                    ),
                    const SizedBox(width: 6),
                    Text('Code: $code', style: const TextStyle(fontSize: 11, color: AppColors.textTertiary)),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isActive ? AppColors.successGreen.withOpacity(0.12) : AppColors.textTertiary.withOpacity(0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              isActive ? 'Active' : 'Inactive',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: isActive ? AppColors.successGreen : AppColors.textTertiary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _activityCardWithButtons(Map<String, dynamic> activity) {
    final name = activity['activityName'] ?? 'Untitled';
    final level = activity['difficultyLevel'] ?? 'Beginner';
    final code = activity['activityCode'] ?? '---';
    final status = activity['status'] ?? 'active';
    final isActive = status == 'active';
    final id = activity['activityId'] ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.85),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => _showActivityDetails(activity),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.task_alt, color: AppColors.primaryBlue),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.primaryBlue.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(level, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: AppColors.primaryBlue)),
                        ),
                        const SizedBox(width: 6),
                        Text('Code: $code', style: const TextStyle(fontSize: 11, color: AppColors.textTertiary)),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: AppColors.primaryBlue, size: 22),
            onPressed: () => _navigateToEditActivity(activity),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: AppColors.errorRed, size: 22),
            onPressed: () => _showDeleteConfirmation(activity),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isActive ? AppColors.successGreen.withOpacity(0.12) : AppColors.textTertiary.withOpacity(0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              isActive ? 'Active' : 'Inactive',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: isActive ? AppColors.successGreen : AppColors.textTertiary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickAction(String label, IconData icon, Color color, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.85),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderGrey),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(height: 6),
              Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _reportStat(String label, String value, Color color) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: color)),
          Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textTertiary)),
        ],
      ),
    );
  }

  void _showActivityDetails(Map<String, dynamic> activity) {
    final name = activity['activityName'] ?? 'Untitled';
    final code = activity['activityCode'] ?? '---';
    final level = activity['difficultyLevel'] ?? 'Beginner';
    final status = activity['status'] ?? 'active';
    final dueDate = activity['dueDate'] ?? 'No due date';
    final description = activity['description'] ?? 'No description';
    final students = activity['assignedStudents'] ?? ['All Students'];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          name,
          style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Code', code),
            _buildDetailRow('Level', level),
            _buildDetailRow('Status', status),
            _buildDetailRow('Due Date', dueDate),
            _buildDetailRow('Students', students.join(', ')),
            const SizedBox(height: 8),
            const Text(
              'Description',
              style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textSecondary, fontSize: 12),
            ),
            const SizedBox(height: 4),
            Text(
              description,
              style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              _navigateToEditActivity(activity);
            },
            icon: const Icon(Icons.edit, size: 18),
            label: const Text('Edit'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 70,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToEditActivity(Map<String, dynamic> activity) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditActivityScreen(activityData: activity),
      ),
    );
    if (result == true) {
      _loadData();
    }
  }

  void _showDeleteConfirmation(Map<String, dynamic> activity) {
    final name = activity['activityName'] ?? 'Untitled';
    final id = activity['activityId'] ?? '';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Delete Activity',
          style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
        ),
        content: Text(
          'Are you sure you want to delete "$name"? This action cannot be undone.',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await _fs.deleteActivity(id);
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Activity deleted successfully!'),
                    backgroundColor: AppColors.successGreen,
                  ),
                );
                _loadData();
              } catch (e) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Failed to delete activity: $e'),
                    backgroundColor: AppColors.errorRed,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorRed,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}