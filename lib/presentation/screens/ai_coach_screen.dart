// presentation/screens/ai_coach_screen.dart
import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';
import 'package:camera/camera.dart';

// Define classes at top level
class AIFeedback {
  final String message;
  final String type;
  final DateTime timestamp;

  AIFeedback({
    required this.message,
    required this.type,
    required this.timestamp,
  });
}

class AICoachScreen extends StatefulWidget {
  const AICoachScreen({super.key});

  @override
  State<AICoachScreen> createState() => _AICoachScreenState();
}

class _AICoachScreenState extends State<AICoachScreen> {
  // Camera Variables
  CameraController? _cameraController;
  List<CameraDescription>? _cameras;
  bool _isCameraInitialized = false;
  bool _isCameraError = false;

  // AI State
  bool _isAIEnabled = false;
  List<AIFeedback> _feedbackList = [];
  int _poseAccuracy = 85;
  String? _currentExercise;
  List<String> _detectedGestures = [];
  Timer? _feedbackTimer;

  // Simulated Pose Data
  List<Offset> _simulatedLandmarks = [];
  List<List<int>> _skeletonConnections = [
    [5, 6],   // Left shoulder to right shoulder
    [5, 7],   // Left shoulder to left elbow
    [6, 8],   // Right shoulder to right elbow
    [7, 9],   // Left elbow to left wrist
    [8, 10],  // Right elbow to right wrist
    [5, 11],  // Left shoulder to left hip
    [6, 12],  // Right shoulder to right hip
    [11, 12], // Left hip to right hip
    [11, 13], // Left hip to left knee
    [12, 14], // Right hip to right knee
    [13, 15], // Left knee to left ankle
    [14, 16], // Right knee to right ankle
  ];

  @override
  void initState() {
    super.initState();
    _initializeCamera();
    _loadInitialData();
    _startSimulatedLandmarks();
  }

