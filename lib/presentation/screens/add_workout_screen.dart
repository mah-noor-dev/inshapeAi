// lib/presentation/screens/add_workout_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:inshapeAi/data/models/workout_model.dart';
import 'package:inshapeAi/presentation/view_models/auth_view_model.dart';
import 'package:inshapeAi/presentation/view_models/workout_view_model.dart';


class AddWorkoutScreen extends StatefulWidget {
  const AddWorkoutScreen({super.key});

  @override
  _AddWorkoutScreenState createState() => _AddWorkoutScreenState();
}

class _AddWorkoutScreenState extends State<AddWorkoutScreen> {
  final _formKey = GlobalKey<FormState>();
  String _workoutName = '';
  String _workoutType = 'Cardio';
  int _duration = 30;
  double _calories = 0;
  String _notes = '';

  final List<String> _workoutTypes = ['Cardio', 'Strength', 'Yoga', 'HIIT', 'Flexibility'];

  // ✅ REFACTORED: This function now uses the new WorkoutViewModel and AuthViewModel
  void _addWorkout(BuildContext context) async {
    final authViewModel = context.read<AuthViewModel>();
    final workoutViewModel = context.read<WorkoutViewModel>();
    final user = authViewModel.user;

    // Check if user is logged in
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in to add a workout.'), backgroundColor: Colors.red),
      );
      return;
    }

    // Create a new workout session object compatible with Firebase
    final newWorkout = WorkoutSession(
      userId: user.uid, // Use uid from Firebase Auth
      workoutType: _workoutType,
      workoutName: _workoutName,
      startTime: Timestamp.fromDate(DateTime.now().subtract(Duration(minutes: _duration))),
      endTime: Timestamp.now(),
      duration: _duration,
      caloriesBurned: _calories,
      notes: _notes,
      exercises: [
        // A simple exercise list for now
        ExerciseSet(exerciseName: _workoutName, category: _workoutType),
      ],
    );

    // Call the ViewModel to add the workout to Firestore
    final error = await workoutViewModel.addWorkout(newWorkout);

    // Show feedback to the user
    if (mounted) {
      if (error == null) {
        Navigator.pop(context); // Go back to the previous screen on success
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Workout added successfully!'), backgroundColor: Colors.green),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to add workout: $error'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Add New Workout'),
        backgroundColor: Colors.black,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTextFormField(
                label: 'Workout Name',
                onChanged: (value) => _workoutName = value,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Please enter a workout name';
                  return null;
                },
              ),
              const SizedBox(height: 20),
              _buildDropdown(),
              const SizedBox(height: 20),
              _buildTextFormField(
                label: 'Duration (minutes)',
                keyboardType: TextInputType.number,
                onChanged: (value) => _duration = int.tryParse(value) ?? 30,
              ),
              const SizedBox(height: 20),
              _buildTextFormField(
                label: 'Calories Burned (approx.)',
                keyboardType: TextInputType.number,
                onChanged: (value) => _calories = double.tryParse(value) ?? 0,
              ),
              const SizedBox(height: 20),
              _buildTextFormField(
                label: 'Notes (optional)',
                maxLines: 3,
                onChanged: (value) => _notes = value,
              ),
              const SizedBox(height: 40),
              // ✅ REFACTORED: This now consumes WorkoutViewModel instead of FitnessProvider
              Consumer<WorkoutViewModel>(
                builder: (context, workoutViewModel, child) {
                  // Show a loading indicator while the workout is being added
                  return workoutViewModel.isLoading
                      ? const Center(child: CircularProgressIndicator(color: Colors.greenAccent))
                      : ElevatedButton(
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        _addWorkout(context);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.greenAccent,
                      foregroundColor: Colors.black,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('ADD WORKOUT', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper widget for a consistent text field style
  Widget _buildTextFormField({
    required String label,
    required Function(String) onChanged,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    int? maxLines = 1,
  }) {
    return TextFormField(
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white70),
        filled: true,
        fillColor: Colors.grey[900],
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.greenAccent)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.redAccent)),
        focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.redAccent, width: 2)),
      ),
      keyboardType: keyboardType,
      maxLines: maxLines,
      onChanged: onChanged,
      validator: validator,
    );
  }

  // Helper widget for the dropdown menu
  Widget _buildDropdown() {
    return DropdownButtonFormField<String>(
      value: _workoutType,
      items: _workoutTypes.map((type) {
        return DropdownMenuItem(value: type, child: Text(type));
      }).toList(),
      onChanged: (value) => setState(() => _workoutType = value!),
      decoration: InputDecoration(
        labelText: 'Workout Type',
        labelStyle: const TextStyle(color: Colors.white70),
        filled: true,
        fillColor: Colors.grey[900],
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      ),
      dropdownColor: Colors.grey[800],
      style: const TextStyle(color: Colors.white),
    );
  }
}
