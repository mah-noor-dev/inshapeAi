import 'package:flutter/material.dart';
import 'dart:math'; // Add this import for sin and pi
import 'login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> with SingleTickerProviderStateMixin {
  final PageController _controller = PageController();
  int _currentPage = 0;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  final List<Map<String, dynamic>> _pages = [
    {
      'title': 'AI-Powered Fitness Coach',
      'desc': 'Experience personalized workout plans designed by advanced AI tailored specifically for your goals and fitness level.',
      'icon': Icons.psychology_rounded,
      'color': Colors.blueAccent,
      'gradient': [Color(0xFF667EEA), Color(0xFF764BA2)],
    },
    {
      'title': 'Smart Progress Tracking',
      'desc': 'Monitor your journey with real-time analytics, detailed insights, and intelligent progress predictions.',
      'icon': Icons.analytics_rounded,
      'color': Colors.greenAccent,
      'gradient': [Color(0xFF4CA1AF), Color(0xFF2C3E50)],
    },

    {
      'title': 'Transform Your Lifestyle',
      'desc': 'Join millions achieving their fitness dreams with science-backed training and motivational support.',
      'icon': Icons.self_improvement_rounded,
      'color': Colors.orangeAccent,
      'gradient': [Color(0xFFFF6B6B), Color(0xFF556270)],
    },
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 800),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onPageChanged(int page) {
    setState(() {
      _currentPage = page;
      _animationController.reset();
      _animationController.forward();
    });
  }

  Widget _buildBackground() {
    return AnimatedContainer(
      duration: Duration(milliseconds: 1000),
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.topRight,
          radius: 1.5,
          colors: [
            Color(0xFF0A1F0A),
            Color(0xFF0A0A0A),
            Colors.black,
          ],
        ),
      ),
      child: CustomPaint(
        painter: _BackgroundPainter(_currentPage),
      ),
    );
  }

  Widget _buildPageContent(Map<String, dynamic> page) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Opacity(
            opacity: _fadeAnimation.value,
            child: child,
          ),
        );
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Animated Icon Container
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: page['gradient'] as List<Color>,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: (page['gradient'] as List<Color>)[0].withOpacity(0.4),
                  blurRadius: 30,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Icon(
              page['icon'] as IconData,
              color: Colors.white,
              size: 50,
            ),
          ),
          SizedBox(height: 60),

          // Title with gradient text
          ShaderMask(
            shaderCallback: (bounds) => LinearGradient(
              colors: page['gradient'] as List<Color>,
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ).createShader(bounds),
            child: Text(
              page['title'] as String,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 1.2,
              ),
            ),
          ),
          SizedBox(height: 30),

          // Description
          Text(
            page['desc'] as String,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey[400],
              fontSize: 16,
              height: 1.6,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIndicator(int index) {
    final isActive = index == _currentPage;
    final page = _pages[index];

    return AnimatedContainer(
      duration: Duration(milliseconds: 400),
      margin: EdgeInsets.symmetric(horizontal: 6),
      height: 8,
      width: isActive ? 40 : 8,
      decoration: BoxDecoration(
        gradient: isActive
            ? LinearGradient(
          colors: page['gradient'] as List<Color>,
        )
            : null,
        color: isActive ? null : Colors.grey.withOpacity(0.4),
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }

  Widget _buildSkipButton() {
    return TextButton(
      onPressed: () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => LoginScreen()),
        );
      },
      style: TextButton.styleFrom(
        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      ),
      child: Text(
        'Skip',
        style: TextStyle(
          color: Colors.grey[400],
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildNextButton() {
    final isLastPage = _currentPage == _pages.length - 1;
    final page = _pages[_currentPage];

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: page['gradient'] as List<Color>,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: (page['gradient'] as List<Color>)[0].withOpacity(0.4),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: () {
          if (isLastPage) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => LoginScreen()),
            );
          } else {
            _controller.nextPage(
              duration: Duration(milliseconds: 800),
              curve: Curves.easeInOut,
            );
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isLastPage ? 'Get Started' : 'Next',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.1,
              ),
            ),
            if (!isLastPage) ...[
              SizedBox(width: 8),
              Icon(Icons.arrow_forward_rounded, size: 20, color: Colors.white),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          _buildBackground(),
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: _pages.length,
                    onPageChanged: _onPageChanged,
                    physics: BouncingScrollPhysics(),
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: EdgeInsets.symmetric(horizontal: 40),
                        child: _buildPageContent(_pages[index]),
                      );
                    },
                  ),
                ),

                // Indicators
                Container(
                  margin: EdgeInsets.only(bottom: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_pages.length, _buildIndicator),
                  ),
                ),

                // Buttons
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 30, vertical: 30),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildSkipButton(),
                      _buildNextButton(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BackgroundPainter extends CustomPainter {
  final int currentPage;

  _BackgroundPainter(this.currentPage);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.greenAccent.withOpacity(0.03)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    // Dynamic grid based on current page
    final gridSize = 60.0 + currentPage * 10;

    for (double x = 0; x < size.width; x += gridSize) {
      final path = Path();
      path.moveTo(x, 0);
      path.lineTo(x, size.height);
      canvas.drawPath(
        path,
        paint..color = Colors.greenAccent.withOpacity(0.02),
      );
    }

    for (double y = 0; y < size.height; y += gridSize) {
      final path = Path();
      path.moveTo(0, y);
      path.lineTo(size.width, y);
      canvas.drawPath(
        path,
        paint..color = Colors.greenAccent.withOpacity(0.02),
      );
    }

    // Floating elements based on current page
    final elementPaint = Paint()
      ..style = PaintingStyle.fill;

    for (int i = 0; i < 12; i++) {
      final progress = (i * 0.0833 + currentPage * 0.333) % 1.0;
      final x = size.width * progress;
      final y = size.height * (0.1 + sin(progress * pi * 4 + i) * 0.1);

      final colors = [
        [Color(0xFF667EEA), Color(0xFF764BA2)],
        [Color(0xFF4CA1AF), Color(0xFF2C3E50)],
        [Color(0xFFFF6B6B), Color(0xFF556270)],
      ];

      final gradient = LinearGradient(
        colors: colors[currentPage],
      );

      elementPaint.shader = gradient.createShader(
        Rect.fromCircle(center: Offset(x, y), radius: 4),
      );

      canvas.drawCircle(
        Offset(x, y),
        3 + sin(progress * pi * 8 + i) * 2,
        elementPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}