  Future<void> _initializeCamera() async {
    try {
      // Get available cameras
      _cameras = await availableCameras();

      if (_cameras == null || _cameras!.isEmpty) {
        setState(() => _isCameraError = true);
        _addFeedback('No camera found on this device', 'info');
        return;
      }

      // Use front camera if available, otherwise first camera
      CameraDescription selectedCamera = _cameras!.first;
      for (var camera in _cameras!) {
        if (camera.lensDirection == CameraLensDirection.front) {
          selectedCamera = camera;
          break;
        }
      }

      _cameraController = CameraController(
        selectedCamera,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await _cameraController!.initialize();

      if (mounted) {
        setState(() => _isCameraInitialized = true);
        _addFeedback('Camera ready! Position yourself in frame.', 'success');
      }
    } catch (e) {
      print('Camera error: $e');
      if (mounted) {
        setState(() => _isCameraError = true);
      }
      _addFeedback('Camera error: ${e.toString()}', 'info');
    }
  }

  void _startSimulatedLandmarks() {
    // Generate initial simulated landmarks
    _updateSimulatedLandmarks();

    // Update landmarks periodically to simulate movement
    Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (_isAIEnabled && mounted) {
        _updateSimulatedLandmarks();
      }
    });
  }

  void _updateSimulatedLandmarks() {
    final random = Random();
    final newLandmarks = <Offset>[];

    // 17 keypoints (COCO format)
    for (int i = 0; i < 17; i++) {
      // Simulate natural movement around center positions
      double baseX, baseY;

      // Define base positions for each keypoint
      if (i == 0) { // nose
        baseX = 0.5;
        baseY = 0.3;
      } else if (i == 5) { // left shoulder
        baseX = 0.3;
        baseY = 0.4;
      } else if (i == 6) { // right shoulder
        baseX = 0.7;
        baseY = 0.4;
      } else if (i == 7) { // left elbow
        baseX = 0.2;
        baseY = 0.6;
      } else if (i == 8) { // right elbow
        baseX = 0.8;
        baseY = 0.6;
      } else if (i == 9) { // left wrist
        baseX = 0.1;
        baseY = 0.8;
      } else if (i == 10) { // right wrist
        baseX = 0.9;
        baseY = 0.8;
      } else if (i == 11) { // left hip
        baseX = 0.4;
        baseY = 0.7;
      } else if (i == 12) { // right hip
        baseX = 0.6;
        baseY = 0.7;
      } else if (i == 13) { // left knee
        baseX = 0.4;
        baseY = 0.9;
      } else if (i == 14) { // right knee
        baseX = 0.6;
        baseY = 0.9;
      } else if (i == 15) { // left ankle
        baseX = 0.4;
        baseY = 1.1;
      } else if (i == 16) { // right ankle
        baseX = 0.6;
        baseY = 1.1;
      } else {
        baseX = 0.5;
        baseY = 0.5;
      }

      // Add slight random movement
      final offsetX = (random.nextDouble() - 0.5) * 0.05;
      final offsetY = (random.nextDouble() - 0.5) * 0.05;

      newLandmarks.add(Offset(
        (baseX + offsetX).clamp(0.0, 1.0),
        (baseY + offsetY).clamp(0.0, 1.0),
      ));
    }

    if (mounted) {
      setState(() => _simulatedLandmarks = newLandmarks);
    }
  }

  void _loadInitialData() {
    _detectedGestures = ['✋ Hand Open', '👆 Pointing', '👍 Thumbs Up'];
    _feedbackList.add(AIFeedback(
      message: 'Welcome! AI Coach with real camera. Start AI to begin.',
      type: 'info',
      timestamp: DateTime.now(),
    ));
  }

  void _toggleAI() {
    setState(() => _isAIEnabled = !_isAIEnabled);

    if (_isAIEnabled) {
      _startAIAnalysis();
    } else {
      _stopAIAnalysis();
    }
  }

  void _startAIAnalysis() {
    if (!_isCameraInitialized && !_isCameraError) {
      _addFeedback('Camera initializing... Please wait.', 'info');
      return;
    }

    _addFeedback('AI Coach activated! Analyzing your pose...', 'success');

    _feedbackTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (_isAIEnabled && mounted) {
        _generateAIFeedback();
      }
    });
  }

  void _stopAIAnalysis() {
    _feedbackTimer?.cancel();
    _addFeedback('AI Coach paused. Click start to resume.', 'info');
  }

  void _generateAIFeedback() {
    final random = Random();
    final feedbackOptions = [
      'Great posture! Camera is detecting your pose well.',
      'Excellent alignment. Keep your body in frame.',
      'Camera tracking active. Maintain this position.',
      'Good pose detection. Move naturally for analysis.',
      'Skeletal landmarks detected clearly.',
      'Keep facing the camera for better accuracy.',
    ];

    final correctionOptions = [
      'Move closer to the camera for better detection.',
      'Ensure your entire body is in the frame.',
      'Try to stand in better lighting conditions.',
      'Camera needs clearer view of your pose.',
      'Adjust your position for better keypoint detection.',
      'Make sure camera can see your full body.',
    ];

    final isPositive = random.nextBool();
    final message = isPositive
        ? feedbackOptions[random.nextInt(feedbackOptions.length)]
        : correctionOptions[random.nextInt(correctionOptions.length)];

    final type = isPositive ? 'positive' : 'correction';

    _addFeedback(message, type);

    if (mounted) {
      setState(() {
        _poseAccuracy = 70 + random.nextInt(25);

        // Update gestures
        final gestures = ['✋ Hand Open', '✊ Fist', '👆 Point', '🤙 Shaka', '👍 Thumbs Up'];
        _detectedGestures = [];
        for (int i = 0; i < 2 + random.nextInt(2); i++) {
          _detectedGestures.add(gestures[random.nextInt(gestures.length)]);
        }
        _detectedGestures = _detectedGestures.toSet().toList();
      });
    }
  }

  void _addFeedback(String message, String type) {
    if (!mounted) return;

    setState(() {
      _feedbackList.insert(0, AIFeedback(
        message: message,
        type: type,
        timestamp: DateTime.now(),
      ));

      if (_feedbackList.length > 10) {
        _feedbackList.removeLast();
      }
    });
  }

  void _selectExercise(String? exercise) {
    if (!mounted) return;

    setState(() => _currentExercise = exercise);

    if (exercise != null) {
      _addFeedback('Now analyzing: $exercise. Perform in front of camera.', 'info');
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _feedbackTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            _buildTopBar(),
            const SizedBox(height: 16),

            // Exercise Selector
            _buildExerciseSelector(),
            const SizedBox(height: 16),

            // Main Content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    // Camera Panel with Skeleton Overlay
                    _buildCameraPanel(),
                    const SizedBox(height: 16),

                    // AI Feedback Panel
                    Expanded(child: _buildFeedbackPanel()),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.greenAccent),
            onPressed: () => Navigator.pop(context),
          ),
          const Spacer(),
          const Text(
            'AI COACH',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.greenAccent,
              letterSpacing: 2,
            ),
          ),
          const Spacer(),
          _buildAIButton(),
        ],
      ),
    );
  }

  Widget _buildAIButton() {
    return GestureDetector(
      onTap: _toggleAI,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: _isAIEnabled
              ? const LinearGradient(colors: [Colors.redAccent, Colors.orangeAccent])
              : const LinearGradient(colors: [Colors.greenAccent, Colors.lightGreenAccent]),
          boxShadow: [
            BoxShadow(
              color: (_isAIEnabled ? Colors.redAccent : Colors.greenAccent).withOpacity(0.6),
              blurRadius: 15,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _isAIEnabled ? Colors.white : Colors.transparent,
                boxShadow: _isAIEnabled ? [BoxShadow(color: Colors.white.withOpacity(0.8), blurRadius: 8)] : null,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              _isAIEnabled ? 'STOP AI' : 'START AI',
              style: const TextStyle(
                color: Colors.black,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExerciseSelector() {
    final exercises = ['Push Ups', 'Squats', 'Plank', 'Lunges', 'Bicep Curls'];

    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: exercises.length,
        itemBuilder: (context, index) {
          final exercise = exercises[index];
          final isSelected = _currentExercise == exercise;

          return GestureDetector(
            onTap: () => _selectExercise(isSelected ? null : exercise),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: isSelected ? Colors.greenAccent : Colors.grey[900],
                border: Border.all(
                  color: isSelected ? Colors.greenAccent : Colors.grey[700]!,
                ),
              ),
              child: Text(
                exercise,
                style: TextStyle(
                  color: isSelected ? Colors.black : Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCameraPanel() {
    return Container(
      height: 300,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.black,
        border: Border.all(color: Colors.grey[800]!),
      ),
      child: Stack(
        children: [
          // Camera Preview or Placeholder
          _buildCameraPreview(),

          // Skeleton Overlay when AI is enabled
          if (_isAIEnabled && _simulatedLandmarks.isNotEmpty)
            _buildSkeletonOverlay(),

          // Status Bar at bottom
          Positioned(
            bottom: 10,
            left: 10,
            right: 10,
            child: _buildCameraStatusBar(),
          ),
        ],
      ),
    );
  }

  Widget _buildCameraPreview() {
    if (_isCameraInitialized && _cameraController != null && _cameraController!.value.isInitialized) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: CameraPreview(_cameraController!),
      );
    } else if (_isCameraError) {
      return _buildCameraErrorView();
    } else {
      return _buildCameraLoadingView();
    }
  }

  Widget _buildCameraErrorView() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: RadialGradient(
          center: Alignment.center,
          radius: 1.0,
          colors: [Colors.redAccent.withOpacity(0.1), Colors.black],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.videocam_off, size: 60, color: Colors.redAccent),
            const SizedBox(height: 10),
            const Text('Camera Error', style: TextStyle(color: Colors.redAccent, fontSize: 16)),
            const SizedBox(height: 5),
            TextButton(
              onPressed: _initializeCamera,
              child: const Text('Retry Camera', style: TextStyle(color: Colors.greenAccent)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCameraLoadingView() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: RadialGradient(
          center: Alignment.center,
          radius: 1.0,
          colors: [Colors.greenAccent.withOpacity(0.1), Colors.black],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(color: Colors.greenAccent),
            const SizedBox(height: 10),
            const Text('Initializing Camera...', style: TextStyle(color: Colors.greenAccent)),
            const SizedBox(height: 5),
            Text(
              _cameras == null ? 'Detecting cameras...' : 'Setting up camera...',
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSkeletonOverlay() {
    return Positioned.fill(
      child: CustomPaint(
        painter: _SkeletonPainterImpl(_simulatedLandmarks, _skeletonConnections),
      ),
    );
  }

  Widget _buildCameraStatusBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        color: Colors.black.withOpacity(0.7),
        border: Border.all(color: Colors.greenAccent.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(
            _isCameraInitialized ? Icons.videocam : Icons.videocam_off,
            color: _isCameraInitialized ? Colors.greenAccent : Colors.grey,
            size: 14,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              _isCameraInitialized
                  ? (_isAIEnabled ? 'LIVE POSE DETECTION' : 'CAMERA READY')
                  : 'CAMERA INITIALIZING',
              style: TextStyle(
                color: _isCameraInitialized ? Colors.greenAccent : Colors.grey,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: _getAccuracyColor().withOpacity(0.2),
              border: Border.all(color: _getAccuracyColor().withOpacity(0.5)),
            ),
            child: Text(
              '$_poseAccuracy%',
              style: TextStyle(
                color: _getAccuracyColor(),
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedbackPanel() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.grey[900],
        border: Border.all(color: Colors.grey[800]!),
      ),
      child: Column(
        children: [
          // Panel Header
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.grey[800]!)),
            ),
            child: Row(
              children: [
                const Icon(Icons.psychology, color: Colors.greenAccent, size: 18),
                const SizedBox(width: 6),
                const Text('AI FEEDBACK', style: TextStyle(color: Colors.greenAccent, fontSize: 12, fontWeight: FontWeight.w600)),
                const Spacer(),
                Text('${_feedbackList.length} msgs', style: const TextStyle(color: Colors.grey, fontSize: 10)),
              ],
            ),
          ),

          // Feedback List
          Expanded(
            child: _feedbackList.isEmpty
                ? _buildEmptyFeedback()
                : ListView.builder(
              reverse: true,
              padding: const EdgeInsets.all(12),
              itemCount: _feedbackList.length,
              itemBuilder: (context, index) {
                final feedback = _feedbackList[index];
                return _buildFeedbackItem(feedback);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyFeedback() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.psychology_outlined, color: Colors.greenAccent.withOpacity(0.5), size: 48),
          const SizedBox(height: 12),
          const Text('No Feedback Yet', style: TextStyle(color: Colors.grey, fontSize: 14)),
          const SizedBox(height: 6),
          Text(
            _isAIEnabled ? 'Performing pose analysis...' : 'Start AI to get feedback',
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedbackItem(AIFeedback feedback) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: Colors.black.withOpacity(0.5),
        border: Border.all(color: _getFeedbackColor(feedback.type).withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(width: 6, height: 6, decoration: BoxDecoration(shape: BoxShape.circle, color: _getFeedbackColor(feedback.type))),
              const SizedBox(width: 6),
              Text(feedback.type.toUpperCase(), style: TextStyle(color: _getFeedbackColor(feedback.type), fontSize: 10, fontWeight: FontWeight.w600)),
              const Spacer(),
              Text(_formatTime(feedback.timestamp), style: const TextStyle(color: Colors.grey, fontSize: 9)),
            ],
          ),
          const SizedBox(height: 6),
          Text(feedback.message, style: const TextStyle(color: Colors.white, fontSize: 12)),
        ],
      ),
    );
  }

  Color _getAccuracyColor() {
    if (_poseAccuracy >= 85) return Colors.greenAccent;
    if (_poseAccuracy >= 70) return Colors.orangeAccent;
    return Colors.redAccent;
  }

  Color _getFeedbackColor(String type) {
    switch (type) {
      case 'positive': return Colors.greenAccent;
      case 'correction': return Colors.orangeAccent;
      case 'info': return Colors.blueAccent;
      case 'success': return Colors.greenAccent;
      default: return Colors.greenAccent;
    }
  }

  String _formatTime(DateTime timestamp) {
    final diff = DateTime.now().difference(timestamp);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}

class _SkeletonPainterImpl extends CustomPainter {
  final List<Offset> landmarks;
  final List<List<int>> connections;

  _SkeletonPainterImpl(this.landmarks, this.connections);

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

    // Draw connections (skeleton)
    for (final connection in connections) {
      if (connection.length == 2) {
        final startIdx = connection[0];
        final endIdx = connection[1];

        if (startIdx < landmarks.length && endIdx < landmarks.length) {
          final start = Offset(
            landmarks[startIdx].dx * size.width,
            landmarks[startIdx].dy * size.height,
          );
          final end = Offset(
            landmarks[endIdx].dx * size.width,
            landmarks[endIdx].dy * size.height,
          );

          canvas.drawLine(start, end, paint);
        }
      }
    }

    // Draw keypoints
    for (int i = 0; i < landmarks.length; i++) {
      final point = Offset(
        landmarks[i].dx * size.width,
        landmarks[i].dy * size.height,
      );

      // Draw point
      canvas.drawCircle(point, 4, pointPaint);

      // Draw glow effect
      canvas.drawCircle(
        point,
        8,
        Paint()
          ..color = Colors.greenAccent.withOpacity(0.3)
          ..style = PaintingStyle.fill,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}