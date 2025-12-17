import 'dart:ui';
import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller =
    AnimationController(vsync: this, duration: const Duration(seconds: 3))
      ..repeat(reverse: true);
    _animation = Tween<double>(begin: 0, end: 40).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    Future.delayed(const Duration(seconds: 4), () {
      Navigator.pushReplacementNamed(context, '/onboarding_screen');
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _animatedCircle(Color color, Alignment alignment) {
    return Align(
      alignment: alignment,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (_, __) => Container(
          width: 220 + _animation.value,
          height: 220 + _animation.value,
          decoration: BoxDecoration(
            color: color.withOpacity(0.4),
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background animated containers
          _animatedCircle(Colors.blueAccent, Alignment.topLeft),
          _animatedCircle(Colors.pinkAccent, Alignment.bottomRight),
          _animatedCircle(Colors.greenAccent, Alignment.center),

          // Frosted glass overlay
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 100, sigmaY: 100),
            child: Container(color: Colors.white.withOpacity(0.2)),
          ),

          // Foreground text
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Text(
                  "Welcome to Tailor Shop",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: 16),
                Text("• Perfect Fit Every Time",
                    style: TextStyle(fontSize: 16, color: Colors.black54)),
                Text("• Browse Elegant Catalog",
                    style: TextStyle(fontSize: 16, color: Colors.black54)),
                Text("• Seamless Experience",
                    style: TextStyle(fontSize: 16, color: Colors.black54)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
