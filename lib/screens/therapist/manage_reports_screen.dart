import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/constants/app_colors.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import 'report_detail_screen.dart';

class ManageReportsScreen extends StatefulWidget {
  const ManageReportsScreen({super.key});

  @override
  State<ManageReportsScreen> createState() => _ManageReportsScreenState();
}

class _ManageReportsScreenState extends State<ManageReportsScreen> {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();

  bool _isLoading = true;
  List<Map<String, dynamic>> _children = [];
  List<Map<String, dynamic>> _reports = [];
  String _selectedChildId = '';
  bool _isGenerating = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final user = _authService.currentUser;
      if (user == null) return;

      // Get children
      final children = await _firestoreService.getChildrenByTherapist(user.uid);

      if (!mounted) return;
      setState(() {
        _children = children;
        if (children.isNotEmpty &&
            !children.any((c) => c['childId'] == _selectedChildId)) {
          _selectedChildId = children[0]['childId'];
        }
      });

      // Load reports for each child
      List<Map<String, dynamic>> allReports = [];
      for (var child in children) {
        final reports = await _firestoreService.getReportsByChild(child['childId']);
        final childName = child['childName'] ?? 'Unknown';
        for (var report in reports) {
          report['childName'] = childName;
          allReports.add(report);
        }
      }

      if (!mounted) return;
      setState(() {
        _reports = allReports;
        _isLoading = false;
      });
    } catch (e) {
      // ignore: avoid_print
      print('Error loading reports: $e');
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  // Optional clinical notes/recommendations, collected before generating a
  // report — this is what makes the therapist's report a "detailed" one.
  Future<String?> _promptForNotes() async {
    final notesController = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Clinical Notes (Optional)',
          style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
        ),
        content: TextField(
          controller: notesController,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: 'Add observations, recommendations, or notes for this report...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, null),
            child: const Text('Skip'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, notesController.text.trim()),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: Colors.white,
            ),
            child: const Text('Add to Report'),
          ),
        ],
      ),
    );
  }

  Future<void> _generateReport() async {
    if (_selectedChildId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a child.'),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    // Ask for optional clinical notes before generating.
    final notes = await _promptForNotes();
    if (!mounted) return;

    setState(() => _isGenerating = true);

    try {
      final user = _authService.currentUser;
      if (user == null) return;

      // Core progress data
      final progress = await _firestoreService.getOverallProgress(_selectedChildId);
      final history = await _firestoreService.getProgressByChild(_selectedChildId);

      final avgScore = history.isEmpty
          ? 0
          : history.map((p) => (p['score'] ?? 0) as num).reduce((a, b) => a + b) /
          history.length;

      // ===== Extra detail for the therapist's report =====
      // Module-by-module breakdown
      final modules = await _firestoreService.getAllModules();
      final Map<String, String> moduleNames = {
        for (final m in modules) (m['moduleId'] ?? '') as String: (m['moduleName'] ?? 'Module') as String,
      };
      final moduleBreakdown = history.map((p) {
        return {
          'moduleName': moduleNames[p['moduleId']] ?? 'Module',
          'score': p['score'] ?? 0,
          'completionRate': p['completionRate'] ?? 0,
        };
      }).toList();

      // Badges earned
      final badges = await _firestoreService.getBadgesByChild(_selectedChildId);
      final badgeNames = badges.map((b) => (b['badgeName'] ?? 'Badge').toString()).toList();

      // Recordings reviewed vs pending
      final recordings = await _firestoreService.getRecordingsByChild(_selectedChildId);
      final reviewedCount = recordings.where((r) => r['status'] != 'pending').length;

      final performanceData = {
        'totalActivities': history.length,
        'averageScore': avgScore,
        'completionRate': progress,
        'generatedAt': DateTime.now().toIso8601String(),
        'moduleBreakdown': moduleBreakdown,
        'badgesEarned': badgeNames,
        'recordingsReviewed': reviewedCount,
        'therapistNotes': notes ?? '',
      };

      await _firestoreService.generateReport(
        childId: _selectedChildId,
        overallScore: progress,
        performanceData: performanceData,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Detailed report generated successfully! 📊'),
          backgroundColor: AppColors.successGreen,
        ),
      );

      setState(() => _isGenerating = false);
      _loadData();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Failed to generate report: $e';
        _isGenerating = false;
      });
    }
  }

  Future<void> _deleteReport(String reportId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Delete Report',
          style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
        ),
        content: const Text(
          'Are you sure you want to delete this report?',
          style: TextStyle(color: AppColors.textSecondary),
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
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await _firestoreService.deleteReport(reportId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Report deleted successfully!'),
          backgroundColor: AppColors.successGreen,
        ),
      );
      _loadData();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete report: $e'),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  String _formatDate(Timestamp? timestamp) {
    if (timestamp == null) return 'Unknown date';
    final date = timestamp.toDate();
    return '${date.day}/${date.month}/${date.year}';
  }

  // Tapping a report now opens a full detail PAGE instead of a small dialog.
  void _showReportDetails(Map<String, dynamic> report) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ReportDetailScreen(report: report),
      ),
    );
    // The detail screen pops with `true` if the report was deleted there.
    if (result == true) {
      _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Manage Reports',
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
            onPressed: _isLoading ? null : _loadData,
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
            : RefreshIndicator(
          onRefresh: _loadData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Child Selector for Report Generation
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
                      value: _selectedChildId.isEmpty ? null : _selectedChildId,
                      isExpanded: true,
                      hint: const Text('Select a child'),
                      icon: const Icon(
                        Icons.arrow_drop_down,
                        color: AppColors.primaryBlue,
                      ),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                      items: _children.map((child) {
                        final name = child['childName'] ?? 'Unknown';
                        return DropdownMenuItem<String>(
                          value: child['childId'],
                          child: Text(name, overflow: TextOverflow.ellipsis),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedChildId = value!;
                        });
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Generate Report Button
                PrimaryButton(
                  text: 'Generate Detailed Report',
                  onPressed: _isGenerating ? null : _generateReport,
                  isLoading: _isGenerating,
                  width: double.infinity,
                ),
                const SizedBox(height: 6),
                const Text(
                  'Includes module breakdown, badges earned, recordings reviewed, and your clinical notes.',
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),

                if (_errorMessage != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.errorRed,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                  ),
                ],

                const SizedBox(height: 20),

                // Reports List
                const Text(
                  'Recent Reports',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Tap a report to view the full detailed breakdown',
                  style: TextStyle(fontSize: 12, color: AppColors.textTertiary),
                ),
                const SizedBox(height: 12),

                if (_reports.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.85),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(
                      child: Text(
                        'No reports generated yet',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  )
                else
                  ..._reports.map((report) {
                    final childName = report['childName'] ?? 'Unknown';
                    final score = report['overallScore'] ?? 0;
                    final date = report['generatedDate'] as Timestamp?;
                    final formattedDate = _formatDate(date);
                    final reportId = report['reportId'] ?? '';

                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.85),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          // FIX: this whole info area is now tappable and
                          // opens the detailed report dialog.
                          Expanded(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => _showReportDetails(report),
                              child: Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryBlue.withOpacity(0.08),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(
                                      Icons.description,
                                      color: AppColors.primaryBlue,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          childName,
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Score: $score% • $formattedDate',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              color: AppColors.errorRed,
                              size: 20,
                            ),
                            onPressed: () => _deleteReport(reportId),
                          ),
                        ],
                      ),
                    );
                  }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}