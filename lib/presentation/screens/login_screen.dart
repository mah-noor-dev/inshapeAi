// lib/presentation/screens/login_screen.dart
import 'package:flutter/material.dart';
import 'dart:math';
import 'dart:ui';
import 'package:provider/provider.dart';
import 'package:inshapeAi/presentation/view_models/auth_view_model.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _isLogin = true;
  bool _isLoading = false;

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 10),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _toggleMode() {
    setState(() {
      _isLogin = !_isLogin;
    });
  }

  // ✅ THIS FUNCTION IS NOW FULLY CORRECT
  void _submitAuthForm() async {
    final authViewModel = context.read<AuthViewModel>();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final name = _nameController.text.trim();

    if (email.isEmpty || password.isEmpty || (!_isLogin && name.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isLogin ? 'Please enter email and password.' : 'Please fill all fields.',
            style: TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.redAccent.withOpacity(0.8),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    String? error;
    if (_isLogin) {
      error = await authViewModel.logIn(email, password);
    } else {
      error = await authViewModel.signUp(email, password, name);
    }

    if (mounted && error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error, // This will now show user-friendly error
            style: TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.redAccent.withOpacity(0.8),
          duration: Duration(seconds: 3),
        ),
      );
    }

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          EnhancedAnimatedBackground(controller: _controller),
          Center(
            child: Container(
              width: MediaQuery.of(context).size.width * 0.9,
              constraints: BoxConstraints(maxWidth: 450, maxHeight: MediaQuery.of(context).size.height * 0.85),
              child: GlassCard(
                child: Container(
                  padding: const EdgeInsets.all(32),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 20),
                        GlassLogo(),
                        const SizedBox(height: 40),
                        Text(_isLogin ? 'WELCOME BACK' : 'CREATE ACCOUNT', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: 3, shadows: [Shadow(color: Colors.greenAccent.withOpacity(0.8), blurRadius: 15, offset: const Offset(0, 0))])),
                        const SizedBox(height: 8),
                        Text(_isLogin ? 'Sign in to continue' : 'Join us today', style: TextStyle(fontSize: 14, color: Colors.grey[400], letterSpacing: 1)),
                        const SizedBox(height: 40),
                        if (!_isLogin) EnhancedNeonTextField(controller: _nameController, hintText: 'Full Name', icon: Icons.person_outline),
                        if (!_isLogin) const SizedBox(height: 20),
                        EnhancedNeonTextField(controller: _emailController, hintText: 'Email Address', icon: Icons.email_outlined),
                        const SizedBox(height: 20),
                        EnhancedNeonTextField(controller: _passwordController, hintText: 'Password', icon: Icons.lock_outline, isPassword: true),
                        const SizedBox(height: 30),
                        if (_isLoading) const CircularProgressIndicator(color: Colors.greenAccent) else EnhancedNeonButton(text: _isLogin ? 'SIGN IN' : 'CREATE ACCOUNT', onPressed: _submitAuthForm),
                        const SizedBox(height: 25),
                        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Text(_isLogin ? "New to our platform?" : "Already have an account?", style: TextStyle(color: Colors.grey[400], fontSize: 14)),
                          const SizedBox(width: 8),
                          MouseRegion(cursor: SystemMouseCursors.click, child: GestureDetector(onTap: _toggleMode, child: Text(_isLogin ? 'Create account' : 'Sign in', style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.w600, fontSize: 14, decoration: TextDecoration.underline, shadows: [Shadow(color: Colors.greenAccent.withOpacity(0.5), blurRadius: 8)])))),
                        ]),
                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}


