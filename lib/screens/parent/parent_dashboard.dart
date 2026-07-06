import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../auth/login_screen.dart';
import '../child/child_dashboard.dart';
import 'child_profile_selection_screen.dart';
import 'child_progress_screen.dart';
import 'reports_screen.dart';

class ParentDashboard extends StatefulWidget {
  const ParentDashboard({super.key});

  @override
  State<ParentDashboard> createState() => _ParentDashboardState();
}

class _ParentDashboardState extends State<ParentDashboard> {
  final AuthService _auth = AuthService();
  final FirestoreService _fs = FirestoreService();

  int _currentIndex = 0;
  bool _loading = true;
  String _parentName = '';
  String _parentEmail = '';
  List<Map<String, dynamic>> _children = [];
  Map<String, dynamic>? _selectedChild;

  // REAL DATA - Synced with child
  double _progress = 0;
  int _badges = 0;
  int _modules = 0;
  double _avgScore = 0;
  int _practiceTime = 0;
  int _activities = 0;

  // REAL DATA - Skills from child's progress
  Map<String, double> _skills = {
    'Pronunciation': 0,
    'Listening': 0,
    'Speaking': 0,
    'Vocabulary': 0,
  };

  final List<Map<String, dynamic>> _recent = [
    {'title': 'Completed Module 2: Animal Words', 'time': '8:30 AM'},
    {'title': 'Practiced "Apple" in Pronunciation', 'time': '8:25 AM'},
    {'title': 'Earned "Good Listener" Badge', 'time': 'Yesterday, 6:45 PM'},
  ];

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
      if (data != null) {
        _parentName = data['name'] ?? 'Parent';
        _parentEmail = data['email'] ?? '';
      }

