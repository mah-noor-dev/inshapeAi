// presentation/widgets/real_skeleton_painter.dart
import 'package:flutter/material.dart';
import '../../data/services/pose_detection_service.dart';

class RealSkeletonPainter extends CustomPainter {
  final List<PoseLandmark> landmarks;

  RealSkeletonPainter(this.landmarks);

  @override
  void paint(Canvas canvas, Size size) {
    if (landmarks.isEmpty) return;

    final paint = Paint()
      ..color = Colors.greenAccent.withOpacity(0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    final pointPaint = Paint()
      ..color = Colors.greenAccent
      ..style = PaintingStyle.fill;

    // Draw landmarks
    for (final landmark in landmarks) {
      if (landmark.confidence > 0.3) {
        final position = Offset(
          landmark.position.dx * size.width,
          landmark.position.dy * size.height,
        );

        // Draw point
        canvas.drawCircle(position, 4, pointPaint);

        // Draw confidence indicator
        canvas.drawCircle(
          position,
          4 + (landmark.confidence * 6),
          paint..color = Colors.greenAccent.withOpacity(landmark.confidence * 0.3),
        );
      }
    }

    // Draw skeleton connections
    _drawConnections(canvas, size, paint);
  }

  void _drawConnections(Canvas canvas, Size size, Paint paint) {
    // Define connections between landmarks
    final connections = [
      [5, 6],   // Shoulders
      [5, 7],   // Left shoulder to left elbow
      [6, 8],   // Right shoulder to right elbow
      [7, 9],   // Left elbow to left wrist
      [8, 10],  // Right elbow to right wrist
      [5, 11],  // Left shoulder to left hip
      [6, 12],  // Right shoulder to right hip
      [11, 12], // Hips
      [11, 13], // Left hip to left knee
      [12, 14], // Right hip to right knee
      [13, 15], // Left knee to left ankle
      [14, 16], // Right knee to right ankle
    ];

    for (final connection in connections) {
      if (connection.length != 2) continue;

      final startIndex = connection[0];
      final endIndex = connection[1];

      if (startIndex < landmarks.length && endIndex < landmarks.length) {
        final startLandmark = landmarks[startIndex];
        final endLandmark = landmarks[endIndex];

        if (startLandmark.confidence > 0.3 && endLandmark.confidence > 0.3) {
          final startPos = Offset(
            startLandmark.position.dx * size.width,
            startLandmark.position.dy * size.height,
          );
          final endPos = Offset(
            endLandmark.position.dx * size.width,
            endLandmark.position.dy * size.height,
          );

          canvas.drawLine(startPos, endPos, paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}