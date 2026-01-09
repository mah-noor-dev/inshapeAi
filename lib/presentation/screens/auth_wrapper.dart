// lib/presentation/screens/auth_wrapper.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:inshapeAi/presentation/view_models/auth_view_model.dart';
import 'package:inshapeAi/presentation/screens/login_screen.dart';

// ✅ Naya Import
import 'main_screen.dart'; // Ab hum MainScreenWrapper ko use karein ge

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authViewModel = context.watch<AuthViewModel>();

    // Jab tak Firebase Auth decide kar raha hai ke user logged in hai ya nahi,
    // loading indicator dikhayein.
    if (authViewModel.isLoading) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator(color: Colors.greenAccent)),
      );
    }

    // Agar user logged in hai...
    if (authViewModel.user != null) {
      // ✅ FIX: Ab hum 'MainScreen' ko direct call nahi kar rahe.
      // Hum 'MainScreenWrapper' ko call kar rahe hain.
      // MainScreenWrapper ka kaam hai pehle user ka profile data load karna
      // aur phir MainScreen ko dena.
      return const MainScreenWrapper();
    }
    // Agar user logged in nahi hai...
    else {
      // Login screen dikhayein.
      return const LoginScreen();
    }
  }
}
