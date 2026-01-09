// presentation/screens/detail_screen.dart
import 'package:flutter/material.dart';
import 'active_workout_screen.dart';
import '../../data/services/workout_data.dart';

class DetailScreen extends StatelessWidget {
  final LocalWorkout workout;
  const DetailScreen({super.key, required this.workout});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(workout.name),
        backgroundColor: Colors.black,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Icon instead of image
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: workout.color.withOpacity(0.2),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: workout.color.withOpacity(0.3),
                    width: 2,
                  ),
                ),
                child: Icon(
                  workout.icon,
                  size: 50,
                  color: workout.color,
                ),
              ),
              const SizedBox(height: 20),

              // Workout name
              Text(
                workout.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 15),

              // Workout description
              Text(
                workout.description,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 18,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),

              // Exercises list
              _buildExercisesList(workout.exercises),
              const SizedBox(height: 30),

              // Start Workout Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.greenAccent,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ActiveWorkoutScreen(
                          workoutTitle: workout.name,
                          exercises: workout.exercises,
                        ),
                      ),
                    );
                  },
                  child: const Text(
                    'Start Workout',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExercisesList(List<LocalExercise> exercises) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Exercises:',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        ...exercises.map((exercise) => Card(
          color: Colors.grey[900],
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: Icon(exercise.icon, color: Colors.greenAccent),
            title: Text(
              exercise.name,
              style: const TextStyle(color: Colors.white),
            ),
            subtitle: Text(
              '${exercise.duration} seconds',
              style: TextStyle(color: Colors.grey[400]),
            ),
          ),
        )).toList(),
      ],
    );
  }
}