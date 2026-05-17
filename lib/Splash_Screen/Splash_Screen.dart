import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(backgroundColor: Colors.indigo,
        body: Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset("images/icon.png"),
              SizedBox(height: 40,),
              Text("DO IT",style: TextStyle(fontSize: 20,color: Colors.white),),
              SizedBox(height: 100,),
              Text("V 1.0.0",style: TextStyle(color: Colors.white),),
            ],
          ),
        ));
  }
}
