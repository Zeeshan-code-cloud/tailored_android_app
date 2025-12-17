import 'dart:ui';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with SingleTickerProviderStateMixin{

  late AnimationController _controller;
  late Animation<double> _animation;
  final supabase = Supabase.instance.client;
  @override
  void initState() {
    super.initState();
    _controller =
    AnimationController(vsync: this, duration: const Duration(seconds: 3))
      ..repeat(reverse: true);
    _animation = Tween<double>(begin: 0, end: 40).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
   updateUserId();
  }
  Future<void> updateUserId() async {
    await supabase.from("profiles").update({
      "user_id" : supabase.auth.currentUser?.id  });
    print(supabase.auth.currentUser?.id);
  }
  Widget _animatedCircle(Color color, Alignment alignment) {
    return Align(
      alignment: alignment,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (_, __) =>
            Container(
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
        children: [
          // Background animated shapes
          _animatedCircle(Colors.blueAccent, Alignment.topLeft),
          _animatedCircle(Colors.pinkAccent, Alignment.bottomRight),
          _animatedCircle(Colors.greenAccent, Alignment.center),

          // Frosted blur overlay
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 100, sigmaY: 100),
            child: Container(color: Colors.white.withOpacity(0.2)),
          ),

          Center(
            child: Container(
              width: MediaQuery.of(context).size.width * 0.9,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 8,
                    offset: const Offset(2, 2),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Tailor Shop Dashboard",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Catalog Management
                  ElevatedButton.icon(
                    icon: const Icon(Icons.shopping_bag),
                    label: const Text("Manage Catalog"),
                    onPressed: () {
                      Navigator.pushNamed(context, '/catalog_management');
                    },
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Orders Overview
                  ElevatedButton.icon(
                    icon: const Icon(Icons.receipt_long),
                    label: const Text("View Orders"),
                    onPressed: () {
                      Navigator.pushNamed(context, '/orders_overview');
                    },
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Appointment Scheduling
                  ElevatedButton.icon(
                    icon: const Icon(Icons.calendar_today),
                    label: const Text("Appointments"),
                    onPressed: () {
                      Navigator.pushNamed(context, '/appointments');
                    },
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Analytics
                  ElevatedButton.icon(
                    icon: const Icon(Icons.bar_chart),
                    label: const Text("Analytics"),
                    onPressed: () {
                      Navigator.pushNamed(context, '/analytics');
                    },
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
