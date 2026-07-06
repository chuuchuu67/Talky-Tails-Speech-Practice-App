import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/app_constants.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Stream of auth state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Sign Up with email, password, name, and role
  Future<User> signUp({
    required String email,
    required String password,
    required String name,
    required String role,
  }) async {
    try {
      final UserCredential userCredential =
      await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final User user = userCredential.user!;

      await user.updateDisplayName(name);

      await user.sendEmailVerification();

      await _firestore.collection(AppConstants.usersCollection).doc(user.uid).set({
        'uid': user.uid,
        'name': name,
        'email': email,
        'role': role,
        'emailVerified': false,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (role == AppConstants.roleParent) {
        await _firestore.collection('parents').doc(user.uid).set({
          'parentId': user.uid,
          'parentName': name,
          'email': email,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      if (role == AppConstants.roleTeacher) {
        await _firestore.collection('teachers').doc(user.uid).set({
          'teacherId': user.uid,
          'teacherName': name,
          'email': email,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      if (role == AppConstants.roleTherapist) {
        await _firestore.collection('therapists').doc(user.uid).set({
          'therapistId': user.uid,
          'therapistName': name,
          'email': email,
          'specialization': '',
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      return user;
    } catch (e) {
      rethrow;
    }
  }

  // Login with email and password
  Future<User> login({
    required String email,
    required String password,
  }) async {
    try {
      final UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final User user = userCredential.user!;

      if (!user.emailVerified) {
        await _auth.signOut();
        throw FirebaseAuthException(
          code: 'email-not-verified',
          message: 'Please verify your email before logging in. Check your inbox for the verification link.',
        );
      }

      return user;
    } catch (e) {
      rethrow;
    }
  }

  // Resend verification email
  Future<void> resendVerificationEmail() async {
    final user = _auth.currentUser;
    if (user != null && !user.emailVerified) {
      await user.sendEmailVerification();
    } else {
      throw Exception('No user found or email already verified');
    }
  }

  // Check if email is verified
  Future<bool> isEmailVerified() async {
    final user = _auth.currentUser;
    if (user != null) {
      await user.reload();
      return user.emailVerified;
    }
    return false;
  }

  // Logout
  Future<void> logout() async {
    await _auth.signOut();
  }

  // Save user role
  Future<void> saveRole(String uid, String role) async {
    await _firestore.collection(AppConstants.usersCollection).doc(uid).update({
      'role': role,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Get user role
  Future<String?> getRole(String uid) async {
    try {
      final DocumentSnapshot doc =
      await _firestore.collection(AppConstants.usersCollection).doc(uid).get();

      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        return data['role'] as String?;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Get user data
  Future<Map<String, dynamic>?> getUserData(String uid) async {
    try {
      final DocumentSnapshot doc =
      await _firestore.collection(AppConstants.usersCollection).doc(uid).get();

      if (doc.exists) {
        return doc.data() as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  // Check if email exists
  Future<bool> isEmailRegistered(String email) async {
    try {
      final QuerySnapshot result = await _firestore
          .collection(AppConstants.usersCollection)
          .where('email', isEqualTo: email)
          .limit(1)
          .get();
      return result.docs.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  // Delete account
  Future<void> deleteAccount() async {
    final user = _auth.currentUser;
    if (user != null) {
      await _firestore.collection(AppConstants.usersCollection).doc(user.uid).delete();
      await user.delete();
    }
  }

  // Reload current user
  Future<void> reloadUser() async {
    await _auth.currentUser?.reload();
  }
}