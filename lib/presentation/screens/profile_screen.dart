// lib/presentation/screens/profile_screen.dart
import 'package:flutter/material.dart';
import 'dart:math';
import 'dart:ui';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import 'package:inshapeAi/data/models/user_model.dart';
import 'package:inshapeAi/presentation/view_models/profile_view_model.dart';
import 'achievement_system_screen.dart'; // NEW IMPORT

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> with TickerProviderStateMixin {
  late AnimationController _pulseController;

  // ✅ All mock data has been removed. Data will come from ProfileViewModel.

  // ✅ NEW: Function to handle picking and uploading an image
  Future<void> _pickAndUploadImage(BuildContext context) async {
    final viewModel = context.read<ProfileViewModel>();
    if (viewModel.user == null) return;

    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);

    if (pickedFile != null) {
      File imageFile = File(pickedFile.path);
      // This will upload the image and update the user's profile URL in Firebase
      await viewModel.uploadProfileImage(imageFile);
    }
  }

  // ✅ NEW: Function to show the edit dialog, now connected to the ViewModel
  void _showEditProfileDialog(BuildContext context, UserModel user) {
    showDialog(
      context: context,
      builder: (context) => EditProfileDialog(
        userProfile: {
          'name': user.name,
          'age': user.age,
          'height': user.height.toString(),
          'weight': user.weight.toString(),
          'goal': user.fitnessLevel,
        },
        onSave: (updatedProfile) {
          // Call the ViewModel to update the data in Firebase
          context.read<ProfileViewModel>().updateUserProfile(updatedProfile);
        },
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _navigateToAchievements() {
    Navigator.push(context, MaterialPageRoute(builder: (context) => AchievementSystemScreen()));
  }

  @override
  Widget build(BuildContext context) {
    // ✅ ADDED: Get the ProfileViewModel from Provider
    final profileViewModel = context.watch<ProfileViewModel>();
    final user = profileViewModel.user;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          _buildBackground(),

          // ✅ UPDATED: Show loading indicator while fetching data
          if (profileViewModel.isLoading && user == null)
            const Center(child: CircularProgressIndicator(color: Colors.greenAccent)),

          // ✅ UPDATED: Handle case where user data is not available
          if (!profileViewModel.isLoading && user == null)
            const Center(child: Text("Could not load user profile.", style: TextStyle(color: Colors.white))),

          // ✅ UPDATED: Show UI only when user data is available
          if (user != null)
            SafeArea(
              child: Column(
                children: [
                  _buildHeader(),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          const SizedBox(height: 10),
                          // Pass user data and loading state to the header
                          _buildProfileHeader(user, profileViewModel.isLoading),
                          const SizedBox(height: 20),
                          // These widgets still use mock data, you can refactor them later
                          _buildAchievementsSection(),
                          const SizedBox(height: 20),
                          _buildActivityChart(),
                          const SizedBox(height: 20),
                          _buildHealthStats(),
                          const SizedBox(height: 20),
                          _buildPastWorkouts(),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          // ✅ UPDATED: Show button only when user data is available
          if (user != null) _buildEditProfileButton(user),
        ],
      ),
    );
  }

  // --- UI WIDGETS ---
  // The only changes are to accept live data instead of mock data.
  // The UI appearance is identical.

  Widget _buildBackground() {
    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.topLeft,
          radius: 1.5,
          colors: [Color(0xFF0A1F0A), Color(0xFF0A0A0A), Colors.black],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(colors: [Colors.white.withOpacity(0.1), Colors.white.withOpacity(0.05)]),
                border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
              ),
              child: const Icon(Icons.arrow_back_rounded, color: Colors.greenAccent, size: 20),
            ),
          ),
          const Spacer(),
          const Text('PROFILE', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.greenAccent, letterSpacing: 2)),
          const Spacer(),
          Container(width: 44, height: 44),
        ],
      ),
    );
  }

  // ✅ UPDATED: This widget now takes live user data
  Widget _buildProfileHeader(UserModel user, bool isLoading) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            children: [
              // Avatar
              GestureDetector(
                onTap: () => _pickAndUploadImage(context),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(colors: [Colors.greenAccent, Colors.lightGreenAccent], begin: Alignment.topLeft, end: Alignment.bottomRight),
                        boxShadow: [BoxShadow(color: Colors.greenAccent.withOpacity(0.4), blurRadius: 15, spreadRadius: 3)],
                      ),
                      child: CircleAvatar(
                        radius: 35,
                        backgroundColor: Colors.transparent,
                        backgroundImage: (user.profileImageUrl != null && user.profileImageUrl!.isNotEmpty) ? NetworkImage(user.profileImageUrl!) : null,
                        child: (user.profileImageUrl == null || user.profileImageUrl!.isEmpty) ? const Icon(Icons.person_rounded, color: Colors.black, size: 32) : null,
                      ),
                    ),
                    if (isLoading) const CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                    const SizedBox(height: 4),
                    Text('${user.age} years • Member since ${user.createdAt.toDate().year}', style: TextStyle(color: Colors.grey[400], fontSize: 12)),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.greenAccent.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.greenAccent.withOpacity(0.3)),
                      ),
                      child: Text(user.fitnessLevel, style: const TextStyle(color: Colors.greenAccent, fontSize: 11, fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(border: Border(top: BorderSide(color: Colors.white.withOpacity(0.1)), bottom: BorderSide(color: Colors.white.withOpacity(0.1)))),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem('Height', '${user.height.toStringAsFixed(1)} cm'),
                _buildStatItem('Weight', '${user.weight.toStringAsFixed(1)} kg'),
                _buildStatItem('Workouts', '12'), // Mocked for now
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ✅ UPDATED: This button now passes the live user data to the dialog
  Widget _buildEditProfileButton(UserModel user) {
    return Positioned(
      right: 16,
      bottom: 80,
      child: AnimatedBuilder(
        animation: _pulseController,
        builder: (context, child) {
          return Transform.scale(
            scale: 1 + _pulseController.value * 0.1,
            child: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(colors: [Colors.greenAccent, Colors.lightGreenAccent], begin: Alignment.topLeft, end: Alignment.bottomRight),
                boxShadow: [BoxShadow(color: Colors.greenAccent.withOpacity(0.6), blurRadius: 12 + _pulseController.value * 4, spreadRadius: 2 + _pulseController.value * 1)],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    // Pass the live user data
                    _showEditProfileDialog(context, user);
                  },
                  borderRadius: BorderRadius.circular(25),
                  child: const Icon(Icons.edit_rounded, color: Colors.black, size: 20),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // --- The rest of your UI widgets are unchanged as they use mock data ---
  // (You can refactor these later to use live data as well)
  Widget _buildAchievementsSection() { final _navigateToAchievements = () {Navigator.push(context,MaterialPageRoute(builder: (context) => AchievementSystemScreen()));}; return GestureDetector(onTap: _navigateToAchievements, child: GlassCard(padding: const EdgeInsets.all(16), child: Row(children: [Container(width: 50, height: 50, decoration: BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [Colors.orangeAccent.withOpacity(0.3), Colors.orange.withOpacity(0.1)]), border: Border.all(color: Colors.orangeAccent.withOpacity(0.5), width: 2)), child: const Icon(Icons.emoji_events_rounded, color: Colors.orangeAccent, size: 24)), const SizedBox(width: 16), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Achievements', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)), const SizedBox(height: 4), Text('Level 7 • 12 badges unlocked', style: TextStyle(color: Colors.grey[400], fontSize: 12))])), const Icon(Icons.chevron_right_rounded, color: Colors.greenAccent, size: 20)])));}
  Widget _buildStatItem(String title, String value) {return Column(children: [Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.greenAccent)), const SizedBox(height: 4), Text(title, style: TextStyle(color: Colors.grey[400], fontSize: 11))]);}
  Widget _buildActivityChart() { final _weeklySteps = [{'day': 'Mon', 'steps': 8247}, {'day': 'Tue', 'steps': 6543}, {'day': 'Wed', 'steps': 9321}, {'day': 'Thu', 'steps': 7456}, {'day': 'Fri', 'steps': 11234}, {'day': 'Sat', 'steps': 8765}, {'day': 'Sun', 'steps': 9876}]; final maxSteps = _weeklySteps.map((e) => e['steps'] as int).reduce(max); return GlassCard(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: [const Icon(Icons.trending_up_rounded, color: Colors.greenAccent, size: 18), const SizedBox(width: 8), const Text('WEEKLY ACTIVITY', style: TextStyle(color: Colors.greenAccent, fontSize: 13, fontWeight: FontWeight.w600)), const Spacer(), Text('${_weeklySteps.last['steps']} steps today', style: TextStyle(color: Colors.grey[400], fontSize: 11))]), const SizedBox(height: 16), SizedBox(height: 120, child: Row(crossAxisAlignment: CrossAxisAlignment.end, mainAxisAlignment: MainAxisAlignment.spaceAround, children: _weeklySteps.map((dayData) {final steps = dayData['steps'] as int; final height = (steps / maxSteps) * 80; final isToday = dayData['day'] == 'Sun'; return _buildBarChartItem(dayData['day'] as String, steps, height, isToday);}).toList()))]));}
  Widget _buildBarChartItem(String day, int steps, double height, bool isToday) {return Column(mainAxisAlignment: MainAxisAlignment.end, children: [AnimatedContainer(duration: const Duration(milliseconds: 800), curve: Curves.easeOut, width: 16, height: height, decoration: BoxDecoration(gradient: LinearGradient(colors: isToday ? [const Color(0xFF34E0FF), const Color(0xFF9B67FF)] : [const Color(0xFF34E0FF).withOpacity(0.6), const Color(0xFF9B67FF).withOpacity(0.6)], begin: Alignment.bottomCenter, end: Alignment.topCenter), borderRadius: BorderRadius.circular(8), boxShadow: [BoxShadow(color: const Color(0xFF34E0FF).withOpacity(isToday ? 0.4 : 0.2), blurRadius: isToday ? 8 : 4, spreadRadius: isToday ? 1 : 0.5)])), const SizedBox(height: 6), Text(day, style: TextStyle(color: isToday ? Colors.greenAccent : Colors.grey[400], fontSize: 11, fontWeight: isToday ? FontWeight.w600 : FontWeight.normal)), const SizedBox(height: 2), Text('${(steps / 1000).toStringAsFixed(1)}k', style: TextStyle(color: Colors.grey[400], fontSize: 9))]);}
  Widget _buildHealthStats() {return Row(children: [Expanded(child: GlassCard(padding: const EdgeInsets.all(12), child: Column(children: [const Icon(Icons.favorite_rounded, color: Colors.redAccent, size: 20), const SizedBox(height: 6), const Text('72', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.redAccent)), const SizedBox(height: 2), Text('BPM', style: TextStyle(color: Colors.grey[400], fontSize: 10))]))), const SizedBox(width: 10), Expanded(child: GlassCard(padding: const EdgeInsets.all(12), child: Column(children: [const Icon(Icons.local_fire_department_rounded, color: Colors.orangeAccent, size: 20), const SizedBox(height: 6), const Text('2,450', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.orangeAccent)), const SizedBox(height: 2), Text('Calories', style: TextStyle(color: Colors.grey[400], fontSize: 10))]))), const SizedBox(width: 10), Expanded(child: GlassCard(padding: const EdgeInsets.all(12), child: Column(children: [const Icon(Icons.nightlight_round, color: Colors.blueAccent, size: 20), const SizedBox(height: 6), const Text('7.5', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blueAccent)), const SizedBox(height: 2), Text('Hours', style: TextStyle(color: Colors.grey[400], fontSize: 10))])))]);}
  Widget _buildPastWorkouts() { final _pastWorkouts = [{'date': 'Today', 'type': 'Full Body Strength', 'duration': '45 min', 'calories': 320, 'completed': true}, {'date': 'Yesterday', 'type': 'Morning Cardio', 'duration': '30 min', 'calories': 280, 'completed': true}, {'date': '2 days ago', 'type': 'Yoga & Stretch', 'duration': '40 min', 'calories': 180, 'completed': true}]; return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: Row(children: [const Icon(Icons.history_rounded, color: Colors.greenAccent, size: 18), const SizedBox(width: 8), const Text('RECENT WORKOUTS', style: TextStyle(color: Colors.greenAccent, fontSize: 13, fontWeight: FontWeight.w600)), const Spacer(), Text('${_pastWorkouts.length} completed', style: TextStyle(color: Colors.grey[400], fontSize: 11))])), const SizedBox(height: 12), ..._pastWorkouts.map((workout) => _buildWorkoutItem(workout))]);}
  Widget _buildWorkoutItem(Map<String, dynamic> workout) {IconData _getWorkoutIcon(String workoutType) {if (workoutType.toLowerCase().contains('cardio')) return Icons.directions_run_rounded; if (workoutType.toLowerCase().contains('strength')) return Icons.fitness_center_rounded; if (workoutType.toLowerCase().contains('yoga')) return Icons.self_improvement_rounded; if (workoutType.toLowerCase().contains('hiit')) return Icons.timer_rounded; return Icons.fitness_center_rounded;} return Container(margin: const EdgeInsets.only(bottom: 10), child: GlassCard(padding: const EdgeInsets.all(12), child: Row(children: [Container(width: 40, height: 40, decoration: BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [Colors.greenAccent.withOpacity(0.3), Colors.lightGreenAccent.withOpacity(0.1)]), border: Border.all(color: Colors.greenAccent.withOpacity(0.3))), child: Icon(_getWorkoutIcon(workout['type'] as String), color: Colors.greenAccent, size: 18)), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(workout['type'] as String, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis), const SizedBox(height: 2), Text(workout['date'] as String, style: TextStyle(color: Colors.grey[400], fontSize: 11))])), Column(crossAxisAlignment: CrossAxisAlignment.end, children: [Text(workout['duration'] as String, style: const TextStyle(color: Colors.greenAccent, fontSize: 12, fontWeight: FontWeight.w600)), const SizedBox(height: 2), Text('${workout['calories']} cal', style: TextStyle(color: Colors.grey[400], fontSize: 10))])])));}}

