import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tailored_app/bloc/auth_event.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_state.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  final _formKey = GlobalKey<FormState>();
  bool _isStaffChecked = false;
  bool _staffLimitReached = false; // disable checkbox if staff already exists

  @override
  void initState() {
    super.initState();
    _controller =
    AnimationController(vsync: this, duration: const Duration(seconds: 3))
      ..repeat(reverse: true);
    _animation = Tween<double>(begin: 0, end: 40).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _checkStaffLimit();
  }

  Future<void> _checkStaffLimit() async {
    final supabase = Supabase.instance.client;
    final staffList = await supabase
        .from('profiles')
        .select('id')
        .eq('role', 'staff');

    if (staffList.isNotEmpty) {
      setState(() {
        _staffLimitReached = true;
      });
    }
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
          _animatedCircle(Colors.blueAccent, Alignment.topLeft),
          _animatedCircle(Colors.pinkAccent, Alignment.bottomRight),
          _animatedCircle(Colors.greenAccent, Alignment.center),

          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 100, sigmaY: 100),
            child: Container(color: Colors.white.withOpacity(0.2)),
          ),

          Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      "Login to Tailor Shop",
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      "Continue with Gmail ID",
                      style: TextStyle(fontSize: 16, color: Colors.black54),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),

                    // Staff checkbox
                    Row(
                      children: [
                        Checkbox(
                          value: _isStaffChecked,
                          onChanged: _staffLimitReached
                              ? null // disable if staff already exists
                              : (val) {
                            setState(() => _isStaffChecked = val ?? false);
                          },
                        ),
                        Text(
                          _staffLimitReached
                              ? "Staff slot already taken"
                              : "Mark this account as staff",
                          style: TextStyle(
                            color: _staffLimitReached
                                ? Colors.redAccent
                                : Colors.black87,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),
                    BlocConsumer<AuthBloc, AuthState>(
                      listener: (context, state) async {
                        if (state is Authenticated) {
                          final supabase = Supabase.instance.client;

                          try {
                            // If staffMember flag is true, update role in profiles
                            if (state.staffMember) {
                              await supabase.from('profiles').update({
                                'role': 'staff',
                              }).eq('user_id', state.userId);
                            }

                            // Fetch role from profiles table
                            final profile = await supabase
                                .from('profiles')
                                .select('role')
                                .eq('user_id', state.userId) // safer to use id instead of email
                                .maybeSingle();

                            final role = profile?['role'] as String?;
                            if (role == 'staff' || role == 'owner') {
                              Navigator.of(context).pushReplacementNamed("/dashboard_screen");
                            } else {
                              Navigator.of(context).pushReplacementNamed("/home_screen");
                            }
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text("Error: $e")),
                            );
                          }
                        } else if (state is AuthError) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(state.message)),
                          );
                        }
                      },
                      builder: (context, state) {
                        if (state is AuthLoading) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        return ElevatedButton(
                          onPressed: () {
                            // Dispatch event with staffMember flag from checkbox
                            context.read<AuthBloc>().add(GoogleSignInEvent(staffMember: _isStaffChecked));
                          },
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text("Sign in with Google"),
                        );
                      },
                    )

                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
