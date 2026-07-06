import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../auth/login_screen.dart';
import 'register_child_screen.dart';
import 'review_recordings_screen.dart';
import 'pronunciation_progress_screen.dart';
import 'provide_feedback_screen.dart';
import 'manage_reports_screen.dart';
import '../parent/edit_child_profile_screen.dart';

class TherapistDashboard extends StatefulWidget {
  const TherapistDashboard({super.key});

  @override
  State<TherapistDashboard> createState() => _TherapistDashboardState();
}

class _TherapistDashboardState extends State<TherapistDashboard> {
  final AuthService _auth = AuthService();
  final FirestoreService _fs = FirestoreService();

  int _currentIndex = 0;
  bool _loading = true;
  String _therapistName = 'Therapist';
  int _clientCount = 0;
  int _pendingRecordings = 0;
  int _feedbackCount = 0;
  List<Map<String, dynamic>> _recentRecordings = [];
  List<Map<String, dynamic>> _children = [];

  bool _isAdmin = false;
  List<Map<String, dynamic>> _pendingApprovals = [];
  final Set<String> _processingApprovalIds = {};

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
        _therapistName = data['name'] ?? 'Therapist';
        _isAdmin = data['isAdmin'] ?? false;
      }

      final children = await _fs.getChildrenByTherapist(user.uid);
      _children = children;
      _clientCount = children.length;

      final recordings = await _fs.getPendingRecordings(user.uid);
      _pendingRecordings = recordings.length;

      List<Map<String, dynamic>> enrichedRecordings = [];
      for (var recording in recordings.take(3).toList()) {
        final childId = recording['childId'] ?? '';
        final childName = await _fs.getChildName(childId);
        enrichedRecordings.add({
          ...recording,
          'childName': childName ?? 'Unknown Child',
        });
      }
      _recentRecordings = enrichedRecordings;

      int totalFeedback = 0;
      for (var child in children) {
        final feedback = await _fs.getFeedbackByChild(child['childId']);
        totalFeedback += feedback.length;
      }
      _feedbackCount = totalFeedback;

      if (_isAdmin) {
        _pendingApprovals = await _fs.getPendingApprovals();
      } else {
        _pendingApprovals = [];
      }
    } catch (e) {
      print('Error loading therapist dashboard data: $e');
    }
    if (!mounted) return;
    setState(() => _loading = false);
  }

  Future<void> _approveUser(String uid, String name) async {
    setState(() => _processingApprovalIds.add(uid));
    try {
      await _fs.approveUser(uid);
      if (!mounted) return;
      setState(() {
        _pendingApprovals.removeWhere((u) => u['uid'] == uid);
        _processingApprovalIds.remove(uid);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$name approved!'),
          backgroundColor: AppColors.successGreen,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _processingApprovalIds.remove(uid));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to approve: $e'),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  Future<void> _rejectUser(String uid, String name) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Reject User',
            style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        content: Text(
          'Are you sure you want to reject "$name"? They will not be able to log in.',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorRed,
              foregroundColor: Colors.white,
            ),
            child: const Text('Reject'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _processingApprovalIds.add(uid));
    try {
      await _fs.rejectUser(uid);
      if (!mounted) return;
      setState(() => {
        _pendingApprovals.removeWhere((u) => u['uid'] == uid),
        _processingApprovalIds.remove(uid),
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$name rejected.'),
          backgroundColor: AppColors.errorRed,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _processingApprovalIds.remove(uid));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to reject: $e'),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Therapist Dashboard',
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
            _buildRecordingsTab(),
            _buildClientsTab(),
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
          BottomNavigationBarItem(icon: Icon(Icons.mic_outlined), label: 'Recordings'),
          BottomNavigationBarItem(icon: Icon(Icons.people_outlined), label: 'Clients'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }

  // ==================== HOME TAB ====================
  Widget _buildHome() {
    return RefreshIndicator(
      onRefresh: _loadData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hi, Therapist $_therapistName! 🩺',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 4),
            const Text('Review and support your clients',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.textSecondary)),
            const SizedBox(height: 20),

            Row(
              children: [
                _statCard('Clients', '$_clientCount', AppColors.primaryBlue, Icons.people),
                const SizedBox(width: 12),
                _statCard('Pending', '$_pendingRecordings', AppColors.warningOrange, Icons.mic),
                const SizedBox(width: 12),
                _statCard('Feedback', '$_feedbackCount', AppColors.successGreen, Icons.feedback),
              ],
            ),
            const SizedBox(height: 24),

            if (_isAdmin) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.92),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.warningOrange.withOpacity(0.3),
                    width: 1.5,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.pending_actions, color: AppColors.warningOrange),
                        const SizedBox(width: 8),
                        const Text('Pending Approvals',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                        const SizedBox(width: 8),
                        if (_pendingApprovals.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.errorRed.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${_pendingApprovals.length}',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.errorRed),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (_pendingApprovals.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Center(
                          child: Text('No pending approvals right now',
                              style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                        ),
                      )
                    else
                      ..._pendingApprovals.map((user) => _approvalCard(user)),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],

            const Text('Recent Recordings',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            const SizedBox(height: 12),
            if (_recentRecordings.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.85),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(
                  child: Text('No pending recordings to review',
                      style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                ),
              )
            else
              ..._recentRecordings.map((recording) => _recordingCard(recording)),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => setState(() => _currentIndex = 1),
              child: const Text('View All Recordings'),
            ),
            const SizedBox(height: 24),

            const Text('Quick Access',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            const SizedBox(height: 12),
            Row(
              children: [
                _quickAction('Register Child', Icons.person_add, AppColors.primaryBlue,
                        () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterChildScreen()))
                        .then((_) => _loadData())),
                _quickAction('Review Recordings', Icons.mic, AppColors.warningOrange,
                        () => setState(() => _currentIndex = 1)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _quickAction('Provide Feedback', Icons.feedback, AppColors.successGreen,
                        () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProvideFeedbackScreen()))),
                _quickAction('Progress Reports', Icons.assessment, AppColors.roleTherapist,
                        () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageReportsScreen()))),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _approvalCard(Map<String, dynamic> user) {
    final uid = user['uid'] ?? '';
    final name = user['name'] ?? 'Unknown';
    final email = user['email'] ?? '';
    final role = user['role'] ?? '';
    final isProcessing = _processingApprovalIds.contains(uid);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderGrey),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    name.isNotEmpty ? name[0].toUpperCase() : '?',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name,
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                    Text(email,
                        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  role.isNotEmpty
                      ? '${role[0].toUpperCase()}${role.substring(1)}'
                      : role,
                  style: const TextStyle(
                      fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.primaryBlue),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: isProcessing ? null : () => _approveUser(uid, name),
                  icon: isProcessing
                      ? const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                      : const Icon(Icons.check, size: 16),
                  label: const Text('Approve'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.successGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: isProcessing ? null : () => _rejectUser(uid, name),
                  icon: const Icon(Icons.close, size: 16, color: AppColors.errorRed),
                  label: const Text('Reject', style: TextStyle(color: AppColors.errorRed)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.errorRed),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==================== RECORDINGS TAB ====================
  Widget _buildRecordingsTab() {
    return const ReviewRecordingsScreen();
  }

  // ==================== CLIENTS TAB ====================
  Widget _buildClientsTab() {
    return _buildClientsList();
  }

  Widget _buildClientsList() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              const Text(
                'My Clients',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.person_add, color: AppColors.primaryBlue),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RegisterChildScreen()),
                ).then((_) => _loadData()),
              ),
              IconButton(
                icon: const Icon(Icons.refresh, color: AppColors.primaryBlue),
                onPressed: _loadData,
              ),
            ],
          ),
        ),
        Expanded(
          child: _children.isEmpty
              ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.people,
                  size: 64,
                  color: AppColors.textTertiary.withOpacity(0.5),
                ),
                const SizedBox(height: 16),
                const Text(
                  'No clients registered yet',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Tap + to register a new child',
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
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _children.length,
              itemBuilder: (context, index) {
                final child = _children[index];
                return _buildClientCard(child);
              },
            ),
          ),
        ),
      ],
    );
  }

  void _navigateToEditChild(Map<String, dynamic> child) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditChildProfileScreen(
          childData: child,
        ),
      ),
    );
    if (result == true) {
      _loadData();
    }
  }

  Widget _buildClientCard(Map<String, dynamic> child) {
    final name = child['childName'] ?? 'Unknown';
    final age = child['age'] ?? '?';
    final level = child['learningLevel'] ?? 'Beginner';
    final parentName = child['parentName'] ?? 'Unknown Parent';
    final childId = child['childId'] ?? '';
    final imageUrl = child['profileImageUrl'] ?? '';

    final progress = child['progress'] ?? 0;
    final activities = child['activities'] ?? 0;
    final progressInt = (progress is double) ? progress.round() : (progress as int);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue.withOpacity(0.1),
                  shape: BoxShape.circle,
                  image: imageUrl.isNotEmpty
                      ? DecorationImage(
                    image: NetworkImage(imageUrl),
                    fit: BoxFit.cover,
                  )
                      : null,
                ),
                child: imageUrl.isEmpty
                    ? Center(
                  child: Text(
                    name.isNotEmpty ? name[0].toUpperCase() : '?',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                )
                    : null,
              ),
              const SizedBox(width: 14),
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
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.primaryBlue.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'Client',
                            style: TextStyle(
                              fontSize: 8,
                              fontWeight: FontWeight.w500,
                              color: AppColors.primaryBlue,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Text(
                          'Age $age • $level',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.primaryBlue.withOpacity(0.06),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'Parent: $parentName',
                              style: const TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w400,
                                color: AppColors.textTertiary,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, color: AppColors.primaryBlue, size: 22),
                    onPressed: () => _navigateToEditChild(child),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: AppColors.errorRed, size: 22),
                    onPressed: () {
                      _showDeleteClientConfirmation(childId, name);
                    },
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _buildClientStat('Progress', '$progressInt%', AppColors.primaryBlue),
              const SizedBox(width: 12),
              _buildClientStat('Recordings', '$activities', AppColors.warningOrange),
              const SizedBox(width: 12),
              _buildClientStat('Feedback', '0', AppColors.successGreen),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildClientStat(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.06),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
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
                fontSize: 10,
                fontWeight: FontWeight.w400,
                color: AppColors.textTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteClientConfirmation(String childId, String childName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Delete Client',
          style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
        ),
        content: Text(
          'Are you sure you want to delete "$childName"? This action cannot be undone.',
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
                await _fs.deleteChild(childId);
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Client deleted successfully!'),
                    backgroundColor: AppColors.successGreen,
                  ),
                );
                _loadData();
              } catch (e) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Failed to delete: $e'),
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
                _therapistName.isNotEmpty ? _therapistName[0].toUpperCase() : 'T',
                style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: AppColors.primaryBlue),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(_therapistName,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primaryBlue.withOpacity(0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _isAdmin ? 'Speech Therapist (Admin)' : 'Speech Therapist',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primaryBlue),
            ),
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
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.85),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: color.withOpacity(0.15),
            width: 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: color)),
            Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _recordingCard(Map<String, dynamic> recording) {
    final childName = recording['childName'] ?? 'Unknown Child';
    final word = recording['word'] ?? 'Word';
    final duration = recording['duration'] ?? 0;
    final status = recording['status'] ?? 'pending';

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
              shape: BoxShape.circle,
            ),
            child: Icon(
              status == 'pending' ? Icons.mic : Icons.check_circle,
              color: status == 'pending' ? AppColors.warningOrange : AppColors.successGreen,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(childName, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                Text('Word: $word • ${duration.toStringAsFixed(1)}s',
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: status == 'pending'
                  ? AppColors.warningOrange.withOpacity(0.12)
                  : AppColors.successGreen.withOpacity(0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              status == 'pending' ? 'Pending' : 'Reviewed',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: status == 'pending' ? AppColors.warningOrange : AppColors.successGreen,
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
}