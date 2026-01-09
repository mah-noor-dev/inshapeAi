// lib/presentation/screens/main_screen.dart
import 'package:flutter/material.dart';
import 'dart:math';
import 'dart:ui';
import 'package:provider/provider.dart';

import 'package:inshapeAi/data/models/user_model.dart';
import 'package:inshapeAi/presentation/view_models/profile_view_model.dart';
import 'package:inshapeAi/presentation/view_models/auth_view_model.dart';

import 'workout_list_screen.dart';
import 'ai_coach_screen.dart';
import 'profile_screen.dart';
import 'settings_screen.dart';
import 'stats_screen.dart';
import 'progress_tracking_screen.dart';
import 'add_workout_screen.dart';

// ✅ Renamed to MainScreenWrapper to handle data fetching
class MainScreenWrapper extends StatelessWidget {
  const MainScreenWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    // This wrapper ensures ProfileViewModel is ready before building the main screen
    final user = context.watch<ProfileViewModel>().user;

    if (user == null) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator(color: Colors.greenAccent)),
      );
    }
    // Once the user is loaded, build the actual MainScreen
    return MainScreen(user: user);
  }
}

class MainScreen extends StatefulWidget {
  // ✅ ADDED: Takes the loaded user as a parameter
  final UserModel user;
  const MainScreen({super.key, required this.user});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late AnimationController _typingController;
  late AnimationController _pulseController;
  late AnimationController _progressController;
  late Animation<double> _typingAnimation;
  late Animation<double> _pulseAnimation;
  late Animation<double> _progressAnimation;

  int _currentIndex = 0;
  String _displayText = '';
  // ✅ UPDATED: Full text is now dynamically set from user data
  late String _fullText;
  int _charIndex = 0;

  // Drawer key
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Mock data (can be replaced with live data later)
  final int _steps = 8247;
  final int _goal = 10000;
  final double _calories = 420;
  final int _heartRate = 72;
  final int _activeMinutes = 45;
  final double _distance = 6.2;

  List<Map<String, dynamic>> _recentWorkouts = [];
  List<Map<String, dynamic>> _quickStats = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // ✅ UPDATED: Use the user's name passed to the widget
    _fullText = 'Hi ${widget.user.name.split(' ').first}!';

