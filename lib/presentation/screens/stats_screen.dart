import 'package:flutter/material.dart';
import 'dart:math';
import 'dart:ui';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  int _selectedTimeFrame = 0; // 0: Weekly, 1: Monthly, 2: Yearly

  final List<String> _timeFrames = ['Weekly', 'Monthly', 'Yearly'];

  // Mock data
  final Map<String, dynamic> _workoutStats = {
    'totalWorkouts': 24,
    'totalDuration': '18h 30m',
    'caloriesBurned': 5420,
    'currentStreak': 7,
  };

  final List<Map<String, dynamic>> _weeklyProgress = [
    {'day': 'Mon', 'workouts': 2, 'duration': 45, 'calories': 320},
    {'day': 'Tue', 'workouts': 1, 'duration': 30, 'calories': 280},
    {'day': 'Wed', 'workouts': 3, 'duration': 75, 'calories': 450},
    {'day': 'Thu', 'workouts': 2, 'duration': 60, 'calories': 380},
    {'day': 'Fri', 'workouts': 1, 'duration': 25, 'calories': 200},
    {'day': 'Sat', 'workouts': 2, 'duration': 50, 'calories': 350},
    {'day': 'Sun', 'workouts': 3, 'duration': 70, 'calories': 420},
  ];

  final List<Map<String, dynamic>> _workoutDistribution = [
    {'type': 'Cardio', 'count': 8, 'color': Colors.greenAccent},
    {'type': 'Strength', 'count': 6, 'color': Colors.blueAccent},
    {'type': 'Yoga', 'count': 5, 'color': Colors.purpleAccent},
    {'type': 'HIIT', 'count': 3, 'color': Colors.orangeAccent},
    {'type': 'Stretch', 'count': 2, 'color': Colors.redAccent},
  ];

  final List<Map<String, dynamic>> _achievements = [
    {
      'title': '7 Day Streak',
      'description': 'Completed workouts for 7 consecutive days',
      'icon': Icons.local_fire_department_rounded,
      'completed': true,
      'color': Colors.orangeAccent,
    },
    {
      'title': 'Cardio Master',
      'description': 'Complete 10 cardio workouts',
      'icon': Icons.directions_run_rounded,
      'completed': true,
      'color': Colors.greenAccent,
    },
    {
      'title': 'Strength Pro',
      'description': 'Complete 15 strength workouts',
      'icon': Icons.fitness_center_rounded,
      'completed': false,
      'color': Colors.blueAccent,
    },
    {
      'title': 'Early Riser',
      'description': 'Complete 5 morning workouts before 8 AM',
      'icon': Icons.wb_sunny_rounded,
      'completed': false,
      'color': Colors.yellowAccent,
    },
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Background
          _buildBackground(),

          SafeArea(
            child: SingleChildScrollView(
              physics: BouncingScrollPhysics(),
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 20),

                  // Header
                  _buildHeader(),

                  SizedBox(height: 30),

                  // Time Frame Selector
                  _buildTimeFrameSelector(),

                  SizedBox(height: 30),

                  // Overview Stats
                  _buildOverviewStats(),

                  SizedBox(height: 30),

                  // Workout Progress Chart
                  _buildProgressChart(),

                  SizedBox(height: 30),

                  // Workout Distribution
                  _buildWorkoutDistribution(),

                  SizedBox(height: 30),

                  // Achievements
                  _buildAchievementsSection(),

                  SizedBox(height: 50),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackground() {
    return Container(
      decoration: BoxDecoration(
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

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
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
              child: Icon(
                Icons.arrow_back_rounded,
                color: Colors.greenAccent,
                size: 20,
              ),
            ),
          ),

          Spacer(),

          Text(
            'STATISTICS',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.greenAccent,
              letterSpacing: 2,
              shadows: [
                Shadow(
                  color: Colors.greenAccent.withOpacity(0.8),
                  blurRadius: 15,
                ),
              ],
            ),
          ),

          Spacer(),

          Container(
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
            child: Icon(
              Icons.bar_chart_rounded,
              color: Colors.greenAccent,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeFrameSelector() {
    return GlassCard(
      padding: EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: _timeFrames.asMap().entries.map((entry) {
          final index = entry.key;
          final timeframe = entry.value;
          final isSelected = index == _selectedTimeFrame;

          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedTimeFrame = index;
              });
            },
            child: AnimatedContainer(
              duration: Duration(milliseconds: 300),
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                gradient: isSelected
                    ? LinearGradient(
                  colors: [Colors.greenAccent, Colors.lightGreenAccent],
                )
                    : null,
                border: Border.all(
                  color: isSelected ? Colors.transparent : Colors.white.withOpacity(0.2),
                ),
              ),
              child: Text(
                timeframe,
                style: TextStyle(
                  color: isSelected ? Colors.black : Colors.grey[400],
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildOverviewStats() {
    return GridView.count(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      children: [
        _buildStatCard(
          'Total Workouts',
          _workoutStats['totalWorkouts'].toString(),
          Icons.fitness_center_rounded,
          Colors.greenAccent,
        ),
        _buildStatCard(
          'Total Duration',
          _workoutStats['totalDuration'],
          Icons.timer_rounded,
          Colors.blueAccent,
        ),
        _buildStatCard(
          'Calories Burned',
          _workoutStats['caloriesBurned'].toString(),
          Icons.local_fire_department_rounded,
          Colors.orangeAccent,
        ),
        _buildStatCard(
          'Current Streak',
          '${_workoutStats['currentStreak']} days',
          Icons.star_rounded,
          Colors.purpleAccent,
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return GlassCard(
      padding: EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withOpacity(0.1),
              border: Border.all(
                color: color.withOpacity(0.3),
              ),
            ),
            child: Icon(
              icon,
              color: color,
              size: 20,
            ),
          ),
          SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              color: Colors.grey[400],
              fontSize: 12,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildProgressChart() {
    final maxDuration = _weeklyProgress.map((e) => e['duration'] as int).reduce(max);

    return GlassCard(
      padding: EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.trending_up_rounded,
                color: Colors.greenAccent,
                size: 20,
              ),
              SizedBox(width: 8),
              Text(
                'WORKOUT PROGRESS',
                style: TextStyle(
                  color: Colors.greenAccent,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Spacer(),
              Text(
                '${_timeFrames[_selectedTimeFrame]} View',
                style: TextStyle(
                  color: Colors.grey[400],
                  fontSize: 12,
                ),
              ),
            ],
          ),

          SizedBox(height: 20),

          // Bar Chart
          Container(
            height: 150,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: _weeklyProgress.map((dayData) {
                final duration = dayData['duration'] as int;
                final height = (duration / maxDuration) * 100;
                final workouts = dayData['workouts'] as int;

                return _buildChartBar(
                  dayData['day'] as String,
                  duration,
                  height,
                  workouts,
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartBar(String day, int duration, double height, int workouts) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        // Bar with gradient
        AnimatedContainer(
          duration: Duration(milliseconds: 800),
          curve: Curves.easeOut,
          width: 20,
          height: height,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF34E0FF), Color(0xFF9B67FF)],
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
            ),
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: Color(0xFF34E0FF).withOpacity(0.4),
                blurRadius: 8,
                spreadRadius: 1,
              ),
            ],
          ),
        ),
        SizedBox(height: 8),

        // Day label
        Text(
          day,
          style: TextStyle(
            color: Colors.grey[400],
            fontSize: 11,
          ),
        ),
        SizedBox(height: 4),

        // Workout count indicator
        Container(
          padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: workouts > 1 ? Colors.greenAccent.withOpacity(0.2) : Colors.grey.withOpacity(0.2),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: workouts > 1 ? Colors.greenAccent.withOpacity(0.5) : Colors.transparent,
            ),
          ),
          child: Text(
            '$workouts',
            style: TextStyle(
              color: workouts > 1 ? Colors.greenAccent : Colors.grey[400],
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWorkoutDistribution() {
    final totalWorkouts = _workoutDistribution.fold(0, (sum, item) => sum + (item['count'] as int));

    return GlassCard(
      padding: EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.pie_chart_rounded,
                color: Colors.greenAccent,
                size: 20,
              ),
              SizedBox(width: 8),
              Text(
                'WORKOUT DISTRIBUTION',
                style: TextStyle(
                  color: Colors.greenAccent,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Spacer(),
              Text(
                '$totalWorkouts workouts',
                style: TextStyle(
                  color: Colors.grey[400],
                  fontSize: 12,
                ),
              ),
            ],
          ),

          SizedBox(height: 20),

          // Distribution bars
          Column(
            children: _workoutDistribution.map((distribution) {
              final type = distribution['type'] as String;
              final count = distribution['count'] as int;
              final color = distribution['color'] as Color;
              final percentage = (count / totalWorkouts * 100).round();

              return _buildDistributionBar(type, count, percentage, color);
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildDistributionBar(String type, int count, int percentage, Color color) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color,
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  type,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '$count workouts',
                style: TextStyle(
                  color: Colors.grey[400],
                  fontSize: 12,
                ),
              ),
              SizedBox(width: 8),
              Text(
                '$percentage%',
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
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
                  duration: Duration(milliseconds: 1000),
                  width: (MediaQuery.of(context).size.width - 80) * (percentage / 100),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(3),
                    gradient: LinearGradient(
                      colors: [color, color.withOpacity(0.7)],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              Icon(
                Icons.emoji_events_rounded,
                color: Colors.greenAccent,
                size: 20,
              ),
              SizedBox(width: 8),
              Text(
                'ACHIEVEMENTS',
                style: TextStyle(
                  color: Colors.greenAccent,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Spacer(),
              Text(
                '${_achievements.where((a) => a['completed'] as bool).length}/${_achievements.length}',
                style: TextStyle(
                  color: Colors.grey[400],
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: 16),

        ..._achievements.map((achievement) => _buildAchievementCard(achievement)),
      ],
    );
  }

  Widget _buildAchievementCard(Map<String, dynamic> achievement) {
    final isCompleted = achievement['completed'] as bool;
    final color = achievement['color'] as Color;

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      child: GlassCard(
        padding: EdgeInsets.all(16),
        child: Row(
          children: [
            // Achievement Icon
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withOpacity(isCompleted ? 0.2 : 0.1),
                border: Border.all(
                  color: color.withOpacity(isCompleted ? 0.5 : 0.3),
                ),
              ),
              child: Icon(
                achievement['icon'] as IconData,
                color: isCompleted ? color : color.withOpacity(0.5),
                size: 24,
              ),
            ),

            SizedBox(width: 16),

            // Achievement Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    achievement['title'] as String,
                    style: TextStyle(
                      color: isCompleted ? color : Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    achievement['description'] as String,
                    style: TextStyle(
                      color: Colors.grey[400],
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            // Completion Status
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isCompleted ? color.withOpacity(0.2) : Colors.grey.withOpacity(0.2),
                border: Border.all(
                  color: isCompleted ? color.withOpacity(0.5) : Colors.transparent,
                ),
              ),
              child: Icon(
                isCompleted ? Icons.check_rounded : Icons.lock_rounded,
                color: isCompleted ? color : Colors.grey[400],
                size: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// GlassCard Widget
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
        borderRadius: BorderRadius.circular(20),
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
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Padding(
            padding: padding ?? EdgeInsets.all(16),
            child: child,
          ),
        ),
      ),
    );
  }
}