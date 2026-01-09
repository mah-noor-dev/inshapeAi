// lib/data/models/workout_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class WorkoutSession {
  String? id; // Firestore document ID
  final String userId;
  final String workoutType;
  final String workoutName;
  final Timestamp startTime;
  final Timestamp endTime;
  final int duration; // in minutes
  final double caloriesBurned;
  final List<ExerciseSet> exercises;
  final String notes;

  WorkoutSession({
    this.id,
    required this.userId,
    required this.workoutType,
    required this.workoutName,
    required this.startTime,
    required this.endTime,
    required this.duration,
    required this.caloriesBurned,
    required this.exercises,
    this.notes = '',
  });

  // Convert object to a Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'workoutType': workoutType,
      'workoutName': workoutName,
      'startTime': startTime,
      'endTime': endTime,
      'duration': duration,
      'caloriesBurned': caloriesBurned,
      'exercises': exercises.map((e) => e.toMap()).toList(),
      'notes': notes,
    };
  }
}

class ExerciseSet {
  final String exerciseName;
  final String category;
  // Add other fields as needed

  ExerciseSet({
    required this.exerciseName,
    required this.category,
  });

  Map<String, dynamic> toMap() {
    return {
      'exerciseName': exerciseName,
      'category': category,
    };
  }
}
