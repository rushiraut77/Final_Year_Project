import 'package:flutter/material.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

class PoseDetectorPainter extends CustomPainter {
  final List<Pose> poses;
  final Size imageSize;

  PoseDetectorPainter(this.poses, this.imageSize);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.green
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;

    final pointPaint = Paint()
      ..color = Colors.red
      ..strokeWidth = 8
      ..style = PaintingStyle.fill;

    for (final pose in poses) {
      // Draw connections
      _drawLine(canvas, size, pose, PoseLandmarkType.leftShoulder,
          PoseLandmarkType.rightShoulder, paint);
      _drawLine(canvas, size, pose, PoseLandmarkType.leftShoulder,
          PoseLandmarkType.leftElbow, paint);
      _drawLine(canvas, size, pose, PoseLandmarkType.leftElbow,
          PoseLandmarkType.leftWrist, paint);
      _drawLine(canvas, size, pose, PoseLandmarkType.rightShoulder,
          PoseLandmarkType.rightElbow, paint);
      _drawLine(canvas, size, pose, PoseLandmarkType.rightElbow,
          PoseLandmarkType.rightWrist, paint);
      _drawLine(canvas, size, pose, PoseLandmarkType.leftShoulder,
          PoseLandmarkType.leftHip, paint);
      _drawLine(canvas, size, pose, PoseLandmarkType.rightShoulder,
          PoseLandmarkType.rightHip, paint);
      _drawLine(canvas, size, pose, PoseLandmarkType.leftHip,
          PoseLandmarkType.rightHip, paint);
      _drawLine(canvas, size, pose, PoseLandmarkType.leftHip,
          PoseLandmarkType.leftKnee, paint);
      _drawLine(canvas, size, pose, PoseLandmarkType.leftKnee,
          PoseLandmarkType.leftAnkle, paint);
      _drawLine(canvas, size, pose, PoseLandmarkType.rightHip,
          PoseLandmarkType.rightKnee, paint);
      _drawLine(canvas, size, pose, PoseLandmarkType.rightKnee,
          PoseLandmarkType.rightAnkle, paint);

      // Draw landmarks
      pose.landmarks.forEach((type, landmark) {
        final point = _getOffsetFromLandmark(landmark, size);
        canvas.drawCircle(point, 6, pointPaint);
      });
    }
  }

  void _drawLine(Canvas canvas, Size size, Pose pose, PoseLandmarkType type1,
      PoseLandmarkType type2, Paint paint) {
    final landmark1 = pose.landmarks[type1];
    final landmark2 = pose.landmarks[type2];

    if (landmark1 != null && landmark2 != null) {
      final point1 = _getOffsetFromLandmark(landmark1, size);
      final point2 = _getOffsetFromLandmark(landmark2, size);
      canvas.drawLine(point1, point2, paint);
    }
  }

  Offset _getOffsetFromLandmark(PoseLandmark landmark, Size size) {
    final x = landmark.x * size.width / imageSize.width;
    final y = landmark.y * size.height / imageSize.height;
    return Offset(size.width - x, y); // Mirror for front camera
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
