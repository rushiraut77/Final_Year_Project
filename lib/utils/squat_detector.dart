import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'dart:math';

class SquatDetector {
  int counter = 0;
  String? stage;

  Map<String, dynamic> detect(Pose pose) {
    double angle = 0;

    final landmarks = pose.landmarks;

    try {
      final hip = landmarks[PoseLandmarkType.leftHip]!;
      final knee = landmarks[PoseLandmarkType.leftKnee]!;
      final ankle = landmarks[PoseLandmarkType.leftAnkle]!;

      angle = _calculateAngle(
        [hip.x, hip.y],
        [knee.x, knee.y],
        [ankle.x, ankle.y],
      );

      // Squat counter logic
      if (angle > 160) {
        stage = "up";
      }
      if (angle < 90 && stage == 'up') {
        stage = "down";
        counter++;
      }
    } catch (e) {
      // Landmarks not visible
    }

    return {
      'reps': counter,
      'stage': stage ?? '-',
      'angle': angle.round(),
    };
  }

  double _calculateAngle(List<double> a, List<double> b, List<double> c) {
    final radians = atan2(c[1] - b[1], c[0] - b[0]) -
        atan2(a[1] - b[1], a[0] - b[0]);
    double angle = radians.abs() * 180.0 / pi;

    if (angle > 180.0) {
      angle = 360 - angle;
    }

    return angle;
  }

  void reset() {
    counter = 0;
    stage = null;
  }
}