// --- EditProfileDialog and GlassCard are unchanged. ---
// --- They are included here for completeness. ---
class EditProfileDialog extends StatefulWidget {
  final Map<String, dynamic> userProfile;
  final Function(Map<String, dynamic>) onSave;
  const EditProfileDialog({super.key, required this.userProfile, required this.onSave});
  @override
  State<EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<EditProfileDialog> {
  late TextEditingController _nameController;
  late TextEditingController _ageController;
  late TextEditingController _heightController;
  late TextEditingController _weightController;
  late TextEditingController _goalController;
  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.userProfile['name']);
    _ageController = TextEditingController(text: widget.userProfile['age'].toString());
    _heightController = TextEditingController(text: widget.userProfile['height']);
    _weightController = TextEditingController(text: widget.userProfile['weight']);
    _goalController = TextEditingController(text: widget.userProfile['goal']);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _goalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: GlassCard(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Edit Profile', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.greenAccent)),
              const SizedBox(height: 16),
              _buildTextField('Full Name', _nameController),
              const SizedBox(height: 10),
              _buildTextField('Age', _ageController, keyboardType: TextInputType.number),
              const SizedBox(height: 10),
              _buildTextField('Height (cm)', _heightController, keyboardType: TextInputType.number),
              const SizedBox(height: 10),
              _buildTextField('Weight (kg)', _weightController, keyboardType: TextInputType.number),
              const SizedBox(height: 10),
              _buildTextField('Fitness Goal', _goalController),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        height: 45,
                        decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.greenAccent.withOpacity(0.5))),
                        child: const Center(child: Text('CANCEL', style: TextStyle(color: Colors.greenAccent, fontSize: 14, fontWeight: FontWeight.w600))),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        widget.onSave({
                          'name': _nameController.text,
                          'age': int.tryParse(_ageController.text) ?? 0,
                          'height': _heightController.text,
                          'weight': _weightController.text,
                          'goal': _goalController.text,
                        });
                        Navigator.pop(context);
                      },
                      child: Container(
                        height: 45,
                        decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), gradient: const LinearGradient(colors: [Colors.greenAccent, Colors.lightGreenAccent])),
                        child: const Center(child: Text('SAVE', style: TextStyle(color: Colors.black, fontSize: 14, fontWeight: FontWeight.bold))),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, {TextInputType? keyboardType}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: Colors.grey[400], fontSize: 11, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Container(
          height: 40,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), color: Colors.white.withOpacity(0.05), border: Border.all(color: Colors.white.withOpacity(0.1))),
          child: TextField(controller: controller, keyboardType: keyboardType, style: const TextStyle(color: Colors.white, fontSize: 14), decoration: const InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.symmetric(horizontal: 12))),
        ),
      ],
    );
  }
}

class GlassCard extends StatelessWidget {
  final Widget? child;
  final EdgeInsets? padding;
  final double? height;
  final double? width;
  const GlassCard({super.key, this.child, this.padding, this.height, this.width});
  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Colors.white.withOpacity(0.08), Colors.white.withOpacity(0.02)]),
        border: Border.all(color: Colors.white.withOpacity(0.1), width: 1),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 15, spreadRadius: 2)],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8), child: Padding(padding: padding ?? const EdgeInsets.all(12), child: child)),
      ),
    );
  }
}
