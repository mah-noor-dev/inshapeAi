// presentation/screens/workout_list_screen.dart
import 'package:flutter/material.dart';
import 'active_workout_screen.dart';
import '../../data/services/workout_data.dart';

class WorkoutListScreen extends StatelessWidget {
  const WorkoutListScreen({super.key});

  void _startWorkout(BuildContext context, LocalWorkout workout) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ActiveWorkoutScreen(
          workoutTitle: workout.name,
          exercises: workout.exercises,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final workouts = WorkoutData.getWorkouts();

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Choose Your Workout'),
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.greenAccent),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView.builder(
        itemCount: workouts.length,
        padding: const EdgeInsets.all(12.0),
        itemBuilder: (context, index) {
          final workout = workouts[index];
          final totalDuration = workout.exercises.fold(0, (sum, exercise) => sum + exercise.duration);

          return GestureDetector(
            onTap: () => _startWorkout(context, workout),
            child: Card(
              color: Colors.grey[900],
              margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.0),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: workout.color.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(
                              color: workout.color.withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: Center(
                            child: Icon(
                              workout.icon,
                              color: workout.color,
                              size: 30,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                workout.name,
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: workout.color,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                workout.description,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[400],
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        // Exercise count
                        Row(
                          children: [
                            const Icon(Icons.list, size: 16, color: Colors.grey),
                            const SizedBox(width: 4),
                            Text(
                              '${workout.exercises.length} exercises',
                              style: const TextStyle(color: Colors.grey, fontSize: 14),
                            ),
                          ],
                        ),
                        const SizedBox(width: 16),

                        // Duration
                        Row(
                          children: [
                            const Icon(Icons.timer_outlined, size: 16, color: Colors.grey),
                            const SizedBox(width: 4),
                            Text(
                              '${totalDuration ~/ 60}:${(totalDuration % 60).toString().padLeft(2, '0')} min',
                              style: const TextStyle(color: Colors.grey, fontSize: 14),
                            ),
                          ],
                        ),
                        const Spacer(),

                        // Start button
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            gradient: LinearGradient(
                              colors: [workout.color, workout.color.withOpacity(0.7)],
                            ),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.play_arrow_rounded, size: 18, color: Colors.black),
                              SizedBox(width: 4),
                              Text(
                                'Start',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}