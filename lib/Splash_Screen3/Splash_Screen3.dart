import 'package:flutter/material.dart';
import 'package:toodoo_app/Splash_Screen4/Splash_Screen4.dart';
// Agli screen ko import kar lena (Splash 4 ya Login)
// import 'package:toodoo_app/Splash_Screen4.dart';

class SplashScreen3 extends StatelessWidget {
  const SplashScreen3({super.key});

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

            // ✅ Center Image (Calendar/Schedule waali)
            Image.asset(
              "images/calendar_Pic.png", // Apni image ka sahi naam check kar lena
              height: 300,
            ),

            const SizedBox(height: 50),

            // ✅ Text Content (Schedule waala text)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                "Make a full schedule for the whole week and stay organized and productive all days",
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
                      _buildIndicator(true),  // ✅ Doosra ACTIVE (Beech waala)
                      const SizedBox(width: 5),
                      _buildIndicator(false), // Teesra inactive
                    ],
                  ),

                  // ✅ Next Arrow Button
                  GestureDetector(
                    onTap: () {
                      // Yahan se Splash Screen 4 par jao
                      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => SplashScreen4(),));

                      print("Moving to Splash Screen 4");
                      // Navigator.push(context, MaterialPageRoute(builder: (context) => const SplashScreen4()));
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