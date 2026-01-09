// data/models/pose_model.dart
class PosePoint {
  final double x;
  final double y;
  final double score;

  PosePoint({required this.x, required this.y, required this.score});

  factory PosePoint.fromList(List<double> list) {
    return PosePoint(
      x: list[0],
      y: list[1],
      score: list[2],
    );
  }
}

class Pose {
  final List<PosePoint> keypoints;
  final double score;
  final String? label;

  Pose({
    required this.keypoints,
    required this.score,
    this.label,
  });

  factory Pose.fromList(List<List<double>> keypointsList, double score) {
    return Pose(
      keypoints: keypointsList.map((k) => PosePoint.fromList(k)).toList(),
      score: score,
    );
  }
}

class ExerciseAnalysis {
  final String exerciseName;
  final int reps;
  final double formScore;
  final List<String> feedback;
  final List<String> corrections;
  final DateTime timestamp;

  ExerciseAnalysis({
    required this.exerciseName,
    required this.reps,
    required this.formScore,
    required this.feedback,
    required this.corrections,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'exerciseName': exerciseName,
      'reps': reps,
      'formScore': formScore,
      'feedback': feedback,
      'corrections': corrections,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}