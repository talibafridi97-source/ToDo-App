import 'package:flutter/material.dart';
import 'package:toodoo_app/Splash_Screen3/Splash_Screen3.dart';

class SplashScreen2 extends StatelessWidget {
  const SplashScreen2({super.key});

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

            // ✅ Center Image (Jo tune download ki hogi)
            Image.asset(
              "images/clipboard_Pic.png", // Apni image ka sahi naam likho
              height: 300,
            ),

            const SizedBox(height: 50),

            // ✅ Text Content
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                "Plan your tasks to do, that way you'll stay organized and you won't skip any",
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
                      _buildIndicator(true), // Active
                      const SizedBox(width: 5),
                      _buildIndicator(false),
                      const SizedBox(width: 5),
                      _buildIndicator(false),
                    ],
                  ),

                  // ✅ Next Arrow Button
                  GestureDetector(
                    onTap: () {
                      // Yahan se Splash Screen 3 par jao
                      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => SplashScreen3()),);
                      print("Next Screen");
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