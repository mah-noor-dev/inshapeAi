import 'dart:convert';

class HealthMetric {
  int? id;
  int userId;
  DateTime date;
  double weight;
  double bodyFat;
  double muscleMass;
  int heartRate;
  int sleepHours;
  int waterIntake;
  int steps;
  double caloriesConsumed;
  Map<String, dynamic> measurements;
  Map<String, dynamic> vitalSigns;
  String notes;

  HealthMetric({
    this.id,
    required this.userId,
    required this.date,
    required this.weight,
    required this.bodyFat,
    required this.muscleMass,
    required this.heartRate,
    required this.sleepHours,
    required this.waterIntake,
    required this.steps,
    required this.caloriesConsumed,
    required this.measurements,
    required this.vitalSigns,
    required this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'date': date.toIso8601String(),
      'weight': weight,
      'body_fat': bodyFat,
      'muscle_mass': muscleMass,
      'heart_rate': heartRate,
      'sleep_hours': sleepHours,
      'water_intake': waterIntake,
      'steps': steps,
      'calories_consumed': caloriesConsumed,
      'measurements': jsonEncode(measurements),
      'vital_signs': jsonEncode(vitalSigns),
      'notes': notes,
    };
  }

  factory HealthMetric.fromMap(Map<String, dynamic> map) {
    return HealthMetric(
      id: map['id'],
      userId: map['user_id'],
      date: DateTime.parse(map['date']),
      weight: map['weight'].toDouble(),
      bodyFat: map['body_fat'].toDouble(),
      muscleMass: map['muscle_mass'].toDouble(),
      heartRate: map['heart_rate'],
      sleepHours: map['sleep_hours'],
      waterIntake: map['water_intake'],
      steps: map['steps'],
      caloriesConsumed: map['calories_consumed'].toDouble(),
      measurements: Map<String, dynamic>.from(jsonDecode(map['measurements'])),
      vitalSigns: Map<String, dynamic>.from(jsonDecode(map['vital_signs'])),
      notes: map['notes'],
    );
  }
}