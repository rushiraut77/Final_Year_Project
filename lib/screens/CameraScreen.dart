import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'package:google_mlkit_commons/google_mlkit_commons.dart';
import '../utils/pose_detector_painter.dart';
import '../utils/curl_detector.dart';
import '../utils/squat_detector.dart';
import 'dart:math' as math;


class CameraScreen extends StatefulWidget {
  final String exerciseName;

  const CameraScreen({Key? key, required this.exerciseName}) : super(key: key);

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  CameraController? _cameraController;
  PoseDetector? _poseDetector;
  bool _isDetecting = false;
  bool _isRecording = false;
  int _repCount = 0;
  int _leftReps = 0;
  int _rightReps = 0;
  int _seconds = 0;
  Timer? _timer;
  List<Pose> _poses = [];

  CurlDetector? _curlDetector;
  SquatDetector? _squatDetector;

  String _formQuality = 'excellent';
  bool _poseDetected = false;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
    _initializePoseDetector();
    _initializeExerciseDetector();
  }

  void _initializeExerciseDetector() {
    if (widget.exerciseName.toLowerCase().contains('curl')) {
      _curlDetector = CurlDetector();
    } else if (widget.exerciseName.toLowerCase().contains('squat')) {
      _squatDetector = SquatDetector();
    }
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    final frontCamera = cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.front,
      orElse: () => cameras.first,
    );

    _cameraController = CameraController(
      frontCamera,
      ResolutionPreset.high,
      enableAudio: false,
    );

    await _cameraController!.initialize();
    setState(() {});
    _cameraController!.startImageStream(_processCameraImage);
  }

  void _initializePoseDetector() {
    final options = PoseDetectorOptions(
      model: PoseDetectionModel.accurate,
      mode: PoseDetectionMode.stream,
    );
    _poseDetector = PoseDetector(options: options);
  }

  Future<void> _processCameraImage(CameraImage image) async {
    if (_isDetecting || !_isRecording) return;
    _isDetecting = true;

    final WriteBuffer allBytes = WriteBuffer();
    for (final Plane plane in image.planes) {
      allBytes.putUint8List(plane.bytes);
    }
    final bytes = allBytes.done().buffer.asUint8List();

    final Size imageSize = Size(
      image.width.toDouble(),
      image.height.toDouble(),
    );

    final InputImageRotation imageRotation = InputImageRotation.rotation0deg;
    final InputImageFormat inputImageFormat =
        InputImageFormatValue.fromRawValue(image.format.raw) ?? InputImageFormat.nv21;
    final int bytesPerRow =
        image.planes.isNotEmpty ? image.planes.first.bytesPerRow : image.width;

    final inputImageMetadata = InputImageMetadata(
      size: imageSize,
      rotation: imageRotation,
      format: inputImageFormat,
      bytesPerRow: bytesPerRow,
    );

    final inputImage = InputImage.fromBytes(
      bytes: bytes,
      metadata: inputImageMetadata,
    );

    try {
      final poses = await _poseDetector!.processImage(inputImage);
      setState(() {
        _poses = poses;
        _poseDetected = poses.isNotEmpty;
      });

      if (poses.isNotEmpty && _isRecording) {
        _detectExercise(poses.first);
      }
    } catch (e) {
      debugPrint('Error detecting pose: $e');
    } finally {
      _isDetecting = false;
    }
  }

  void _detectExercise(Pose pose) {
    if (_curlDetector != null) {
      final result = _curlDetector!.detect(pose);
      setState(() {
        _repCount = result['totalReps'];
        _leftReps = result['leftReps'];
        _rightReps = result['rightReps'];
        _updateFormQuality(result['leftAngle'], result['rightAngle']);
      });
    } else if (_squatDetector != null) {
      final result = _squatDetector!.detect(pose);
      setState(() {
        _repCount = result['reps'];
        _updateFormQualitySquat(result['angle']);
      });
    }
  }

  void _updateFormQuality(double leftAngle, double rightAngle) {
    double avgAngle = (leftAngle + rightAngle) / 2;
    if (avgAngle > 140 || avgAngle < 50) {
      _formQuality = 'excellent';
    } else if (avgAngle > 120 || avgAngle < 70) {
      _formQuality = 'good';
    } else {
      _formQuality = 'fair';
    }
  }

  void _updateFormQualitySquat(double angle) {
    if (angle > 140 || (angle < 100 && angle > 80)) {
      _formQuality = 'excellent';
    } else if (angle > 120 || angle < 80) {
      _formQuality = 'good';
    } else {
      _formQuality = 'fair';
    }
  }

  void _toggleRecording() {
    setState(() {
      _isRecording = !_isRecording;
      if (_isRecording) {
        _startTimer();
      } else {
        _stopTimer();
      }
    });
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _seconds++;
      });
    });
  }

  void _stopTimer() {
    _timer?.cancel();
  }

  void _reset() {
    setState(() {
      _isRecording = false;
      _repCount = 0;
      _leftReps = 0;
      _rightReps = 0;
      _seconds = 0;
      _formQuality = 'excellent';
    });
    _stopTimer();
    _curlDetector?.reset();
    _squatDetector?.reset();
  }

  String _formatTime(int seconds) {
    int mins = seconds ~/ 60;
    int secs = seconds % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  Color _getFormColor() {
    switch (_formQuality) {
      case 'excellent':
        return const Color(0xFF10b981);
      case 'good':
        return const Color(0xFFf59e0b);
      case 'fair':
        return const Color(0xFFef4444);
      default:
        return const Color(0xFF10b981);
    }
  }

  String _getFormText() {
    switch (_formQuality) {
      case 'excellent':
        return '✓ Perfect Form!';
      case 'good':
        return '↗ Good, Keep Going';
      case 'fair':
        return '⚠ Check Your Form';
      default:
        return '✓ Perfect Form!';
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _poseDetector?.close();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final isCurlExercise = widget.exerciseName.toLowerCase().contains('curl');

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.exerciseName,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Text('AI Form Analysis Active',
                style: TextStyle(fontSize: 12, color: Colors.white70)),
          ],
        ),
      ),
      body: Stack(
        children: [
          // ✅ Camera Preview (Full Screen)
          Positioned.fill(
  child: AspectRatio(
    aspectRatio: _cameraController!.value.aspectRatio,
    child: CameraPreview(_cameraController!),
  ),
),


          // ✅ Pose Overlay
          if (_poses.isNotEmpty)
            Positioned.fill(
              child: CustomPaint(
                painter: PoseDetectorPainter(
                  _poses,
                  _cameraController!.value.previewSize!,
                ),
              ),
            ),

          // ✅ Gradient Overlay for Readability
          SafeArea(
            child: Container(
              height: 140,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.black.withOpacity(0.6), Colors.transparent],
                ),
              ),
            ),
          ),

          // ✅ Stats and Form Feedback
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 100),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildInfoCard(
                      title: isCurlExercise ? 'Total Reps' : 'Reps',
                      value: '$_repCount',
                      icon: Icons.flag,
                      color: const Color(0xFF6366f1),
                      subtitle: isCurlExercise
                          ? 'L:$_leftReps R:$_rightReps'
                          : '',
                    ),
                    const SizedBox(width: 12),
                    _buildInfoCard(
                      title: 'Time',
                      value: _formatTime(_seconds),
                      icon: Icons.timer,
                      color: const Color(0xFF10b981),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                if (_isRecording)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Card(
                      color: _getFormColor(),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            const Icon(Icons.bolt, color: Colors.white),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(_getFormText(),
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold)),
                                  Text(
                                    _poseDetected
                                        ? 'Pose detected'
                                        : 'Move into frame',
                                    style: const TextStyle(
                                        color: Colors.white70, fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // ✅ Bottom Controls
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [Colors.black.withOpacity(0.9), Colors.transparent],
                ),
              ),
              padding: const EdgeInsets.all(24),
              child: SafeArea(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _reset,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Reset'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white.withOpacity(0.2),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 16,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    ElevatedButton.icon(
                      onPressed: _toggleRecording,
                      icon: Icon(_isRecording ? Icons.pause : Icons.play_arrow),
                      label: Text(_isRecording ? 'Stop' : 'Start'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            _isRecording ? const Color(0xFFef4444) : const Color(0xFF6366f1),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    String? subtitle,
  }) {
    return Expanded(
      child: Card(
        color: Colors.white.withOpacity(0.95),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Icon(icon, color: color),
              const SizedBox(height: 4),
              Text(title, style: const TextStyle(fontSize: 10, color: Colors.grey)),
              Text(value,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              if (subtitle != null && subtitle.isNotEmpty)
                Text(subtitle, style: const TextStyle(fontSize: 10, color: Colors.grey)),
            ],
          ),
        ),
      ),
    );
  }
}
