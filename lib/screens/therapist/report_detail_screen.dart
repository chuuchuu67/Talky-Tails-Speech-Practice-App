import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../services/firestore_service.dart';

class ReportDetailScreen extends StatelessWidget {
  final Map<String, dynamic> report;

  const ReportDetailScreen({super.key, required this.report});

  String _formatDate(Timestamp? timestamp) {
    if (timestamp == null) return 'Unknown date';
    final date = timestamp.toDate();
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Delete Report',
          style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
        ),
        content: const Text(
          'Are you sure you want to delete this report? This cannot be undone.',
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
    if (!context.mounted) return;

    final reportId = report['reportId'] ?? report['id'] ?? '';
    try {
      await FirestoreService().deleteReport(reportId);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Report deleted successfully!'),
          backgroundColor: AppColors.successGreen,
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete report: $e'),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // ============================================
    // 🔥 FAKE DEMO DATA - Replace with real data later
    // ============================================
    final childName = report['childName'] ?? 'Emma Johnson';
    final score = report['overallScore'] ?? 85;

    // Demo performance data
    final Map<String, dynamic> performanceData = {
      'totalActivities': report['performanceData']?['totalActivities'] ?? 24,
      'averageScore': report['performanceData']?['averageScore'] ?? 78,
      'recordingsReviewed': report['performanceData']?['recordingsReviewed'] ?? 12,
      'moduleBreakdown': report['performanceData']?['moduleBreakdown'] ?? [
        {'moduleName': 'Vowel Sounds', 'completionRate': 92, 'score': 88},
        {'moduleName': 'Consonant Blends', 'completionRate': 76, 'score': 72},
        {'moduleName': 'Word Families', 'completionRate': 85, 'score': 80},
        {'moduleName': 'Sentence Building', 'completionRate': 63, 'score': 58},
        {'moduleName': 'Storytelling', 'completionRate': 45, 'score': 42},
      ],
      'badgesEarned': report['performanceData']?['badgesEarned'] ?? [
        '🏅 Perfect Pronunciation',
        '⭐ 5-Day Streak',
        '🎯 Accuracy Master',
        '📚 Word Wizard',
      ],
      'therapistNotes': report['performanceData']?['therapistNotes'] ??
          'Emma has shown significant improvement in vowel pronunciation over the past 2 weeks. '
              'She struggles slightly with consonant blends like "bl" and "str" - recommend more focused '
              'practice on these sounds. Overall progress is excellent. Continue with current activities '
              'and introduce more complex sentence structures in the next session.',
    };

    final totalActivities = performanceData['totalActivities'] ?? 0;
    final averageScoreRaw = performanceData['averageScore'] ?? 0;
    final averageScore = averageScoreRaw is num ? averageScoreRaw.round() : averageScoreRaw;
    final moduleBreakdown = (performanceData['moduleBreakdown'] as List?) ?? [];
    final badgesEarned = (performanceData['badgesEarned'] as List?) ?? [];
    final recordingsReviewed = performanceData['recordingsReviewed'] ?? 0;
    final therapistNotes = (performanceData['therapistNotes'] ?? '').toString();

    // Check if we're using real or fake data
    final isUsingFakeData = report['childName'] == null;

    final double scoreValue = (score is num ? score.toDouble() : 0.0);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Report Details',
          style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        actions: [
          if (!isUsingFakeData)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: AppColors.errorRed),
              onPressed: () => _confirmDelete(context),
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
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Fake data indicator
                if (isUsingFakeData)
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: AppColors.warningOrange.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.warningOrange.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, color: AppColors.warningOrange),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '⚠️ Previewing with demo data. Connect to Firestore for real reports.',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.warningOrange,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Header card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primaryBlue, AppColors.primaryBlueDark],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryBlue.withOpacity(0.25),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              childName,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(Icons.calendar_today, size: 13, color: Colors.white.withOpacity(0.8)),
                                const SizedBox(width: 6),
                                Text(
                                  'Generated ${_formatDate(report['generatedDate'] as Timestamp?)}',
                                  style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.85)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 76,
                        height: 76,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white.withOpacity(0.35), width: 4),
                        ),
                        child: Center(
                          child: Text(
                            '${scoreValue.round()}%',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Quick stats grid
                Row(
                  children: [
                    _statCard('Avg Score', '$averageScore%', AppColors.successGreen, Icons.trending_up),
                    const SizedBox(width: 10),
                    _statCard('Activities', '$totalActivities', AppColors.primaryBlue, Icons.assignment_outlined),
                    const SizedBox(width: 10),
                    _statCard('Recordings', '$recordingsReviewed', AppColors.warningOrange, Icons.mic),
                  ],
                ),
                const SizedBox(height: 24),

                // Module breakdown
                _sectionTitle('Module Breakdown'),
                const SizedBox(height: 10),
                if (moduleBreakdown.isEmpty)
                  _emptySection('No module data recorded for this report.')
                else
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: _cardDecoration(),
                    child: Column(
                      children: moduleBreakdown.map((m) {
                        final map = (m as Map).cast<String, dynamic>();
                        final name = map['moduleName'] ?? map['name'] ?? 'Module';
                        final completion = ((map['completionRate'] ?? map['completion'] ?? 0) as num).toDouble().clamp(0, 100);
                        final moduleScore = map['score'] ?? 0;
                        final isLast = m == moduleBreakdown.last;

                        return Padding(
                          padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      name,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    'Score: $moduleScore',
                                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Expanded(
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: LinearProgressIndicator(
                                        value: completion / 100,
                                        backgroundColor: AppColors.borderGrey,
                                        color: completion >= 70
                                            ? AppColors.successGreen
                                            : AppColors.warningOrange,
                                        minHeight: 8,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    '${completion.round()}%',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: completion >= 70
                                          ? AppColors.successGreen
                                          : AppColors.warningOrange,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                const SizedBox(height: 24),

                // Badges earned
                _sectionTitle('Badges Earned'),
                const SizedBox(height: 10),
                if (badgesEarned.isEmpty)
                  _emptySection('No badges earned yet.')
                else
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: _cardDecoration(),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: badgesEarned.map((b) {
                        final badgeName = b is String ? b : (b['name'] ?? b.toString());
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.warningOrange.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.warningOrange.withOpacity(0.3)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.emoji_events, size: 16, color: AppColors.warningOrange),
                              const SizedBox(width: 6),
                              Text(
                                badgeName,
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
                  ),
                const SizedBox(height: 24),

                // Clinical notes
                _sectionTitle('Clinical Notes'),
                const SizedBox(height: 10),
                if (therapistNotes.isEmpty)
                  _emptySection('No clinical notes were added to this report.')
                else
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: _cardDecoration(),
                    child: Text(
                      therapistNotes,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textPrimary,
                        height: 1.5,
                      ),
                    ),
                  ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white.withOpacity(0.92),
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.04),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
    );
  }

  Widget _emptySection(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Text(
        message,
        style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
      ),
    );
  }

  Widget _statCard(String label, String value, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.15)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 6),
            Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: color)),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}