// --- All your beautiful custom UI widgets are unchanged below ---
class GlassCard extends StatelessWidget {final Widget child; const GlassCard({Key? key, required this.child}) : super(key: key); @override Widget build(BuildContext context) {return Container(decoration: BoxDecoration(borderRadius: BorderRadius.circular(28), gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Colors.white.withOpacity(0.08), Colors.white.withOpacity(0.02)]), border: Border.all(color: Colors.white.withOpacity(0.1), width: 1), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 40, spreadRadius: 5)]), child: ClipRRect(borderRadius: BorderRadius.circular(28), child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20), child: child)));}}
class GlassLogo extends StatelessWidget {@override Widget build(BuildContext context) {return Container(width: 90, height: 90, decoration: BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [Colors.greenAccent.withOpacity(0.3), Colors.lightGreenAccent.withOpacity(0.1)], begin: Alignment.topLeft, end: Alignment.bottomRight), border: Border.all(color: Colors.white.withOpacity(0.2), width: 1.5), boxShadow: [BoxShadow(color: Colors.greenAccent.withOpacity(0.2), blurRadius: 20, spreadRadius: 5)]), child: Stack(children: [Container(margin: const EdgeInsets.all(8), decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [Colors.greenAccent.withOpacity(0.4), Colors.transparent]))), Center(child: Container(width: 40, height: 40, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.greenAccent.withOpacity(0.8), boxShadow: [BoxShadow(color: Colors.greenAccent.withOpacity(0.6), blurRadius: 15, spreadRadius: 3)]), child: const Icon(Icons.rocket_launch, color: Colors.white, size: 20)))]));}}
class EnhancedNeonTextField extends StatefulWidget {final TextEditingController controller; final String hintText; final IconData icon; final bool isPassword; const EnhancedNeonTextField({Key? key, required this.controller, required this.hintText, required this.icon, this.isPassword = false}) : super(key: key); @override _EnhancedNeonTextFieldState createState() => _EnhancedNeonTextFieldState();}
class _EnhancedNeonTextFieldState extends State<EnhancedNeonTextField> {bool _isFocused = false; bool _obscureText = true; @override Widget build(BuildContext context) {return MouseRegion(cursor: SystemMouseCursors.text, child: Focus(onFocusChange: (focused) => setState(() => _isFocused = focused), child: AnimatedContainer(duration: const Duration(milliseconds: 300), decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: _isFocused ? [Colors.white.withOpacity(0.15), Colors.white.withOpacity(0.05)] : [Colors.white.withOpacity(0.08), Colors.white.withOpacity(0.02)]), border: Border.all(color: _isFocused ? Colors.greenAccent.withOpacity(0.8) : Colors.white.withOpacity(0.1), width: _isFocused ? 2 : 1), boxShadow: _isFocused ? [BoxShadow(color: Colors.greenAccent.withOpacity(0.4), blurRadius: 20, spreadRadius: 2)] : [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 10, spreadRadius: 1)]), child: TextField(controller: widget.controller, obscureText: widget.isPassword && _obscureText, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500), keyboardType: widget.hintText.contains('Email') ? TextInputType.emailAddress : widget.isPassword ? TextInputType.text : TextInputType.name, decoration: InputDecoration(hintText: widget.hintText, hintStyle: TextStyle(color: Colors.grey[500], fontWeight: FontWeight.w400), prefixIcon: Icon(widget.icon, color: _isFocused ? Colors.greenAccent : Colors.grey[500], size: 20), suffixIcon: widget.isPassword ? IconButton(icon: Icon(_obscureText ? Icons.visibility : Icons.visibility_off, color: _isFocused ? Colors.greenAccent : Colors.grey[500], size: 20), onPressed: () => setState(() => _obscureText = !_obscureText)) : null, border: InputBorder.none, contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18))))));}}
class EnhancedNeonButton extends StatefulWidget {final String text; final VoidCallback onPressed; const EnhancedNeonButton({Key? key, required this.text, required this.onPressed}) : super(key: key); @override _EnhancedNeonButtonState createState() => _EnhancedNeonButtonState();}
class _EnhancedNeonButtonState extends State<EnhancedNeonButton> {bool _isPressed = false; bool _isHovered = false; @override Widget build(BuildContext context) {return MouseRegion(onEnter: (_) => setState(() => _isHovered = true), onExit: (_) => setState(() => _isHovered = false), cursor: SystemMouseCursors.click, child: GestureDetector(onTapDown: (_) => setState(() => _isPressed = true), onTapUp: (_) => setState(() => _isPressed = false), onTapCancel: () => setState(() => _isPressed = false), onTap: widget.onPressed, child: AnimatedContainer(duration: const Duration(milliseconds: 200), height: 56, decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), gradient: LinearGradient(colors: _isPressed ? [Colors.greenAccent.withOpacity(0.7), Colors.lightGreenAccent.withOpacity(0.7)] : _isHovered ? [Colors.greenAccent, Colors.lightGreenAccent] : [Colors.greenAccent.withOpacity(0.9), Colors.lightGreenAccent.withOpacity(0.9)], begin: Alignment.topLeft, end: Alignment.bottomRight), boxShadow: _isPressed ? [BoxShadow(color: Colors.greenAccent.withOpacity(0.3), blurRadius: 10, spreadRadius: 2)] : _isHovered ? [BoxShadow(color: Colors.greenAccent.withOpacity(0.6), blurRadius: 25, spreadRadius: 5), BoxShadow(color: Colors.greenAccent.withOpacity(0.3), blurRadius: 50, spreadRadius: 10)] : [BoxShadow(color: Colors.greenAccent.withOpacity(0.4), blurRadius: 20, spreadRadius: 3)]), child: Stack(children: [if (_isHovered && !_isPressed) Positioned.fill(child: Container(decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), gradient: LinearGradient(colors: [Colors.white.withOpacity(0.2), Colors.transparent, Colors.white.withOpacity(0.1)], stops: const [0.0, 0.5, 1.0], transform: GradientRotation(pi * 2 * DateTime.now().millisecond / 1000))))), Center(child: Text(widget.text, style: TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: 1.2, shadows: [Shadow(color: Colors.white.withOpacity(0.5), blurRadius: 8)])))]))));}}
class EnhancedAnimatedBackground extends StatelessWidget {final AnimationController controller; const EnhancedAnimatedBackground({Key? key, required this.controller}) : super(key: key); @override Widget build(BuildContext context) {return AnimatedBuilder(animation: controller, builder: (context, child) {return Container(decoration: BoxDecoration(gradient: LinearGradient(colors: const [Color(0xFF0A0A0A), Color(0xFF0D1B0A), Color(0xFF152415), Color(0xFF0A0A0A)], stops: const [0.0, 0.3, 0.7, 1.0], begin: Alignment.topLeft, end: Alignment.bottomRight, transform: GradientRotation(controller.value * pi * 2))), child: CustomPaint(painter: EnhancedBackgroundPainter(controller.value)));});}}
class EnhancedBackgroundPainter extends CustomPainter {final double animationValue; EnhancedBackgroundPainter(this.animationValue); @override void paint(Canvas canvas, Size size) {final paint = Paint()..color = Colors.greenAccent.withOpacity(0.1)..style = PaintingStyle.stroke..strokeWidth = 1.0; final gridSize = 60.0; for (double x = 0; x < size.width; x += gridSize) {final path = Path()..moveTo(x, 0)..lineTo(x, size.height); canvas.drawPath(path, paint..color = Colors.greenAccent.withOpacity(0.05 + sin(animationValue * pi + x * 0.01) * 0.03));} for (double y = 0; y < size.height; y += gridSize) {final path = Path()..moveTo(0, y)..lineTo(size.width, y); canvas.drawPath(path, paint..color = Colors.greenAccent.withOpacity(0.05 + cos(animationValue * pi + y * 0.01) * 0.03));} final shapePaint = Paint()..color = Colors.greenAccent.withOpacity(0.15)..style = PaintingStyle.fill; for (int i = 0; i < 5; i++) {final radius = 80 + sin(animationValue * 2 * pi + i) * 20; final x = size.width * (0.1 + cos(animationValue * pi + i) * 0.8); final y = size.height * (0.2 + sin(animationValue * 2 * pi + i) * 0.6); canvas.drawCircle(Offset(x, y), radius, shapePaint..color = Colors.greenAccent.withOpacity(0.08));} final particlePaint = Paint()..color = Colors.greenAccent.withOpacity(0.4)..style = PaintingStyle.fill; for (int i = 0; i < 20; i++) {final progress = (animationValue + i * 0.05) % 1.0; final x = size.width * progress; final y = size.height * (0.3 + sin(progress * 4 * pi + i) * 0.4); final radius = 2 + sin(progress * 8 * pi + i) * 1.5; for (int j = 0; j < 3; j++) {final trailProgress = (progress - j * 0.1).clamp(0.0, 1.0); final trailX = size.width * trailProgress; final trailY = size.height * (0.3 + sin(trailProgress * 4 * pi + i) * 0.4); canvas.drawCircle(Offset(trailX, trailY), radius * (1 - j * 0.3), particlePaint..color = Colors.greenAccent.withOpacity(0.2 * (1 - j * 0.3)));} canvas.drawCircle(Offset(x, y), radius, particlePaint);}} @override bool shouldRepaint(covariant CustomPainter oldDelegate) => true;}
