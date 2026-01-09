// models/workout_plan_model.dart
import 'dart:convert';

class WorkoutPlan {
  int? id;
  int userId;
  String planName;
  String difficulty;
  int durationWeeks;
  Map<String, dynamic> goals; // Unstructured - fitness goals
  List<PlanDay> weeklySchedule; // Unstructured - JSON
  DateTime startDate;
  DateTime endDate;
  bool isActive;
  Map<String, dynamic> progress; // Unstructured - completion stats

  WorkoutPlan({
    this.id,
    required this.userId,
    required this.planName,
    required this.difficulty,
    required this.durationWeeks,
    required this.goals,
    required this.weeklySchedule,
    required this.startDate,
    required this.endDate,
    required this.isActive,
    required this.progress,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'plan_name': planName,
      'difficulty': difficulty,
      'duration_weeks': durationWeeks,
      'goals': jsonEncode(goals),
      'weekly_schedule': jsonEncode(weeklySchedule.map((e) => e.toMap()).toList()),
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'is_active': isActive ? 1 : 0,
      'progress': jsonEncode(progress),
    };
  }

  factory WorkoutPlan.fromMap(Map<String, dynamic> map) {
    List<dynamic> scheduleList = jsonDecode(map['weekly_schedule']);
    return WorkoutPlan(
      id: map['id'],
      userId: map['user_id'],
      planName: map['plan_name'],
      difficulty: map['difficulty'],
      durationWeeks: map['duration_weeks'],
      goals: Map<String, dynamic>.from(jsonDecode(map['goals'])),
      weeklySchedule: scheduleList.map((e) => PlanDay.fromMap(e)).toList(),
      startDate: DateTime.parse(map['start_date']),
      endDate: DateTime.parse(map['end_date']),
      isActive: map['is_active'] == 1,
      progress: Map<String, dynamic>.from(jsonDecode(map['progress'])),
    );
  }
}

class PlanDay {
  String day;
  String focusArea;
  List<PlanExercise> exercises;
  int duration;

  PlanDay({
    required this.day,
    required this.focusArea,
    required this.exercises,
    required this.duration,
  });

  Map<String, dynamic> toMap() {
    return {
      'day': day,
      'focus_area': focusArea,
      'exercises': jsonEncode(exercises.map((e) => e.toMap()).toList()),
      'duration': duration,
    };
  }

  factory PlanDay.fromMap(Map<String, dynamic> map) {
    List<dynamic> exerciseList = jsonDecode(map['exercises']);
    return PlanDay(
      day: map['day'],
      focusArea: map['focus_area'],
      exercises: exerciseList.map((e) => PlanExercise.fromMap(e)).toList(),
      duration: map['duration'],
    );
  }
}

class PlanExercise {
  String name;
  int sets;
  int reps;
  double weight;
  String restTime;

  PlanExercise({
    required this.name,
    required this.sets,
    required this.reps,
    required this.weight,
    required this.restTime,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'sets': sets,
      'reps': reps,
      'weight': weight,
      'rest_time': restTime,
    };
  }

  factory PlanExercise.fromMap(Map<String, dynamic> map) {
    return PlanExercise(
      name: map['name'],
      sets: map['sets'],
      reps: map['reps'],
      weight: map['weight'].toDouble(),
      restTime: map['rest_time'],
    );
  }
}