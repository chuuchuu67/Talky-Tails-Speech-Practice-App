import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants/app_colors.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';

class ReviewRecordingsScreen extends StatefulWidget {
  const ReviewRecordingsScreen({super.key});

  @override
  State<ReviewRecordingsScreen> createState() => _ReviewRecordingsScreenState();
}

class _ReviewRecordingsScreenState extends State<ReviewRecordingsScreen> {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();
  final AudioPlayer _audioPlayer = AudioPlayer();

  bool _isLoading = true;
  List<Map<String, dynamic>> _allRecordings = [];
  List<Map<String, dynamic>> _recordings = [];
  String _filter = 'All';
  String? _currentlyPlayingId;
  bool _isPlaying = false;

  final List<String> _filters = ['All', 'Pending', 'Reviewed'];

  @override
  void initState() {
    super.initState();
    _loadRecordings();
    _initAudioPlayer();
  }

  void _initAudioPlayer() {
    _audioPlayer.onPlayerComplete.listen((event) {
      if (mounted) {
        setState(() {
          _isPlaying = false;
          _currentlyPlayingId = null;
        });
      }
    });
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _loadRecordings() async {
    setState(() => _isLoading = true);

    try {
      final user = _authService.currentUser;
      if (user == null) {
        setState(() => _isLoading = false);
        return;
      }

      // Get ALL recordings (both pending and reviewed)
      final pendingRecordings = await _firestoreService.getPendingRecordings(user.uid);
      final reviewedRecordings = await _firestoreService.getReviewedRecordings(user.uid);

      // Combine all recordings
      List<Map<String, dynamic>> allRecordings = [];
      allRecordings.addAll(pendingRecordings);
      allRecordings.addAll(reviewedRecordings);

      // Enrich with child names
      List<Map<String, dynamic>> enrichedRecordings = [];
      for (var recording in allRecordings) {
        final childId = recording['childId'] ?? '';
        final childName = await _firestoreService.getChildName(childId);
        enrichedRecordings.add({
          ...recording,
          'childName': childName ?? 'Unknown Child',
        });
      }

      setState(() {
        _allRecordings = enrichedRecordings;
        _applyFilter();
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading recordings: $e');
      setState(() => _isLoading = false);
    }
  }

  void _applyFilter() {
    if (_filter == 'All') {
      _recordings = _allRecordings;
    } else {
      _recordings = _allRecordings.where((r) {
        final status = r['status'] ?? 'pending';
        return status.toLowerCase() == _filter.toLowerCase();
      }).toList();
    }
  }

  Future<void> _playRecording(String recordingId, String url) async {
    if (_currentlyPlayingId == recordingId && _isPlaying) {
      await _audioPlayer.stop();
      setState(() {
        _isPlaying = false;
        _currentlyPlayingId = null;
      });
      return;
    }

    try {
      setState(() {
        _currentlyPlayingId = recordingId;
        _isPlaying = true;
      });

      await _audioPlayer.play(UrlSource(url));
    } catch (e) {
      print('Error playing recording: $e');
      setState(() {
        _isPlaying = false;
        _currentlyPlayingId = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to play recording.'),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  Future<void> _updateRecordingStatus(String recordingId, String status) async {
    try {
      await _firestoreService.updateRecordingStatus(recordingId, status);

      // Reload all recordings to get updated list
      await _loadRecordings();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Recording marked as $status'),
          backgroundColor: status == 'reviewed'
              ? AppColors.successGreen
              : AppColors.warningOrange,
        ),
      );
    } catch (e) {
      print('Error updating recording status: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to update status.'),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Review Recordings',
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
            onPressed: _loadRecordings,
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
            // Stats
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  _buildStatCard('Total', '${_allRecordings.length}', AppColors.primaryBlue),
                  const SizedBox(width: 8),
                  _buildStatCard('Pending', '${_allRecordings.where((r) => r['status'] == 'pending').length}', AppColors.warningOrange),
                  const SizedBox(width: 8),
                  _buildStatCard('Reviewed', '${_allRecordings.where((r) => r['status'] == 'reviewed').length}', AppColors.successGreen),
                ],
              ),
            ),
            // Filter Chips
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _filters.map((filter) {
                    final isSelected = _filter == filter;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(filter),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            _filter = filter;
                            _applyFilter();
                          });
                        },
                        backgroundColor: Colors.white.withOpacity(0.6),
                        selectedColor: AppColors.primaryBlue,
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : AppColors.textSecondary,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(
                            color: isSelected ? AppColors.primaryBlue : AppColors.borderGrey,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 8),
            // Recordings List
            Expanded(
              child: _recordings.isEmpty
                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.mic_off,
                      size: 64,
                      color: AppColors.textTertiary.withOpacity(0.5),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'No recordings found',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Recordings will appear here when children submit their practice.',
                      textAlign: TextAlign.center,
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
                onRefresh: _loadRecordings,
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _recordings.length,
                  itemBuilder: (context, index) {
                    final recording = _recordings[index];
                    return _buildRecordingCard(recording);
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

  Widget _buildRecordingCard(Map<String, dynamic> recording) {
    final recordingId = recording['recordingId'] ?? '';
    final childName = recording['childName'] ?? 'Unknown Child';
    final word = recording['word'] ?? 'Word';
    final duration = recording['duration'] ?? 0;
    final status = recording['status'] ?? 'pending';
    final url = recording['recordingUrl'] ?? '';
    final isPending = status == 'pending';
    final isPlaying = _currentlyPlayingId == recordingId && _isPlaying;

    return Container(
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
        border: Border.all(
          color: isPending
              ? AppColors.warningOrange.withOpacity(0.3)
              : AppColors.successGreen.withOpacity(0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: isPending
                      ? AppColors.warningOrange.withOpacity(0.12)
                      : AppColors.successGreen.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isPending ? Icons.mic : Icons.check_circle,
                  color: isPending ? AppColors.warningOrange : AppColors.successGreen,
                  size: 22,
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
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Word: $word • ${duration.toStringAsFixed(1)}s',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isPending
                      ? AppColors.warningOrange.withOpacity(0.12)
                      : AppColors.successGreen.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  isPending ? 'Pending' : 'Reviewed',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: isPending ? AppColors.warningOrange : AppColors.successGreen,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              // Play Button
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: url.isNotEmpty
                      ? () => _playRecording(recordingId, url)
                      : null,
                  icon: Icon(
                    isPlaying ? Icons.stop : Icons.play_arrow,
                    color: AppColors.primaryBlue,
                    size: 18,
                  ),
                  label: Text(
                    isPlaying ? 'Stop' : 'Play Recording',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(
                      color: AppColors.primaryBlue,
                      width: 1.5,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Action Button (Review/Unreview)
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    final newStatus = isPending ? 'reviewed' : 'pending';
                    _updateRecordingStatus(recordingId, newStatus);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isPending
                        ? AppColors.successGreen
                        : AppColors.warningOrange,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  child: Text(
                    isPending ? 'Mark Reviewed' : 'Mark Pending',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}