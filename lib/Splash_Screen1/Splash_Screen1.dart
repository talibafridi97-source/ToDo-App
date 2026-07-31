import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'dart:async';
import 'package:toodoo_app/Task_List_Screen/Tast_List_Screen.dart';
import '../Splash_Screen2/Splash_Screen2.dart';

class SplashScreen1 extends StatefulWidget {
  const SplashScreen1({super.key});

  @override
  State<SplashScreen1> createState() => _SplashScreen1State();
}

class _SplashScreen1State extends State<SplashScreen1> {
  @override
  void initState() {
    super.initState();
    _navigateToNext();
  }

  void _navigateToNext() {
    // ✅ Professional way: Check Auth state after a short delay
    Timer(const Duration(seconds: 2), () {
      if (mounted) {
        User? user = FirebaseAuth.instance.currentUser;
        
        if (user != null) {
          // User already logged in, go to Home Screen
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const TaskListScreen()),
          );
        } else {
          // No user, show Onboarding
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const SplashScreen2()),
          );
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.indigo,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset("images/icon.png", width: 150, height: 150),
            const SizedBox(height: 40),
            const Text(
              "DO IT",
              style: TextStyle(
                fontSize: 24,
                color: Colors.white,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 100),
            const CircularProgressIndicator(color: Colors.white70),
            const SizedBox(height: 20),
            const Text("V 1.0.0", style: TextStyle(color: Colors.white70)),
          ],
        ),
      ),
    );
  }
}
