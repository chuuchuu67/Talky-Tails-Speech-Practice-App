import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/app_constants.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Helper: sort a list of Firestore documents by a Timestamp field,
  // newest first, without requiring a Firestore composite index.
  void _sortByTimestampDesc(
      List<Map<String, dynamic>> docs, String field) {
    docs.sort((a, b) {
      final aTime = a[field];
      final bTime = b[field];
      if (aTime is Timestamp && bTime is Timestamp) {
        return bTime.compareTo(aTime);
      }
      if (aTime is! Timestamp) return -1;
      if (bTime is! Timestamp) return 1;
      return 0;
    });
  }

  void _sortByTimestampAsc(
      List<Map<String, dynamic>> docs, String field) {
    docs.sort((a, b) {
      final aTime = a[field];
      final bTime = b[field];
      if (aTime is Timestamp && bTime is Timestamp) {
        return aTime.compareTo(bTime);
      }
      if (aTime is! Timestamp) return 1;
      if (bTime is! Timestamp) return -1;
      return 0;
    });
  }

  // ==================== USER OPERATIONS ====================

  // Get user data
  Future<Map<String, dynamic>?> getUserData(String uid) async {
    try {
      final doc = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(uid)
          .get();
      if (doc.exists) {
        return doc.data();
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Update user profile
  Future<void> updateUserProfile(String uid, Map<String, dynamic> data) async {
    await _firestore
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .update({
      ...data,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ==================== CHILD OPERATIONS ====================

  // Register a new child
  Future<void> registerChild({
    required String childName,
    required int age,
    required String learningLevel,
    required String parentName,
    required String parentEmail,
    required String parentContact,
    required String therapistId,
    String? profileImageUrl,
  }) async {
    final docRef = _firestore.collection(AppConstants.childrenCollection).doc();
    await docRef.set({
      'childId': docRef.id,
      'childName': childName,
      'age': age,
      'learningLevel': learningLevel,
      'parentName': parentName,
      'parentEmail': parentEmail.toLowerCase(),
      'parentContact': parentContact,
      'therapistId': therapistId,
      'profileImageUrl': profileImageUrl ?? '',
      'progress': 0,
      'activities': 0,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Get ALL children from Firestore (for teachers to see all students)
  Future<List<Map<String, dynamic>>> getAllChildren() async {
    try {
      final query = await _firestore
          .collection(AppConstants.childrenCollection)
          .get();
      return query.docs.map((doc) => doc.data()).toList();
    } catch (e) {
      print('getAllChildren error: $e');
      return [];
    }
  }

  // Get children by parent email (for parent dashboard)
  Future<List<Map<String, dynamic>>> getChildrenByParentEmail(String parentEmail) async {
    try {
      final query = await _firestore
          .collection(AppConstants.childrenCollection)
          .where('parentEmail', isEqualTo: parentEmail.toLowerCase())
          .get();
      return query.docs.map((doc) => doc.data()).toList();
    } catch (e) {
      print('getChildrenByParentEmail error: $e');
      return [];
    }
  }

  // Get all children for a therapist/parent
  Future<List<Map<String, dynamic>>> getChildrenByTherapist(String therapistId) async {
    try {
      final query = await _firestore
          .collection(AppConstants.childrenCollection)
          .where('therapistId', isEqualTo: therapistId)
          .get();

      final children = query.docs.map((doc) => doc.data()).toList();
      _sortByTimestampDesc(children, 'createdAt');
      return children;
    } catch (e) {
      print('getChildrenByTherapist error: $e');
      return [];
    }
  }

  // Get child by ID
  Future<Map<String, dynamic>?> getChildById(String childId) async {
    try {
      final doc = await _firestore
          .collection(AppConstants.childrenCollection)
          .doc(childId)
          .get();
      if (doc.exists) {
        return doc.data();
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Get child name by ID
  Future<String?> getChildName(String childId) async {
    try {
      final doc = await _firestore
          .collection(AppConstants.childrenCollection)
          .doc(childId)
          .get();
      if (doc.exists) {
        return doc.data()?['childName'] as String?;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Update child profile
  Future<void> updateChild(String childId, Map<String, dynamic> data) async {
    await _firestore
        .collection(AppConstants.childrenCollection)
        .doc(childId)
        .update({
      ...data,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Delete child profile
  Future<void> deleteChild(String childId) async {
    await _firestore
        .collection(AppConstants.childrenCollection)
        .doc(childId)
        .delete();
  }

  // ==================== APPROVAL SYSTEM ====================

  // Get all users pending approval (used only by the admin therapist)
  Future<List<Map<String, dynamic>>> getPendingApprovals() async {
    try {
      final query = await _firestore
          .collection(AppConstants.usersCollection)
          .where('isApproved', isEqualTo: false)
          .get();

      return query.docs.map((doc) {
        final data = doc.data();
        data['uid'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      print('getPendingApprovals error: $e');
      return [];
    }
  }

  Future<void> approveUser(String uid) async {
    await _firestore.collection(AppConstants.usersCollection).doc(uid).update({
      'isApproved': true,
      'rejected': false,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> rejectUser(String uid) async {
    await _firestore.collection(AppConstants.usersCollection).doc(uid).update({
      'isApproved': false,
      'rejected': true,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<bool> adminTherapistExists() async {
    try {
      final query = await _firestore
          .collection(AppConstants.usersCollection)
          .where('role', isEqualTo: AppConstants.roleTherapist)
          .where('isAdmin', isEqualTo: true)
          .limit(1)
          .get();
      return query.docs.isNotEmpty;
    } catch (e) {
      print('adminTherapistExists error: $e');
      return true;
    }
  }

  // ==================== ACTIVITY OPERATIONS ====================

  Future<void> createActivity({
    required String activityName,
    required String activityCode,
    required String difficultyLevel,
    required String description,
    required String teacherId,
    required String dueDate,
    required List<String> assignedStudents,
  }) async {
    try {
      final docRef = _firestore.collection('activities').doc();
      await docRef.set({
        'activityId': docRef.id,
        'activityName': activityName,
        'activityCode': activityCode,
        'difficultyLevel': difficultyLevel,
        'description': description,
        'teacherId': teacherId,
        'dueDate': dueDate,
        'assignedStudents': assignedStudents,
        'status': 'active',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      print('✅ Activity created: $activityName');
    } catch (e) {
      print('❌ createActivity error: $e');
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getActivitiesByTeacher(String teacherId) async {
    try {
      final query = await _firestore
          .collection('activities')
          .where('teacherId', isEqualTo: teacherId)
          .get();

      final activities = query.docs.map((doc) => doc.data()).toList();
      _sortByTimestampDesc(activities, 'createdAt');
      return activities;
    } catch (e) {
      print('getActivitiesByTeacher error: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getAllActivities() async {
    try {
      final query = await _firestore
          .collection('activities')
          .where('status', isEqualTo: 'active')
          .get();
      final activities = query.docs.map((doc) => doc.data()).toList();
      _sortByTimestampDesc(activities, 'createdAt');
      return activities;
    } catch (e) {
      print('❌ getAllActivities error: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>?> getActivityByCode(String code) async {
    try {
      final query = await _firestore
          .collection('activities')
          .where('activityCode', isEqualTo: code)
          .limit(1)
          .get();
      if (query.docs.isNotEmpty) {
        return query.docs.first.data();
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<void> updateActivity(String activityId, Map<String, dynamic> data) async {
    await _firestore
        .collection('activities')
        .doc(activityId)
        .update({
      ...data,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteActivity(String activityId) async {
    await _firestore
        .collection('activities')
        .doc(activityId)
        .delete();
  }

  // ==================== MODULE OPERATIONS ====================

  Future<void> createModule({
    required String activityId,
    required String moduleName,
    required String moduleDescription,
  }) async {
    final docRef = _firestore.collection('modules').doc();
    await docRef.set({
      'moduleId': docRef.id,
      'activityId': activityId,
      'moduleName': moduleName,
      'moduleDescription': moduleDescription,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<List<Map<String, dynamic>>> getModulesByActivity(String activityId) async {
    try {
      final query = await _firestore
          .collection('modules')
          .where('activityId', isEqualTo: activityId)
          .get();
      final modules = query.docs.map((doc) => doc.data()).toList();
      _sortByTimestampAsc(modules, 'createdAt');
      return modules;
    } catch (e) {
      print('getModulesByActivity error: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getAllModules() async {
    try {
      final query = await _firestore
          .collection('modules')
          .get();
      return query.docs.map((doc) => doc.data()).toList();
    } catch (e) {
      print('getAllModules error: $e');
      return [];
    }
  }

  // ==================== PROGRESS OPERATIONS ====================

  Future<void> saveProgress({
    required String childId,
    required String moduleId,
    required int score,
    required double completionRate,
  }) async {
    final docRef = _firestore.collection('progress').doc();
    await docRef.set({
      'progressId': docRef.id,
      'childId': childId,
      'moduleId': moduleId,
      'score': score,
      'completionRate': completionRate,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<List<Map<String, dynamic>>> getProgressByChild(String childId) async {
    try {
      final query = await _firestore
          .collection('progress')
          .where('childId', isEqualTo: childId)
          .get();
      final progress = query.docs.map((doc) => doc.data()).toList();
      _sortByTimestampDesc(progress, 'createdAt');
      return progress;
    } catch (e) {
      print('getProgressByChild error: $e');
      return [];
    }
  }

  Future<double> getOverallProgress(String childId) async {
    try {
      final progress = await getProgressByChild(childId);
      if (progress.isEmpty) return 0.0;
      double total = 0;
      for (var item in progress) {
        total += (item['completionRate'] ?? 0);
      }
      return total / progress.length;
    } catch (e) {
      return 0.0;
    }
  }

  Future<Map<String, dynamic>?> getProgressByChildAndModule(
      String childId,
      String moduleId,
      ) async {
    try {
      final query = await _firestore
          .collection('progress')
          .where('childId', isEqualTo: childId)
          .where('moduleId', isEqualTo: moduleId)
          .limit(1)
          .get();
      if (query.docs.isNotEmpty) {
        return query.docs.first.data();
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // ==================== BADGE OPERATIONS ====================

  Future<void> awardBadge({
    required String childId,
    required String badgeName,
    required String badgeDescription,
  }) async {
    final docRef = _firestore.collection('badges').doc();
    await docRef.set({
      'badgeId': docRef.id,
      'childId': childId,
      'badgeName': badgeName,
      'badgeDescription': badgeDescription,
      'earnedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<List<Map<String, dynamic>>> getBadgesByChild(String childId) async {
    try {
      final query = await _firestore
          .collection('badges')
          .where('childId', isEqualTo: childId)
          .get();
      final badges = query.docs.map((doc) => doc.data()).toList();
      _sortByTimestampDesc(badges, 'earnedAt');
      return badges;
    } catch (e) {
      print('getBadgesByChild error: $e');
      return [];
    }
  }

  Future<bool> hasBadge(String childId, String badgeName) async {
    try {
      final query = await _firestore
          .collection('badges')
          .where('childId', isEqualTo: childId)
          .where('badgeName', isEqualTo: badgeName)
          .limit(1)
          .get();
      return query.docs.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  // ==================== RECORDING OPERATIONS ====================

  Future<void> saveRecording({
    required String childId,
    required String recordingUrl,
    required String word,
    required double duration,
  }) async {
    final docRef = _firestore.collection('recordings').doc();
    await docRef.set({
      'recordingId': docRef.id,
      'childId': childId,
      'recordingUrl': recordingUrl,
      'word': word,
      'duration': duration,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<List<Map<String, dynamic>>> getRecordingsByChild(String childId) async {
    try {
      final query = await _firestore
          .collection('recordings')
          .where('childId', isEqualTo: childId)
          .get();
      final recordings = query.docs.map((doc) => doc.data()).toList();
      _sortByTimestampDesc(recordings, 'createdAt');
      return recordings;
    } catch (e) {
      print('getRecordingsByChild error: $e');
      return [];
    }
  }

  // Get pending recordings for a therapist
  Future<List<Map<String, dynamic>>> getPendingRecordings(String therapistId) async {
    try {
      final children = await getChildrenByTherapist(therapistId);
      final childIds = children.map((c) => c['childId'] as String).toList();

      if (childIds.isEmpty) return [];

      final query = await _firestore
          .collection('recordings')
          .where('childId', whereIn: childIds)
          .where('status', isEqualTo: 'pending')
          .get();
      final recordings = query.docs.map((doc) => doc.data()).toList();
      _sortByTimestampDesc(recordings, 'createdAt');
      return recordings;
    } catch (e) {
      print('getPendingRecordings error: $e');
      return [];
    }
  }

  // Get reviewed recordings for a therapist
  Future<List<Map<String, dynamic>>> getReviewedRecordings(String therapistId) async {
    try {
      final children = await getChildrenByTherapist(therapistId);
      final childIds = children.map((c) => c['childId'] as String).toList();

      if (childIds.isEmpty) return [];

      final query = await _firestore
          .collection('recordings')
          .where('childId', whereIn: childIds)
          .where('status', isEqualTo: 'reviewed')
          .get();
      final recordings = query.docs.map((doc) => doc.data()).toList();
      _sortByTimestampDesc(recordings, 'createdAt');
      return recordings;
    } catch (e) {
      print('getReviewedRecordings error: $e');
      return [];
    }
  }

  // Update recording status
  Future<void> updateRecordingStatus(String recordingId, String status) async {
    await _firestore
        .collection('recordings')
        .doc(recordingId)
        .update({
      'status': status,
      'reviewedAt': FieldValue.serverTimestamp(),
    });
  }

  // ==================== FEEDBACK OPERATIONS ====================

  // Save feedback
  Future<void> saveFeedback({
    required String childId,
    required String therapistId,
    required String feedbackText,
    required int rating,
    required List<String> improvementAreas,
  }) async {
    final docRef = _firestore.collection('feedback').doc();
    await docRef.set({
      'feedbackId': docRef.id,
      'childId': childId,
      'therapistId': therapistId,
      'feedbackText': feedbackText,
      'rating': rating,
      'improvementAreas': improvementAreas,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Get feedback for a child
  Future<List<Map<String, dynamic>>> getFeedbackByChild(String childId) async {
    try {
      final query = await _firestore
          .collection('feedback')
          .where('childId', isEqualTo: childId)
          .get();
      final feedback = query.docs.map((doc) => doc.data()).toList();
      _sortByTimestampDesc(feedback, 'createdAt');
      return feedback;
    } catch (e) {
      print('getFeedbackByChild error: $e');
      return [];
    }
  }

  // Get feedback by therapist
  Future<List<Map<String, dynamic>>> getFeedbackByTherapist(String therapistId) async {
    try {
      final query = await _firestore
          .collection('feedback')
          .where('therapistId', isEqualTo: therapistId)
          .get();
      final feedback = query.docs.map((doc) => doc.data()).toList();
      _sortByTimestampDesc(feedback, 'createdAt');
      return feedback;
    } catch (e) {
      print('getFeedbackByTherapist error: $e');
      return [];
    }
  }

  // ==================== REPORT OPERATIONS ====================

  // Generate a report for a child
  Future<void> generateReport({
    required String childId,
    required double overallScore,
    required Map<String, dynamic> performanceData,
  }) async {
    final docRef = _firestore.collection('reports').doc();
    await docRef.set({
      'reportId': docRef.id,
      'childId': childId,
      'overallScore': overallScore,
      'performanceData': performanceData,
      'generatedDate': FieldValue.serverTimestamp(),
    });
  }

  // Get reports for a child
  Future<List<Map<String, dynamic>>> getReportsByChild(String childId) async {
    try {
      final query = await _firestore
          .collection('reports')
          .where('childId', isEqualTo: childId)
          .get();
      final reports = query.docs.map((doc) => doc.data()).toList();
      _sortByTimestampDesc(reports, 'generatedDate');
      return reports;
    } catch (e) {
      print('getReportsByChild error: $e');
      return [];
    }
  }

  // Update a report
  Future<void> updateReport(String reportId, Map<String, dynamic> data) async {
    await _firestore
        .collection('reports')
        .doc(reportId)
        .update({
      ...data,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Delete a report
  Future<void> deleteReport(String reportId) async {
    await _firestore
        .collection('reports')
        .doc(reportId)
        .delete();
  }

  // ==================== AUDIO PRONUNCIATION OPERATIONS ====================

  // Add audio pronunciation
  Future<void> addAudioPronunciation({
    required String word,
    required String audioUrl,
    required String category,
  }) async {
    final docRef = _firestore.collection('audio_pronunciation').doc();
    await docRef.set({
      'audioId': docRef.id,
      'word': word,
      'audioUrl': audioUrl,
      'category': category,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Get audio by category
  Future<List<Map<String, dynamic>>> getAudioByCategory(String category) async {
    try {
      final query = await _firestore
          .collection('audio_pronunciation')
          .where('category', isEqualTo: category)
          .get();
      final audio = query.docs.map((doc) => doc.data()).toList();
      audio.sort((a, b) =>
          (a['word'] ?? '').toString().compareTo((b['word'] ?? '').toString()));
      return audio;
    } catch (e) {
      print('getAudioByCategory error: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getAllAudio() async {
    try {
      final query = await _firestore
          .collection('audio_pronunciation')
          .orderBy('word')
          .get();
      return query.docs.map((doc) => doc.data()).toList();
    } catch (e) {
      return [];
    }
  }

  // ==================== REAL-TIME LISTENERS ====================

  Stream<QuerySnapshot> streamProgress(String childId) {
    return _firestore
        .collection('progress')
        .where('childId', isEqualTo: childId)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Stream<QuerySnapshot> streamBadges(String childId) {
    return _firestore
        .collection('badges')
        .where('childId', isEqualTo: childId)
        .orderBy('earnedAt', descending: true)
        .snapshots();
  }

  Stream<QuerySnapshot> streamFeedback(String childId) {
    return _firestore
        .collection('feedback')
        .where('childId', isEqualTo: childId)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Stream<QuerySnapshot> streamChildren(String therapistId) {
    return _firestore
        .collection('children')
        .where('therapistId', isEqualTo: therapistId)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }
}