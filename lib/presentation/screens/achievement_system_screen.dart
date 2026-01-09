// lib/screens/achievement_system_screen.dart
import 'package:flutter/material.dart';

class AchievementSystemScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Achievements',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            // Level Progress
            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withOpacity(0.08),
                    Colors.white.withOpacity(0.02),
                  ],
                ),
                border: Border.all(
                  color: Colors.white.withOpacity(0.1),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Level 7',
                            style: TextStyle(
                              color: Colors.greenAccent,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Fitness Enthusiast',
                            style: TextStyle(
                              color: Colors.grey[400],
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.greenAccent,
                            width: 3,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            '7',
                            style: TextStyle(
                              color: Colors.greenAccent,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  LinearProgressIndicator(
                    value: 0.65,
                    backgroundColor: Colors.grey[800],
                    valueColor: AlwaysStoppedAnimation(Colors.greenAccent),
                  ),
                  SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '650/1000 XP',
                        style: TextStyle(color: Colors.grey[400]),
                      ),
                      Text(
                        'Level 8',
                        style: TextStyle(color: Colors.greenAccent),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            SizedBox(height: 24),

            // Badges Section
            Text(
              'Your Badges',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: 16),

            GridView.count(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              crossAxisCount: 3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: [
                _buildBadge('🏃‍♂️', 'Marathoner', 'Run 50km', true),
                _buildBadge('💪', 'Strength Master', 'Lift 1000kg', true),
                _buildBadge('🧘‍♀️', 'Yogi', '30 yoga sessions', true),
                _buildBadge('🔥', 'Consistency', '30 day streak', false),
                _buildBadge('🏆', 'Champion', 'Complete all workouts', false),
                _buildBadge('⭐', 'Early Bird', 'Workout at 6 AM', false),
              ],
            ),

            SizedBox(height: 24),

            // Recent Achievements
            Text(
              'Recent Unlocks',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: 16),

            ..._recentAchievements.map((achievement) {
              return Container(
                margin: EdgeInsets.only(bottom: 12),
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.grey[900],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.greenAccent.withOpacity(0.2),
                      ),
                      child: Center(
                        child: Text(
                          achievement['emoji'],
                          style: TextStyle(fontSize: 20),
                        ),
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            achievement['title'],
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            achievement['description'],
                            style: TextStyle(
                              color: Colors.grey[400],
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      achievement['date'],
                      style: TextStyle(
                        color: Colors.greenAccent,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge(String emoji, String title, String description, bool unlocked) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: unlocked
            ? Colors.greenAccent.withOpacity(0.1)
            : Colors.grey[800]!.withOpacity(0.5),
        border: Border.all(
          color: unlocked ? Colors.greenAccent : Colors.grey[600]!,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            emoji,
            style: TextStyle(fontSize: 24),
          ),
          SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              color: unlocked ? Colors.white : Colors.grey[400],
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 4),
          Text(
            description,
            style: TextStyle(
              color: unlocked ? Colors.grey[400] : Colors.grey[500],
              fontSize: 10,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  final List<Map<String, dynamic>> _recentAchievements = [
    {
      'emoji': '🏃‍♂️',
      'title': 'First 5K Run',
      'description': 'Completed your first 5km run',
      'date': 'Today',
    },
    {
      'emoji': '💪',
      'title': 'Strength Builder',
      'description': 'Lifted 500kg total weight',
      'date': '2 days ago',
    },
    {
      'emoji': '🔥',
      'title': '7 Day Streak',
      'description': 'Workout for 7 consecutive days',
      'date': '1 week ago',
    },
  ];
}