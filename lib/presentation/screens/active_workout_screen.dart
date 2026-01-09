// presentation/screens/active_workout_screen.dart
import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';
import 'dart:ui';
import 'workout_completion_screen.dart';
import '../../data/services/workout_data.dart'; // ADD THIS IMPORT

class ActiveWorkoutScreen extends StatefulWidget {
  final String workoutTitle;
  final List<LocalExercise> exercises;

  const ActiveWorkoutScreen({
    super.key,
    required this.workoutTitle,
    required this.exercises,
  });

  @override
  State<ActiveWorkoutScreen> createState() => _ActiveWorkoutScreenState();
}

class _ActiveWorkoutScreenState extends State<ActiveWorkoutScreen>
    with TickerProviderStateMixin {
  late AnimationController _timerController;
  late AnimationController _pulseController;
  late AnimationController _gestureController;
  late Timer _timer;

  int _currentExerciseIndex = 0;
  int _currentTime = 0;
  bool _isPaused = false;
  bool _isCompleted = false;
  String _currentGesture = '✋ Hand Open';

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    _startTimer();
  }

  void _initializeControllers() {
    _timerController = AnimationController(
      duration: Duration(seconds: widget.exercises[_currentExerciseIndex].duration),
      vsync: this,
    );

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _gestureController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _timerController.forward();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_isPaused && !_isCompleted) {
        setState(() {
          _currentTime++;

          // Check if current exercise is completed
          if (_currentTime >= widget.exercises[_currentExerciseIndex].duration) {
            _nextExercise();
          }
        });
      }
    });
  }

  void _nextExercise() {
    if (_currentExerciseIndex < widget.exercises.length - 1) {
      setState(() {
        _currentExerciseIndex++;
        _currentTime = 0;
        _timerController.reset();
        _timerController.duration = Duration(seconds: widget.exercises[_currentExerciseIndex].duration);
        _timerController.forward();
        _changeGesture();
      });
    } else {
      _completeWorkout();
    }
  }

  void _previousExercise() {
    if (_currentExerciseIndex > 0) {
      setState(() {
        _currentExerciseIndex--;
        _currentTime = 0;
        _timerController.reset();
        _timerController.duration = Duration(seconds: widget.exercises[_currentExerciseIndex].duration);
        _timerController.forward();
        _changeGesture();
      });
    }
  }

  void _togglePause() {
    setState(() {
      _isPaused = !_isPaused;
      if (_isPaused) {
        _timerController.stop();
      } else {
        _timerController.forward();
      }
    });
  }

  void _stopWorkout() {
    _timer.cancel();
    Navigator.pop(context);
  }

  void _completeWorkout() {
    setState(() {
      _isCompleted = true;
      _timer.cancel();
    });

    Future.delayed(const Duration(seconds: 1), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => WorkoutCompletionScreen(
            workoutName: widget.workoutTitle,
            duration: _calculateTotalDuration(),
            caloriesBurned: _calculateCaloriesBurned(),
            exercisesCompleted: widget.exercises.length,
          ),
        ),
      );
    });
  }

  int _calculateTotalDuration() {
    int total = 0;
    for (var exercise in widget.exercises) {
      total += exercise.duration;
    }
    return total ~/ 60;
  }

  int _calculateCaloriesBurned() {
    int totalDuration = _calculateTotalDuration();
    return (totalDuration * 8).clamp(150, 500);
  }

  void _changeGesture() {
    final gestures = ['✋ Hand Open', '✊ Fist', '👆 Point', '🤙 Shaka', '👍 Thumbs Up'];
    setState(() {
      _currentGesture = gestures[Random().nextInt(gestures.length)];
    });
    _gestureController.forward(from: 0);
  }

  @override
  void dispose() {
    _timerController.dispose();
    _pulseController.dispose();
    _gestureController.dispose();
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentExercise = widget.exercises[_currentExerciseIndex];
    final progress = _currentTime / currentExercise.duration;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          _buildBackground(),
          SafeArea(
            child: Column(
              children: [
                _buildTopBar(),
                const SizedBox(height: 20),
                _buildExerciseTitle(currentExercise),
                const SizedBox(height: 30),
                Expanded(
                  child: _buildVideoArea(currentExercise),
                ),
                _buildTimerAndControls(currentExercise, progress),
                const SizedBox(height: 20),
              ],
            ),
          ),
          _buildAIFeedbackBox(),
          _buildGestureHints(),
        ],
      ),
    );
  }

  Widget _buildBackground() {
    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.topLeft,
          radius: 1.5,
          colors: [
            Color(0xFF0A1F0A),
            Color(0xFF0A0A0A),
            Colors.black,
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          GestureDetector(
            onTap: _stopWorkout,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withOpacity(0.1),
                    Colors.white.withOpacity(0.05),
                  ],
                ),
                border: Border.all(
                  color: Colors.white.withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: const Icon(
                Icons.close_rounded,
                color: Colors.greenAccent,
                size: 20,
              ),
            ),
          ),
          const Spacer(),
          const Text(
            'ACTIVE WORKOUT',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.greenAccent,
              letterSpacing: 2,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Colors.greenAccent.withOpacity(0.1),
              border: Border.all(
                color: Colors.greenAccent.withOpacity(0.3),
              ),
            ),
            child: Text(
              '${_currentExerciseIndex + 1}/${widget.exercises.length}',
              style: const TextStyle(
                color: Colors.greenAccent,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExerciseTitle(LocalExercise exercise) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        children: [
          Text(
            exercise.name,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 1.2,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            widget.workoutTitle,
            style: const TextStyle(
              color: Colors.greenAccent,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoArea(LocalExercise exercise) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GlassCard(
        padding: const EdgeInsets.all(0),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(25),
                gradient: LinearGradient(
                  colors: [
                    Colors.greenAccent.withOpacity(0.1),
                    Colors.lightGreenAccent.withOpacity(0.05),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    exercise.icon,
                    color: Colors.greenAccent.withOpacity(0.8),
                    size: 80,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    exercise.name,
                    style: const TextStyle(
                      color: Colors.greenAccent,
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    exercise.description,
                    style: TextStyle(
                      color: Colors.grey[400],
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            Positioned(
              bottom: 30,
              child: _buildCircularTimer(exercise),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCircularTimer(LocalExercise exercise) {
    return AnimatedBuilder(
      animation: _timerController,
      builder: (context, child) {
        return Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.black.withOpacity(0.7),
            boxShadow: [
              BoxShadow(
                color: Colors.greenAccent.withOpacity(0.3),
                blurRadius: 15,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 90,
                height: 90,
                child: CircularProgressIndicator(
                  value: _timerController.value,
                  strokeWidth: 4,
                  backgroundColor: Colors.white.withOpacity(0.1),
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.greenAccent),
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${exercise.duration - _currentTime}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.greenAccent,
                    ),
                  ),
                  Text(
                    'sec',
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.grey[400],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTimerAndControls(LocalExercise exercise, double progress) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        children: [
          Container(
            height: 6,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(3),
              color: Colors.white.withOpacity(0.1),
            ),
            child: Stack(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: (MediaQuery.of(context).size.width - 80) * progress,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(3),
                    gradient: const LinearGradient(
                      colors: [Colors.greenAccent, Colors.lightGreenAccent],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildControlButton(
                icon: Icons.skip_previous_rounded,
                onPressed: _previousExercise,
                isEnabled: _currentExerciseIndex > 0,
              ),
              _buildControlButton(
                icon: _isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                onPressed: _togglePause,
                isMain: true,
              ),
              _buildControlButton(
                icon: Icons.skip_next_rounded,
                onPressed: _nextExercise,
                isEnabled: _currentExerciseIndex < widget.exercises.length - 1,
              ),
              _buildControlButton(
                icon: Icons.stop_rounded,
                onPressed: _stopWorkout,
                color: Colors.redAccent,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required VoidCallback onPressed,
    bool isEnabled = true,
    bool isMain = false,
    Color? color,
  }) {
    return GestureDetector(
      onTap: isEnabled ? onPressed : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: isMain ? 60 : 50,
        height: isMain ? 60 : 50,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: isEnabled
              ? (isMain
              ? LinearGradient(
            colors: color != null
                ? [color, color.withOpacity(0.7)]
                : [Colors.greenAccent, Colors.lightGreenAccent],
          )
              : LinearGradient(
            colors: [
              Colors.white.withOpacity(0.1),
              Colors.white.withOpacity(0.05),
            ],
          ))
              : null,
          color: !isEnabled ? Colors.grey.withOpacity(0.3) : null,
          border: Border.all(
            color: isEnabled
                ? (color ?? Colors.greenAccent).withOpacity(0.3)
                : Colors.grey.withOpacity(0.2),
            width: 1,
          ),
          boxShadow: isEnabled && isMain
              ? [
            BoxShadow(
              color: (color ?? Colors.greenAccent).withOpacity(0.4),
              blurRadius: 15,
              spreadRadius: 2,
            ),
          ]
              : null,
        ),
        child: Icon(
          icon,
          color: isEnabled
              ? (isMain ? Colors.black : (color ?? Colors.greenAccent))
              : Colors.grey[600],
          size: isMain ? 24 : 20,
        ),
      ),
    );
  }

  Widget _buildAIFeedbackBox() {
    return Positioned(
      left: 20,
      bottom: 100,
      child: AnimatedBuilder(
        animation: _gestureController,
        builder: (context, child) {
          return Transform.scale(
            scale: 1 + _gestureController.value * 0.1,
            child: GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedBuilder(
                    animation: _pulseController,
                    builder: (context, child) {
                      return Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.greenAccent,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.greenAccent.withOpacity(0.6),
                              blurRadius: 8 + _pulseController.value * 4,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Gesture Detected:',
                        style: TextStyle(
                          color: Colors.grey[400],
                          fontSize: 10,
                        ),
                      ),
                      Text(
                        _currentGesture,
                        style: const TextStyle(
                          color: Colors.greenAccent,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildGestureHints() {
    return Positioned(
      left: 20,
      right: 20,
      top: MediaQuery.of(context).size.height * 0.4,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              return Opacity(
                opacity: 0.5 + _pulseController.value * 0.3,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.greenAccent.withOpacity(0.1),
                    border: Border.all(
                      color: Colors.greenAccent.withOpacity(0.3),
                    ),
                  ),
                  child: const Icon(
                    Icons.chevron_left_rounded,
                    color: Colors.greenAccent,
                    size: 24,
                  ),
                ),
              );
            },
          ),
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              return Opacity(
                opacity: 0.5 + _pulseController.value * 0.3,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.greenAccent.withOpacity(0.1),
                    border: Border.all(
                      color: Colors.greenAccent.withOpacity(0.3),
                    ),
                  ),
                  child: const Icon(
                    Icons.chevron_right_rounded,
                    color: Colors.greenAccent,
                    size: 24,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class GlassCard extends StatelessWidget {
  final Widget? child;
  final EdgeInsets? padding;
  final double? height;
  final double? width;

  const GlassCard({
    super.key,
    this.child,
    this.padding,
    this.height,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(0.08),
            Colors.white.withOpacity(0.02),
          ],
        ),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Padding(
            padding: padding ?? const EdgeInsets.all(16),
            child: child,
          ),
        ),
      ),
    );
  }
}