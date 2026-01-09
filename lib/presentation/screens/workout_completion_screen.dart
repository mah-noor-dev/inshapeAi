// lib/screens/workout_completion_screen.dart
import 'package:flutter/material.dart';

class WorkoutCompletionScreen extends StatelessWidget {
  final String workoutName;
  final int duration;
  final int caloriesBurned;
  final int exercisesCompleted;

  const WorkoutCompletionScreen({
    Key? key,
    required this.workoutName,
    required this.duration,
    required this.caloriesBurned,
    required this.exercisesCompleted,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: SingleChildScrollView( // ✅ Overflow fix ke liye
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Celebration Icon
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      Colors.greenAccent.withOpacity(0.3),
                      Colors.lightGreenAccent.withOpacity(0.1),
                    ],
                  ),
                  border: Border.all(
                    color: Colors.greenAccent.withOpacity(0.5),
                    width: 2,
                  ),
                ),
                child: Icon(
                  Icons.celebration,
                  color: Colors.greenAccent,
                  size: 50,
                ),
              ),

              SizedBox(height: 40),

              // Congratulations Text
              Text(
                'Workout Complete! 🎉',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.greenAccent,
                ),
              ),

              SizedBox(height: 10),

              Text(
                'You crushed your $workoutName workout',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[400],
                ),
                textAlign: TextAlign.center,
              ),

              SizedBox(height: 40),

              // Stats Cards
              _buildStatCard('Duration', '${duration}min', Icons.timer),
              SizedBox(height: 16),
              _buildStatCard('Calories Burned', '$caloriesBurned', Icons.local_fire_department),
              SizedBox(height: 16),
              _buildStatCard('Exercises', '$exercisesCompleted', Icons.fitness_center),

              SizedBox(height: 40),

              // Action Buttons - CORRECTED SYNTAX ✅
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent, // ✅ primary -> backgroundColor
                        foregroundColor: Colors.greenAccent, // ✅ text color
                        side: BorderSide(color: Colors.greenAccent),
                        padding: EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text('Back to Home'),
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        // Navigate to stats screen
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.greenAccent, // ✅ primary -> backgroundColor
                        foregroundColor: Colors.black, // ✅ text color
                        padding: EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text('View Stats'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: [
            Colors.white.withOpacity(0.08),
            Colors.white.withOpacity(0.02),
          ],
        ),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.greenAccent, size: 24),
          SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: Colors.grey[400],
                  fontSize: 14,
                ),
              ),
              SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}