import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import '../../../../core/error/exceptions.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> signIn({
    required String email,
    required String password,
  });

  Future<UserModel> signUp({
    required String name,
    required String email,
    required String password,
    required String mobileNumber,
  });

  Future<void> signOut();

  Future<UserModel?> getCurrentUser();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final FirebaseAuth firebaseAuth;
  final FirebaseDatabase database;

  AuthRemoteDataSourceImpl({
    required this.firebaseAuth,
    required this.database,
  });

  @override
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    try {
      print('🔐 Attempting sign in with: $email');

      // Sign in with Firebase Auth
      final userCredential = await firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      print('✅ Auth successful. UID: ${userCredential.user!.uid}');
      print('📍 Database URL: ${database.databaseURL}');
      print('📂 Reading from: users/${userCredential.user!.uid}');

      // Get user data from Realtime Database
      final ref = database.ref('users/${userCredential.user!.uid}');
      final snapshot = await ref.get();

      print('📊 Snapshot exists: ${snapshot.exists}');
      print('📊 Snapshot value: ${snapshot.value}');

      if (!snapshot.exists) {
        throw const AuthException('User data not found in database');
      }

      return UserModel.fromSnapshot(snapshot);
    } on FirebaseAuthException catch (e) {
      print('❌ FirebaseAuthException: ${e.code} - ${e.message}');
      throw AuthException(_getAuthErrorMessage(e.code));
    } on AuthException catch (e) {
      print('❌ AuthException: ${e.message}');
      rethrow;
    } catch (e) {
      print('❌ Unknown error: $e');
      throw AuthException('Sign in failed: $e');
    }
  }

  @override
  Future<UserModel> signUp({
    required String name,
    required String email,
    required String password,
    required String mobileNumber,
  }) async {
    try {
      print('📝 Attempting sign up with: $email');

      // Create user with Firebase Auth
      final userCredential = await firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      print('✅ Auth user created. UID: ${userCredential.user!.uid}');

      // Create user model
      final userModel = UserModel(
        uid: userCredential.user!.uid,
        name: name,
        email: email,
        mobileNumber: mobileNumber,
      );

      print('📍 Database URL: ${database.databaseURL}');
      print('💾 Saving to: users/${userModel.uid}');
      print('📦 Data: ${userModel.toJson()}');

      // Save user data to Realtime Database
      final ref = database.ref('users/${userModel.uid}');
      await ref.set(userModel.toJson());

      print('✅ User data saved successfully');

      // Verify the data was saved
      final snapshot = await ref.get();
      print('📊 Verification - Data exists: ${snapshot.exists}');
      print('📊 Verification - Data: ${snapshot.value}');

      return userModel;
    } on FirebaseAuthException catch (e) {
      print('❌ FirebaseAuthException: ${e.code} - ${e.message}');
      throw AuthException(_getAuthErrorMessage(e.code));
    } catch (e) {
      print('❌ Unknown error during signup: $e');
      throw AuthException('Sign up failed: $e');
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await firebaseAuth.signOut();
      print('✅ User signed out successfully');
    } catch (e) {
      print('❌ Sign out error: $e');
      throw AuthException(e.toString());
    }
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    try {
      final currentUser = firebaseAuth.currentUser;

      if (currentUser == null) {
        print('ℹ️ No current user');
        return null;
      }

      print('👤 Current user UID: ${currentUser.uid}');
      print('📂 Reading from: users/${currentUser.uid}');

      final snapshot = await database
          .ref('users/${currentUser.uid}')
          .get();

      print('📊 Snapshot exists: ${snapshot.exists}');

      if (!snapshot.exists) {
        print('⚠️ User data not found in database');
        return null;
      }

      return UserModel.fromSnapshot(snapshot);
    } catch (e) {
      print('❌ Get current user error: $e');
      throw AuthException(e.toString());
    }
  }

  String _getAuthErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No user found with this email';
      case 'wrong-password':
        return 'Incorrect password';
      case 'email-already-in-use':
        return 'An account already exists with this email';
      case 'invalid-email':
        return 'Invalid email address';
      case 'weak-password':
        return 'Password should be at least 6 characters';
      case 'network-request-failed':
        return 'Network error. Please check your connection';
      default:
        return 'Authentication failed. Please try again';
    }
  }
}