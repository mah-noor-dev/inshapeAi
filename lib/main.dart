// lib/main.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

// ✅ NAYE IMPORTS JO WORKOUTVIEWMODEL KO CHAHIYE
import 'package:inshapeAi/data/models/workout_model.dart';
import 'package:inshapeAi/data/services/firebase_service.dart';

// Baaqi ke puraane imports
import 'package:inshapeAi/presentation/view_models/workout_view_model.dart';
import 'package:inshapeAi/presentation/screens/auth_wrapper.dart';
import 'package:inshapeAi/presentation/view_models/auth_view_model.dart';
import 'package:inshapeAi/presentation/view_models/profile_view_model.dart';

class WorkoutViewModel extends ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  Future<String?> addWorkout(WorkoutSession workout) async {
    _setLoading(true);
    String? error;
    try {
      await _firebaseService.addWorkout(workout);
    } catch (e) {
      error = e.toString();
    }
    _setLoading(false);
    return error;
  }
}
// ✅======================================================================
// ✅ END OF FORCED SOLUTION
// ✅======================================================================


void main() async {
  print("🚀 App starting...");
  WidgetsFlutterBinding.ensureInitialized();
  print("📦 Initializing Firebase...");
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  print("✅ Firebase initialized, running app...");
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProxyProvider<AuthViewModel, ProfileViewModel>(
          create: (_) => ProfileViewModel(null),
          update: (_, auth, previous) => ProfileViewModel(auth.user?.uid),
        ),
        // Ab yeh WorkoutViewModel ko issi file se utha lega
        ChangeNotifierProvider(create: (_) => WorkoutViewModel()),
      ],
      child: const InShapeAI(),
    ),
  );
}

class InShapeAI extends StatelessWidget {
  const InShapeAI({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'InShape AI',
      theme: ThemeData.dark().copyWith(
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          filled: true,
          fillColor: Colors.grey[900],
        ),
      ),
      home: const AuthWrapper(),
    );
  }
}
