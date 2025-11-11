import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'dart:math';

class CurlDetector {
  int leftCounter = 0;
  String? leftStage;
  int rightCounter = 0;
  String? rightStage;

  Map<String, dynamic> detect(Pose pose) {
    double leftAngle = 0;
    double rightAngle = 0;

    final landmarks = pose.landmarks;

    // LEFT ARM
    try {
      final lShoulder = landmarks[PoseLandmarkType.leftShoulder]!;
      final lElbow = landmarks[PoseLandmarkType.leftElbow]!;
      final lWrist = landmarks[PoseLandmarkType.leftWrist]!;

      leftAngle = _calculateAngle(
        [lShoulder.x, lShoulder.y],
        [lElbow.x, lElbow.y],
        [lWrist.x, lWrist.y],
      );

      // Curl counter logic
      if (leftAngle > 160) {
        leftStage = "down";
      }
      if (leftAngle < 40 && leftStage == 'down') {
        leftStage = "up";
        leftCounter++;
      }
    } catch (e) {
      // Landmarks not visible
    }

    // RIGHT ARM
    try {
      final rShoulder = landmarks[PoseLandmarkType.rightShoulder]!;
      final rElbow = landmarks[PoseLandmarkType.rightElbow]!;
      final rWrist = landmarks[PoseLandmarkType.rightWrist]!;

      rightAngle = _calculateAngle(
        [rShoulder.x, rShoulder.y],
        [rElbow.x, rElbow.y],
        [rWrist.x, rWrist.y],
      );

      // Curl counter logic
      if (rightAngle > 160) {
        rightStage = "down";
      }
      if (rightAngle < 40 && rightStage == 'down') {
        rightStage = "up";
        rightCounter++;
      }
    } catch (e) {
      // Landmarks not visible
    }

    return {
      'leftReps': leftCounter,
      'rightReps': rightCounter,
      'totalReps': leftCounter + rightCounter,
      'leftStage': leftStage ?? '-',
      'rightStage': rightStage ?? '-',
      'leftAngle': leftAngle.round(),
      'rightAngle': rightAngle.round(),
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
    leftCounter = 0;
    leftStage = null;
    rightCounter = 0;
    rightStage = null;
  }
}