    _initializeControllers();
    _loadMockData();
    _startTypingAnimation();
  }

  void _initializeControllers() {
    _typingController = AnimationController(duration: const Duration(milliseconds: 1500), vsync: this);
    _pulseController = AnimationController(duration: const Duration(seconds: 2), vsync: this)..repeat(reverse: true);
    _progressController = AnimationController(duration: const Duration(milliseconds: 2000), vsync: this);
    _typingAnimation = CurvedAnimation(parent: _typingController, curve: Curves.easeInOut);
    _pulseAnimation = CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut);
    _progressAnimation = Tween<double>(begin: 0, end: _steps / _goal).animate(CurvedAnimation(parent: _progressController, curve: Curves.elasticOut));
    _progressController.forward();
  }

  void _loadMockData() {
    _quickStats = [
      {'title': 'Heart Rate', 'value': _heartRate.toString(), 'unit': 'bpm', 'icon': Icons.favorite, 'color': Colors.redAccent, 'progress': 0.8},
      {'title': 'Active Minutes', 'value': _activeMinutes.toString(), 'unit': 'min', 'icon': Icons.timer, 'color': Colors.greenAccent, 'progress': 0.9},
      {'title': 'Distance', 'value': _distance.toString(), 'unit': 'km', 'icon': Icons.directions_walk, 'color': Colors.blueAccent, 'progress': 0.7},
      {'title': 'Calories', 'value': _calories.toString(), 'unit': 'cal', 'icon': Icons.local_fire_department, 'color': Colors.orangeAccent, 'progress': 0.6},
    ];
    _recentWorkouts = [
      {'title': 'Morning Run', 'duration': '45 min', 'calories': '320 cal', 'type': 'Cardio', 'icon': Icons.directions_run, 'time': 'Today, 7:00 AM'},
      {'title': 'Strength Training', 'duration': '60 min', 'calories': '280 cal', 'type': 'Strength', 'icon': Icons.fitness_center, 'time': 'Yesterday, 6:30 PM'},
      {'title': 'Yoga Flow', 'duration': '30 min', 'calories': '150 cal', 'type': 'Flexibility', 'icon': Icons.self_improvement, 'time': '2 days ago'},
    ];
  }

  void _startTypingAnimation() {
    Future.delayed(const Duration(milliseconds: 500), () {
      if(mounted) _typingController.forward();
    });

    _typingController.addListener(() {
      final textLength = (_fullText.length * _typingAnimation.value).round();
      if (textLength != _charIndex) {
        setState(() {
          _displayText = _fullText.substring(0, textLength);
          _charIndex = textLength;
        });
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      _progressController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _typingController.dispose();
    _pulseController.dispose();
    _progressController.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _navigateToProgressTracking() => Navigator.push(context, MaterialPageRoute(builder: (context) => ProgressTrackingScreen()));
  void _navigateToAddWorkout() => Navigator.push(context, MaterialPageRoute(builder: (context) => AddWorkoutScreen()));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.black,
      drawer: _buildDrawer(),
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToAddWorkout,
        backgroundColor: Colors.greenAccent,
        foregroundColor: Colors.black,
        elevation: 10,
        child: const Icon(Icons.add, size: 30),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      body: Stack(
        children: [
          _buildEnhancedBackground(),
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  // ✅ UPDATED: Pass user to the app bar
                  _buildEnhancedAppBar(widget.user),
                  const SizedBox(height: 40),
                  _buildAdvancedStepCounter(),
                  const SizedBox(height: 30),
                  _buildQuickStatsGrid(),
                  const SizedBox(height: 40),
                  // ✅ FIXED: Properly centered START WORKOUT button
                  _buildActionButtons(),
                  const SizedBox(height: 30),
                  _buildRecentWorkouts(),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
          _buildEnhancedAICoachButton(),
        ],
      ),
      bottomNavigationBar: _buildEnhancedBottomNavigationBar(),
    );
  }

  // ✅ FIXED: Drawer with all navigation options
  Widget _buildDrawer() {
    return Container(
      width: MediaQuery.of(context).size.width * 0.8,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black.withOpacity(0.9),
            const Color(0xFF0A1F0A).withOpacity(0.95),
            Colors.black.withOpacity(0.9),
          ],
        ),
        border: Border(right: BorderSide(color: Colors.greenAccent.withOpacity(0.3))),
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Column(
          children: [
            // Drawer Header
            Container(
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: Colors.greenAccent.withOpacity(0.2))),
              ),
              child: Column(
                children: [
                  // User Profile
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileScreen()));
                    },
                    child: _buildProfileAvatar(widget.user.profileImageUrl),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.user.name,
                    style: const TextStyle(
                      color: Colors.greenAccent,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.user.email,
                    style: TextStyle(
                      color: Colors.grey[400],
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            // Navigation Items
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 20),
                children: [
                  _buildDrawerItem(
                    icon: Icons.home_rounded,
                    title: 'Home',
                    onTap: () {
                      Navigator.pop(context);
                      // Already on home
                    },
                  ),
                  _buildDrawerItem(
                    icon: Icons.fitness_center_rounded,
                    title: 'Workouts',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const WorkoutListScreen()));
                    },
                  ),
                  _buildDrawerItem(
                    icon: Icons.bar_chart_rounded,
                    title: 'Stats',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const StatsScreen()));
                    },
                  ),
                  _buildDrawerItem(
                    icon: Icons.track_changes_rounded,
                    title: 'Progress Tracking',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (context) => ProgressTrackingScreen()));
                    },
                  ),
                  _buildDrawerItem(
                    icon: Icons.psychology_rounded,
                    title: 'AI Coach',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (context) => AICoachScreen()));
                    },
                  ),
                  const Divider(color: Colors.greenAccent, height: 30, indent: 20, endIndent: 20),
                  _buildDrawerItem(
                    icon: Icons.person_rounded,
                    title: 'Profile',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileScreen()));
                    },
                  ),
                  _buildDrawerItem(
                    icon: Icons.settings_rounded,
                    title: 'Settings',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsScreen()));
                    },
                  ),
                  const Divider(color: Colors.greenAccent, height: 30, indent: 20, endIndent: 20),
                  _buildDrawerItem(
                    icon: Icons.exit_to_app_rounded,
                    title: 'Logout',
                    color: Colors.redAccent,
                    onTap: () {
                      context.read<AuthViewModel>().logOut();
                    },
                  ),
                ],
              ),
            ),

            // Footer
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'Inshaoe v1.0',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? color,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: color ?? Colors.greenAccent,
        size: 24,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: color ?? Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: Icon(
        Icons.chevron_right_rounded,
        color: Colors.greenAccent.withOpacity(0.5),
      ),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
    );
  }

  // ✅ FIXED: Welcome text layout - now properly on separate lines
  Widget _buildEnhancedAppBar(UserModel user) {
    return Row(
      children: [
        // Menu button
        _buildGlassIconButton(
          icon: Icons.menu_rounded,
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        const Spacer(),
        // ✅ FIXED: Properly centered welcome text with separate lines
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                'Welcome Back,',
                style: TextStyle(
                  color: Colors.grey[400],
                  fontSize: 14,
                  fontWeight: FontWeight.w300,
                  letterSpacing: 1,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                child: Text(
                  _displayText,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.greenAccent,
                    letterSpacing: 1.5,
                    shadows: [
                      Shadow(color: Colors.greenAccent.withOpacity(0.8), blurRadius: 20),
                      Shadow(color: Colors.greenAccent.withOpacity(0.4), blurRadius: 40),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        // Profile avatar
        GestureDetector(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileScreen())),
          child: _buildProfileAvatar(user.profileImageUrl),
        ),
      ],
    );
  }

  // ✅ UPDATED: Takes profile image URL
  Widget _buildProfileAvatar(String? imageUrl) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [Colors.greenAccent, Colors.lightGreenAccent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.greenAccent.withOpacity(0.4),
            blurRadius: 15,
            spreadRadius: 2,
          ),
        ],
      ),
      child: CircleAvatar(
        backgroundColor: Colors.transparent,
        backgroundImage: (imageUrl != null && imageUrl.isNotEmpty) ? NetworkImage(imageUrl) : null,
        child: (imageUrl == null || imageUrl.isEmpty) ? const Icon(Icons.person, color: Colors.black, size: 20) : null,
      ),
    );
  }

  Widget _buildEnhancedBottomNavigationBar() {
    final navItems = [
      {'icon': Icons.home_rounded, 'label': 'Home', 'route': null},
      {'icon': Icons.fitness_center_rounded, 'label': 'Workouts', 'route': WorkoutListScreen()},
      // Placeholder for FAB
      null,
      {'icon': Icons.bar_chart_rounded, 'label': 'Stats', 'route': StatsScreen()},
      {'icon': Icons.person_rounded, 'label': 'Profile', 'route': ProfileScreen()},
    ];
    const double bottomNavBarHeight = 80;

    return Container(
      height: bottomNavBarHeight,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.6),
              borderRadius: BorderRadius.circular(25),
              border: Border.all(color: Colors.white.withOpacity(0.1), width: 1),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: navItems.asMap().entries.map((entry) {
                final index = entry.key;
                final item = entry.value;

                // Placeholder for FAB area
                if (item == null) {
                  return const SizedBox(width: 60);
                }

                final isSelected = _currentIndex == index;

                return GestureDetector(
                  onTap: () {
                    setState(() => _currentIndex = index);
                    if (item['route'] != null && mounted) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => item['route'] as Widget),
                      );
                    }
                  },
                  child: SizedBox(
                    width: 60,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          item['icon'] as IconData,
                          color: isSelected ? Colors.greenAccent : Colors.grey[600],
                          size: 24,
                        ),
                        const SizedBox(height: 4),
                        if (isSelected)
                          Container(
                            width: 5,
                            height: 5,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.greenAccent,
                            ),
                          )
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }

  // ✅ FIXED: Properly centered START WORKOUT button with padding
  Widget _buildActionButtons() {
    return Container(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Main START WORKOUT button - now properly centered with equal padding
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20), // Equal left/right padding
            child: _buildEnhancedNeonButton(
              text: 'START WORKOUT',
              icon: Icons.play_arrow_rounded,
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const WorkoutListScreen()),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Smaller action buttons below - also centered
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20), // Equal left/right padding
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildQuickActionButton(
                  icon: Icons.add_rounded,
                  onPressed: _navigateToAddWorkout,
                ),
                const SizedBox(width: 20),
                _buildQuickActionButton(
                  icon: Icons.insights_rounded,
                  onPressed: _navigateToProgressTracking,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Rest of the methods remain the same...
  Widget _buildGlassIconButton({required IconData icon, required VoidCallback onPressed}) {
    return GestureDetector(
      onTap: onPressed,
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
          border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 10,
            ),
          ],
        ),
        child: Icon(icon, color: Colors.greenAccent, size: 20),
      ),
    );
  }

  Widget _buildAdvancedStepCounter() {
    return AnimatedBuilder(
      animation: _progressAnimation,
      builder: (context, child) {
        final progress = _progressAnimation.value;
        return GestureDetector(
          onTap: _navigateToProgressTracking,
          child: GlassCard(
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'TODAY\'S PROGRESS',
                      style: TextStyle(
                        color: Colors.grey[400],
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 2,
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios_rounded, color: Colors.greenAccent, size: 14),
                  ],
                ),
                const SizedBox(height: 25),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [Colors.greenAccent.withOpacity(0.1), Colors.transparent],
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 180,
                      height: 180,
                      child: CustomPaint(
                        painter: _CircularProgressPainter(
                          progress: progress,
                          color: Colors.greenAccent,
                        ),
                      ),
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${_steps.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.greenAccent,
                            fontFeatures: const [FontFeature.tabularFigures()],
                            shadows: [
                              Shadow(
                                color: Colors.greenAccent.withOpacity(0.6),
                                blurRadius: 15,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'steps',
                          style: TextStyle(
                            color: Colors.grey[400],
                            fontSize: 14,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Container(
                  height: 8,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    color: Colors.white.withOpacity(0.1),
                  ),
                  child: Stack(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 1000),
                        width: (MediaQuery.of(context).size.width - 80) * progress,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          gradient: const LinearGradient(
                            colors: [Colors.greenAccent, Colors.lightGreenAccent],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.greenAccent.withOpacity(0.6),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${(progress * 100).toStringAsFixed(1)}%',
                      style: const TextStyle(
                        color: Colors.greenAccent,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Goal: ${_goal.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')} steps',
                      style: TextStyle(
                        color: Colors.grey[400],
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildQuickStatsGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.2,
      ),
      itemCount: _quickStats.length,
      itemBuilder: (context, index) {
        final stat = _quickStats[index];
        return _buildStatCard(stat);
      },
    );
  }

  Widget _buildStatCard(Map<String, dynamic> stat) {
    return GestureDetector(
      onTap: _navigateToProgressTracking,
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: (stat['color'] as Color).withOpacity(0.2),
                  ),
                  child: Icon(
                    stat['icon'] as IconData,
                    color: stat['color'] as Color,
                    size: 20,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.greenAccent.withOpacity(0.1),
                    border: Border.all(color: Colors.greenAccent.withOpacity(0.3)),
                  ),
                  child: Text(
                    stat['unit'] as String,
                    style: const TextStyle(
                      color: Colors.greenAccent,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  stat['value'] as String,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  stat['title'] as String,
                  style: TextStyle(
                    color: Colors.grey[400],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            Container(
              height: 4,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                color: Colors.white.withOpacity(0.1),
              ),
              child: Stack(
                children: [
                  Container(
                    width: (MediaQuery.of(context).size.width * 0.4) * (stat['progress'] as double),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      color: stat['color'] as Color,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEnhancedNeonButton({
    required String text,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        height: 60,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Colors.greenAccent, Colors.lightGreenAccent],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.greenAccent.withOpacity(0.6),
              blurRadius: 25,
              spreadRadius: 3,
            ),
            BoxShadow(
              color: Colors.greenAccent.withOpacity(0.3),
              blurRadius: 50,
              spreadRadius: 8,
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    colors: [
                      Colors.white.withOpacity(0.2),
                      Colors.transparent,
                      Colors.white.withOpacity(0.1),
                    ],
                    stops: const [0.0, 0.5, 1.0],
                  ),
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: Colors.black, size: 24),
                const SizedBox(width: 12),
                Text(
                  text,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: [
              Colors.white.withOpacity(0.1),
              Colors.white.withOpacity(0.05),
            ],
          ),
          border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 15,
            ),
          ],
        ),
        child: Icon(icon, color: Colors.greenAccent, size: 24),
      ),
    );
  }

  Widget _buildRecentWorkouts() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'RECENT WORKOUTS',
                style: TextStyle(
                  color: Colors.grey[400],
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 2,
                ),
              ),
              GestureDetector(
                onTap: _navigateToProgressTracking,
                child: const Text(
                  'View All',
                  style: TextStyle(
                    color: Colors.greenAccent,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ..._recentWorkouts.map((workout) => _buildWorkoutCard(workout)),
      ],
    );
  }

  Widget _buildWorkoutCard(Map<String, dynamic> workout) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    Colors.greenAccent.withOpacity(0.3),
                    Colors.lightGreenAccent.withOpacity(0.1),
                  ],
                ),
                border: Border.all(color: Colors.greenAccent.withOpacity(0.3), width: 1),
              ),
              child: Icon(workout['icon'] as IconData, color: Colors.greenAccent, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    workout['title'] as String,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    workout['time'] as String,
                    style: TextStyle(
                      color: Colors.grey[400],
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  workout['duration'] as String,
                  style: const TextStyle(
                    color: Colors.greenAccent,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  workout['calories'] as String,
                  style: TextStyle(
                    color: Colors.grey[400],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEnhancedAICoachButton() {
    return Positioned(
      right: 20,
      bottom: 100,
      child: AnimatedBuilder(
        animation: _pulseController,
        builder: (context, child) {
          return Transform.scale(
            scale: 1 + _pulseAnimation.value * 0.1,
            child: Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Colors.greenAccent.withOpacity(0.8),
                    Colors.greenAccent.withOpacity(0.3),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.greenAccent.withOpacity(0.6),
                    blurRadius: 20 + _pulseAnimation.value * 10,
                    spreadRadius: 5 + _pulseAnimation.value * 3,
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => AICoachScreen())),
                  borderRadius: BorderRadius.circular(35),
                  child: const Icon(Icons.psychology_rounded, color: Colors.black, size: 32),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEnhancedBackground() {
    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.topLeft,
          radius: 1.5,
          colors: [Color(0xFF0A1F0A), Color(0xFF0A0A0A), Colors.black],
        ),
      ),
      child: CustomPaint(
        painter: _BackgroundPainter(_pulseController),
      ),
    );
  }
}

// Rest of the classes remain the same...
class GlassCard extends StatelessWidget {
  final Widget? child;
  final EdgeInsets? padding;
  final double? height;

  const GlassCard({
    super.key,
    this.child,
    this.padding,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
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
            blurRadius: 30,
            spreadRadius: 2,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Padding(
            padding: padding ?? const EdgeInsets.all(20),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _CircularProgressPainter extends CustomPainter {
  final double progress;
  final Color color;

  _CircularProgressPainter({
    required this.progress,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final paint = Paint()
      ..color = color.withOpacity(0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    // Background circle
    canvas.drawCircle(center, radius, paint);

    // Progress arc
    final progressPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 10);

    final sweepAngle = 2 * pi * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      sweepAngle,
      false,
      progressPaint,
    );

    // Inner glow
    final innerPaint = Paint()
      ..color = color.withOpacity(0.1)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius - 4, innerPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _BackgroundPainter extends CustomPainter {
  final AnimationController controller;

  _BackgroundPainter(this.controller);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.greenAccent.withOpacity(0.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    // Animated grid
    final gridSize = 60.0;
    final animationValue = controller.value;

    for (double x = 0; x < size.width; x += gridSize) {
      final path = Path();
      path.moveTo(x, 0);
      path.lineTo(x, size.height);
      canvas.drawPath(
        path,
        paint
          ..color = Colors.greenAccent.withOpacity(
            0.03 + sin(animationValue * pi * 2 + x * 0.01) * 0.02,
          ),
      );
    }

    for (double y = 0; y < size.height; y += gridSize) {
      final path = Path();
      path.moveTo(0, y);
      path.lineTo(size.width, y);
      canvas.drawPath(
        path,
        paint
          ..color = Colors.greenAccent.withOpacity(
            0.03 + cos(animationValue * pi * 2 + y * 0.01) * 0.02,
          ),
      );
    }

    // Floating particles
    final particlePaint = Paint()
      ..color = Colors.greenAccent.withOpacity(0.3)
      ..style = PaintingStyle.fill;

    for (int i = 0; i < 8; i++) {
      final progress = (animationValue + i * 0.125) % 1.0;
      final x = size.width * progress;
      final y = size.height * (0.2 + sin(progress * pi * 4 + i) * 0.1);

      canvas.drawCircle(
        Offset(x, y),
        2 + sin(progress * pi * 8 + i) * 1.5,
        particlePaint
          ..color = Colors.greenAccent.withOpacity(
            0.2 + sin(progress * pi * 8 + i) * 0.2,
          ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}