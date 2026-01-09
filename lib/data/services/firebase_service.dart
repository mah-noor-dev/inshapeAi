// lib/data/services/firebase_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:inshapeAi/data/models/user_model.dart';
import 'package:inshapeAi/data/models/workout_model.dart';

class FirebaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> createUserDocument(String uid, String email, String name) async {
    final newUser = UserModel(uid: uid, email: email, name: name, createdAt: Timestamp.now());
    await _db.collection('users').doc(uid).set(newUser.toMap());
  }

  Stream<UserModel?> getUserProfileStream(String uid) {
    return _db.collection('users').doc(uid).snapshots().map(
          (snapshot) => snapshot.exists ? UserModel.fromFirestore(snapshot) : null,
    );
  }

  Future<void> updateUserProfile(UserModel user) async {
    await _db.collection('users').doc(user.uid).set(user.toMap(), SetOptions(merge: true));
  }

  Future<void> deleteUserDocument(String uid) async {
    final workoutQuery = await _db.collection('workouts').where('userId', isEqualTo: uid).get();
    for (var doc in workoutQuery.docs) {
      await doc.reference.delete();
    }
    await _db.collection('users').doc(uid).delete();
  }

  // ✅ Yeh function WorkoutViewModel ko chahiye
  Future<void> addWorkout(WorkoutSession workout) async {
    try {
      await _db.collection('workouts').add(workout.toMap());
    } catch (e) {
      print("Error adding workout: $e");
      rethrow;
    }
  }
}