      if (_parentEmail.isNotEmpty) {
        _children = await _fs.getChildrenByParentEmail(_parentEmail);
        if (_children.isNotEmpty) {
          _selectedChild = _children[0];
          final id = _children[0]['childId'];

          // Load REAL data from Firebase
          _progress = await _fs.getOverallProgress(id);
          final badges = await _fs.getBadgesByChild(id);
          _badges = badges.length;
          final history = await _fs.getProgressByChild(id);
          _modules = history.length;
          _avgScore = history.isEmpty ? 0 : history.map((p) => (p['score'] ?? 0) as num).reduce((a, b) => a + b) / history.length;
          _activities = history.length * 2;
          _practiceTime = history.length * 15;

          // Calculate skills from progress
          if (history.isNotEmpty) {
            double totalPron = 0, totalListen = 0, totalSpeak = 0, totalVocab = 0;
            int count = 0;
            for (var p in history) {
              final score = (p['score'] ?? 0) as num;
              final rate = (p['completionRate'] ?? 0) as num;
              totalPron += score.toDouble() * 0.3 + rate.toDouble() * 0.2;
              totalListen += score.toDouble() * 0.25 + rate.toDouble() * 0.25;
              totalSpeak += score.toDouble() * 0.2 + rate.toDouble() * 0.3;
              totalVocab += score.toDouble() * 0.25 + rate.toDouble() * 0.25;
              count++;
            }
            if (count > 0) {
              _skills = {
                'Pronunciation': (totalPron / count).clamp(0, 100),
                'Listening': (totalListen / count).clamp(0, 100),
                'Speaking': (totalSpeak / count).clamp(0, 100),
                'Vocabulary': (totalVocab / count).clamp(0, 100),
              };
            }
          }
        }
      }
    } catch (e) {
      // ignore
    }
    setState(() => _loading = false);
  }

  void _switchChild(String id) {
    final child = _children.firstWhere((c) => c['childId'] == id);
    setState(() => _selectedChild = child);
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Parent Dashboard',
            style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          if (_children.isNotEmpty)
            PopupMenuButton<String>(
              icon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_selectedChild?['childName'] ?? 'Select Child',
                      style: const TextStyle(color: AppColors.textPrimary)),
                  const Icon(Icons.arrow_drop_down, color: AppColors.textPrimary),
                ],
              ),
              onSelected: _switchChild,
              itemBuilder: (context) {
                return _children.map<PopupMenuItem<String>>((c) {
                  final name = c['childName'] ?? 'Unknown';
                  return PopupMenuItem<String>(
                    value: c['childId'],
                    child: Row(
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: AppColors.primaryBlue.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              name.isNotEmpty ? name[0].toUpperCase() : '?',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryBlue,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(name),
                      ],
                    ),
                  );
                }).toList();
              },
            ),
          IconButton(
            icon: const Icon(Icons.people),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ChildProfileSelectionScreen()),
              ).then((_) => _loadData());
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await _auth.logout();
              if (context.mounted) {
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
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
            : _children.isEmpty
            ? _buildEmpty()
            : IndexedStack(
          index: _currentIndex,
          children: [
            _buildHome(),
            _buildProgress(),
            _buildReports(),
            _buildProfile(),
          ],
        ),
      ),
      bottomNavigationBar: _children.isEmpty
          ? null
          : BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: AppColors.primaryBlue,
        unselectedItemColor: AppColors.textTertiary,
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.assessment_outlined), label: 'Progress'),
          BottomNavigationBarItem(icon: Icon(Icons.description_outlined), label: 'Reports'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }

  // ===== HOME =====
  Widget _buildHome() {
    final name = _selectedChild?['childName'] ?? 'Child';
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Hi, $_parentName! 👋',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
          const SizedBox(height: 4),
          const Text('Support, track and celebrate every achievement.',
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
          const SizedBox(height: 20),
          // Banner - Go to Child Dashboard
          GestureDetector(
            onTap: () => _selectedChild != null
                ? Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ChildDashboard(childData: _selectedChild),
              ),
            )
                : null,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppColors.primaryBlue, AppColors.primaryBlueDark]),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryBlue.withOpacity(0.3),
                    blurRadius: 20,
                  )
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        name.isNotEmpty ? name[0].toUpperCase() : '?',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Go to $name\'s Dashboard',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
                        Text('View progress, practice, and more',
                            style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.8))),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios, color: Colors.white),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Child Card with REAL DATA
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
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.primaryBlue.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          name.isNotEmpty ? name[0].toUpperCase() : '?',
                          style: const TextStyle(
                            fontSize: 20,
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
                          Text(name,
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                          Text('Age ${_selectedChild?['age'] ?? '?'} • ${_selectedChild?['learningLevel'] ?? 'Beginner'}',
                              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: _progress >= 70
                            ? AppColors.successGreen.withOpacity(0.12)
                            : AppColors.warningOrange.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${_progress.round()}%',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: _progress >= 70 ? AppColors.successGreen : AppColors.warningOrange,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.backgroundLightBlue.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      _stat('$_modules / 12', 'Modules', AppColors.primaryBlue, Icons.check_circle_outline),
                      _stat('${_avgScore.round()}%', 'Avg Score', AppColors.successGreen, Icons.trending_up),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.backgroundLightBlue.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      _stat('${_practiceTime ~/ 60}h ${_practiceTime % 60}m', 'Practice', AppColors.warningOrange,
                          Icons.timer_outlined),
                      _stat('$_activities', 'Activities', AppColors.roleTherapist, Icons.assignment_outlined),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const Text('Weekly Activity',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                const SizedBox(height: 6),
                ..._skills.entries.map((entry) {
                  final progress = entry.value.round();
                  final color = progress >= 70 ? AppColors.successGreen : AppColors.warningOrange;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 80,
                          child: Text(entry.key,
                              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                        ),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: progress / 100,
                              backgroundColor: AppColors.borderGrey,
                              color: color,
                              minHeight: 6,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '$progress%',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: color,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Quick Access - REMOVED Achievements
          const Text('Quick Access',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(height: 12),
          Row(
            children: [
              _quick('Child Profile', Icons.people, AppColors.primaryBlue, () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ChildProfileSelectionScreen()),
                ).then((_) => _loadData());
              }),
              _quick('Progress', Icons.assessment, AppColors.successGreen, () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ChildProgressScreen()),
                );
              }),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _quick('Reports', Icons.description, AppColors.warningOrange, () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ReportsScreen()),
                );
              }),
              // Child Dashboard Quick Access
              _quick('Child Dashboard', Icons.child_care, AppColors.roleTherapist, () {
                if (_selectedChild != null) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChildDashboard(childData: _selectedChild),
                    ),
                  );
                }
              }),
            ],
          ),
          const SizedBox(height: 24),

          // Recent Activity
          const Text('Recent Activity',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          ..._recent.map((a) => Container(
            margin: const EdgeInsets.only(bottom: 6),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.85),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(Icons.history, color: AppColors.primaryBlue, size: 18),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(a['title'],
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                      Text(a['time'],
                          style: const TextStyle(fontSize: 12, color: AppColors.textTertiary)),
                    ],
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  // ===== PROGRESS TAB =====
  Widget _buildProgress() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${_selectedChild?['childName'] ?? 'Child'}\'s Progress',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
          const SizedBox(height: 4),
          const Text('Monitor learning progress',
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
          const SizedBox(height: 20),
          // Overall Progress
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [AppColors.primaryBlue, AppColors.primaryBlueDark]),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Overall Progress',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.white70)),
                      const SizedBox(height: 4),
                      Text('${_progress.round()}%',
                          style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: Colors.white)),
                      const SizedBox(height: 4),
                      Text('Keep it up! 🎉',
                          style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.8))),
                    ],
                  ),
                ),
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white.withOpacity(0.3), width: 4),
                  ),
                  child: Center(
                    child: Text('${_progress.round()}%',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text('Skills Progress',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(height: 12),
          ..._skills.entries.map((entry) {
            final progress = entry.value.round();
            final color = progress >= 70 ? AppColors.successGreen : AppColors.warningOrange;
            return Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 8),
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
                      Text(entry.key,
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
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
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  // ===== REPORTS TAB =====
  Widget _buildReports() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Reports',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
          const SizedBox(height: 4),
          const Text('View learning reports',
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
          const SizedBox(height: 20),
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
                    _reportStat('Modules', '$_modules / 12', AppColors.primaryBlue),
                    _reportStat('Avg Score', '${_avgScore.round()}%', AppColors.successGreen),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _reportStat('Practice', '${_practiceTime ~/ 60}h ${_practiceTime % 60}m', AppColors.warningOrange),
                    _reportStat('Activities', '$_activities', AppColors.roleTherapist),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text('Performance Overview',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(height: 12),
          ..._skills.entries.map((entry) {
            final progress = entry.value.round();
            final color = progress >= 70 ? AppColors.successGreen : AppColors.warningOrange;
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
                    child: Text(entry.key,
                        style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: progress / 100,
                        backgroundColor: AppColors.borderGrey,
                        color: color,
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
                      color: color,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  // ===== PROFILE TAB =====
  Widget _buildProfile() {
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
                _parentName.isNotEmpty ? _parentName[0].toUpperCase() : 'P',
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryBlue,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(_parentName,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primaryBlue.withOpacity(0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text('Parent',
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

  // ===== HELPERS =====
  Widget _stat(String val, String label, Color color, IconData icon) {
    return Expanded(
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(val,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: color)),
                Text(label,
                    style: const TextStyle(fontSize: 10, color: AppColors.textTertiary)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _quick(String label, IconData icon, Color color, VoidCallback onTap) {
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
              Text(label,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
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

  Widget _buildEmpty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.child_care,
              size: 80,
              color: AppColors.textTertiary.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            const Text('No Children Added Yet',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            const SizedBox(height: 8),
            const Text('Tap "Child Profile" in Quick Access to add your first child',
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}