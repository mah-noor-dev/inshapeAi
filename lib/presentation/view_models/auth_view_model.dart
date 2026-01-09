import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;
import 'package:inshapeAi/data/services/firebase_service.dart';

class AuthViewModel extends ChangeNotifier {
  final auth.FirebaseAuth _firebaseAuth = auth.FirebaseAuth.instance;
  final FirebaseService _firebaseService = FirebaseService();

  auth.User? _user;
  auth.User? get user => _user;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  AuthViewModel() {
    _firebaseAuth.authStateChanges().listen(_onAuthStateChanged);
  }

  Future<void> _onAuthStateChanged(auth.User? firebaseUser) async {
    _user = firebaseUser;
    _isLoading = false;
    notifyListeners();
  }

  // ✅ UPDATED: Ab yeh 'name' bhi leta hai
  Future<String?> signUp(String email, String password, String name) async {
    try {
      auth.UserCredential userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user != null) {
        // Firebase Auth profile mein naam update karein
        try {
          await userCredential.user!.updateDisplayName(name);
        } catch (e) {
          // Agar display name update na bhi ho toh signup fail nahi hoga
          print('Note: Could not update display name: $e');
        }

        // Firestore mein document banayein, naam ke saath
        await _firebaseService.createUserDocument(userCredential.user!.uid, email, name);
      }
      return null; // Success
    } on auth.FirebaseAuthException catch (e) {
      // Better error messages for common cases
      switch (e.code) {
        case 'email-already-in-use':
          return 'This email is already registered. Please use a different email or login instead.';
        case 'invalid-email':
          return 'Please enter a valid email address.';
        case 'weak-password':
          return 'Password is too weak. Please use at least 6 characters.';
        case 'operation-not-allowed':
          return 'Email/password accounts are not enabled.';
        default:
          return e.message ?? 'An error occurred during signup. Please try again.';
      }
    } catch (e) {
      return 'An unexpected error occurred. Please try again.';
    }
  }

  Future<String?> logIn(String email, String password) async {
    try {
      await _firebaseAuth.signInWithEmailAndPassword(email: email, password: password);
      return null; // Success
    } on auth.FirebaseAuthException catch (e) {
      // Better error messages for common cases
      switch (e.code) {
        case 'user-not-found':
        case 'invalid-credential':
          return 'No account found with this email. Please check your email or sign up.';
        case 'wrong-password':
          return 'Incorrect password. Please try again.';
        case 'invalid-email':
          return 'Please enter a valid email address.';
        case 'user-disabled':
          return 'This account has been disabled. Please contact support.';
        case 'too-many-requests':
          return 'Too many failed attempts. Please try again later.';
        case 'network-request-failed':
          return 'Network error. Please check your internet connection.';
        default:
          return e.message ?? 'An error occurred during login. Please try again.';
      }
    } catch (e) {
      return 'An unexpected error occurred. Please try again.';
    }
  }

  Future<void> logOut() async {
    try {
      await _firebaseAuth.signOut();
    } catch (e) {
      print('Error during logout: $e');
      // Re-throw to handle in UI if needed
      rethrow;
    }
  }

  Future<String?> deleteAccount() async {
    try {
      if (_user != null) {
        await _firebaseService.deleteUserDocument(_user!.uid);
        await _user!.delete();
        return null; // Success
      }
      return "No user logged in to delete.";
    } on auth.FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'requires-recent-login':
          return 'Please login again to delete your account.';
        default:
          return e.message ?? 'Failed to delete account. Please try again.';
      }
    } catch (e) {
      return "An unexpected error occurred while deleting account.";
    }
  }
}