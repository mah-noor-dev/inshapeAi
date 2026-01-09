// presentation/view_models/workout_view_model.dart
import 'package:flutter/material.dart';
import '../../data/services/workout_data.dart';
import '../../data/models/workout_model.dart';
import '../../data/services/firebase_service.dart';

class WorkoutViewModel with ChangeNotifier {
  // State variables
  List<LocalWorkout> _workouts = [];
  LocalWorkout? _selectedWorkout;
  bool _isLoading = false;
  String? _error;

  // Getters
  List<LocalWorkout> get workouts => _workouts;
  LocalWorkout? get selectedWorkout => _selectedWorkout;
  bool get isLoading => _isLoading;
  String? get error => _error;

  WorkoutViewModel() {
    _loadWorkouts();
  }

  // Load workouts from local data
  void _loadWorkouts() {
    try {
      _workouts = WorkoutData.getWorkouts();
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load workouts: $e';
      notifyListeners();
    }
  }

  // Select a workout
  void selectWorkout(LocalWorkout workout) {
    _selectedWorkout = workout;
    notifyListeners();
  }

  // Add workout to Firebase
  Future<String?> addWorkout(WorkoutSession workoutSession) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      // Add workout to Firestore
      await FirebaseService().addWorkout(workoutSession);

      _isLoading = false;
      notifyListeners();
      return null; // No error
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
      return e.toString();
    }
  }

  // Get workout by name
  LocalWorkout? getWorkoutByName(String name) {
    try {
      return _workouts.firstWhere((workout) => workout.name == name);
    } catch (e) {
      return null;
    }
  }

  // Reset error
  void resetError() {
    _error = null;
    notifyListeners();
  }
}