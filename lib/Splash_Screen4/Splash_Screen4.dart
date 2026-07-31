import 'package:flutter/material.dart';
import 'package:toodoo_app/Sign_Up_Screen/Sign_Up_Screen.dart';

import '../Login_Screen/Login_Screen.dart'; // Sign Up ya Login page ka path

class SplashScreen4 extends StatelessWidget {
  const SplashScreen4({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF004B93), Color(0xFF002D58)],
          ),
        ),
        child: Column(
          children: [
            const Spacer(),

            // ✅ Center Image (Team/Settings waali)
            Image.asset(
              "images/team_managment.png", // Apni image ka sahi naam check kar lena
              height: 300,
            ),

            const SizedBox(height: 50),

            // ✅ Text Content (Team Task waala text)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                "create a team task, invite people and manage your work together",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),

            const Spacer(),

            // ✅ Bottom Indicators and Arrow Button
            Padding(
              padding: const EdgeInsets.only(bottom: 50, left: 30, right: 30),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Indicators (Dotted lines)
                  Row(
                    children: [
                      _buildIndicator(false), // Pehla inactive
                      const SizedBox(width: 5),
                      _buildIndicator(false), // Doosra inactive
                      const SizedBox(width: 5),
                      _buildIndicator(true),  // ✅ Teesra ACTIVE (Aakhri waala)
                    ],
                  ),

                  // ✅ Next Arrow Button (Ab ye Login/SignUp par le jayega)
                  GestureDetector(
                    onTap: () {
                      // Onboarding khatam, ab Login Screen par bhej do
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => const SignUpScreen()),
                      );
                    },
                    child: Container(
                      height: 60,
                      width: 60,
                      decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(color: Colors.black26, blurRadius: 10)
                          ]
                      ),
                      child: const Icon(Icons.arrow_forward, color: Colors.black, size: 30),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper widget for indicators
  Widget _buildIndicator(bool isActive) {
    return Container(
      height: 5,
      width: isActive ? 25 : 15,
      decoration: BoxDecoration(
        color: isActive ? Colors.white : Colors.white38,
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }
}