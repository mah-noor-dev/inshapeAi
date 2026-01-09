// data/services/workout_data.dart
import 'package:flutter/material.dart';

class LocalExercise {
  final String name;
  final int duration;
  final String description;
  final IconData icon;

  LocalExercise({
    required this.name,
    required this.duration,
    required this.description,
    required this.icon,
  });

  Map<String, dynamic> toMap() {
    return {
      'exerciseName': name,
      'category': name,
      'duration': duration,
    };
  }
}

class LocalWorkout {
  final String name;
  final String description;
  final List<LocalExercise> exercises;
  final IconData icon;
  final Color color;

  LocalWorkout({
    required this.name,
    required this.description,
    required this.exercises,
    required this.icon,
    required this.color,
  });
}

class WorkoutData {
  static List<LocalWorkout> getWorkouts() {
    return [
      LocalWorkout(
        name: 'Full Body Workout',
        description: 'A complete session to engage every muscle group and boost your metabolism.',
        icon: Icons.fitness_center,
        color: Colors.greenAccent,
        exercises: [
          LocalExercise(
            name: 'Jumping Jacks',
            duration: 30,
            description: 'Full body warmup exercise',
            icon: Icons.directions_run,
          ),
          LocalExercise(
            name: 'Push Ups',
            duration: 45,
            description: 'Build chest and arm strength',
            icon: Icons.accessibility,
          ),
          LocalExercise(
            name: 'Squats',
            duration: 40,
            description: 'Strengthen legs and glutes',
            icon: Icons.arrow_upward,
          ),
          LocalExercise(
            name: 'Plank',
            duration: 60,
            description: 'Core stability and endurance',
            icon: Icons.horizontal_rule,
          ),
        ],
      ),
      LocalWorkout(
        name: 'Cardio Blast',
        description: 'High-energy exercises to burn calories and improve heart endurance.',
        icon: Icons.directions_run,
        color: Colors.orangeAccent,
        exercises: [
          LocalExercise(
            name: 'High Knees',
            duration: 30,
            description: 'Fast cardio warmup',
            icon: Icons.speed,
          ),
          LocalExercise(
            name: 'Burpees',
            duration: 45,
            description: 'Full body explosive movement',
            icon: Icons.flash_on,
          ),
          LocalExercise(
            name: 'Mountain Climbers',
            duration: 40,
            description: 'Core and cardio combination',
            icon: Icons.terrain,
          ),
          LocalExercise(
            name: 'Jump Squats',
            duration: 30,
            description: 'Powerful leg exercise',
            icon: Icons.arrow_upward,
          ),
        ],
      ),
      LocalWorkout(
        name: 'Yoga Flow',
        description: 'Relax your mind and stretch your body with guided yoga sequences.',
        icon: Icons.self_improvement,
        color: Colors.purpleAccent,
        exercises: [
          LocalExercise(
            name: 'Downward Dog',
            duration: 60,
            description: 'Full body stretch pose',
            icon: Icons.self_improvement,
          ),
          LocalExercise(
            name: 'Warrior Pose',
            duration: 45,
            description: 'Balance and strength posture',
            icon: Icons.flag,
          ),
          LocalExercise(
            name: 'Child\'s Pose',
            duration: 40,
            description: 'Restorative resting position',
            icon: Icons.anchor,
          ),
          LocalExercise(
            name: 'Savasana',
            duration: 120,
            description: 'Final relaxation pose',
            icon: Icons.nightlight_round,
          ),
        ],
      ),
      LocalWorkout(
        name: 'Strength Training',
        description: 'Increase muscle strength and tone with progressive resistance routines.',
        icon: Icons.fitness_center,
        color: Colors.blueAccent,
        exercises: [
          LocalExercise(
            name: 'Dumbbell Curls',
            duration: 45,
            description: 'Bicep isolation exercise',
            icon: Icons.fitness_center,
          ),
          LocalExercise(
            name: 'Shoulder Press',
            duration: 40,
            description: 'Shoulder strength builder',
            icon: Icons.arrow_upward,
          ),
          LocalExercise(
            name: 'Deadlifts',
            duration: 50,
            description: 'Back and leg compound lift',
            icon: Icons.format_align_center,
          ),
          LocalExercise(
            name: 'Bench Press',
            duration: 45,
            description: 'Chest development exercise',
            icon: Icons.horizontal_rule,
          ),
        ],
      ),
    ];
  }

  static LocalWorkout? getWorkoutByName(String name) {
    try {
      return getWorkouts().firstWhere((workout) => workout.name == name);
    } catch (e) {
      return null;
    }
  }
}