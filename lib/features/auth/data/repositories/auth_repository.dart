import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cantine_universitaire/features/auth/data/models/user_model.dart';
import 'package:cantine_universitaire/shared/services/firebase_service.dart';
import 'package:cantine_universitaire/shared/services/notification_service.dart';

class AuthRepository {
  final FirebaseAuth _auth = FirebaseService.auth;
  final FirebaseFirestore _firestore = FirebaseService.firestore;

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<UserModel> register({
    required String email,
    required String password,
    required String displayName,
    required String studentId,
    required String university,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final user = credential.user;
    if (user == null) throw Exception('Registration failed');

    await user.updateDisplayName(displayName);
    await user.sendEmailVerification();

    final fcmToken = await NotificationService.getToken();

    final userModel = UserModel(
      uid: user.uid,
      email: email,
      displayName: displayName,
      university: university,
      studentId: studentId,
      fcmToken: fcmToken,
    );

    await _firestore.collection('users').doc(user.uid).set(userModel.toMap());

    // Subscribe to notifications
    await NotificationService.subscribeToTopic('menu_updates');

    return userModel;
  }

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    final user = credential.user;
    if (user == null) throw Exception('Login failed');

    // Update FCM token
    final fcmToken = await NotificationService.getToken();
    if (fcmToken != null) {
      await _firestore.collection('users').doc(user.uid).update({
        'fcmToken': fcmToken,
      });
    }

    final doc = await _firestore.collection('users').doc(user.uid).get();
    if (doc.exists) {
      return UserModel.fromFirestore(doc);
    }

    return UserModel(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName ?? '',
      university: '',
      studentId: '',
    );
  }

  Future<void> logout() async {
    final user = _auth.currentUser;
    if (user != null) {
      await NotificationService.unsubscribeFromTopic('menu_updates');
      await _firestore.collection('users').doc(user.uid).update({
        'fcmToken': null,
      });
    }
    await _auth.signOut();
  }

  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  Future<UserModel?> getCurrentUserModel() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    final doc = await _firestore.collection('users').doc(user.uid).get();
    if (doc.exists) {
      return UserModel.fromFirestore(doc);
    }
    return null;
  }

  Future<void> updateWalletBalance(String userId, double amount) async {
    await _firestore.collection('users').doc(userId).update({
      'walletBalance': FieldValue.increment(amount),
    });
  }
}
