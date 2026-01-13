import 'package:flutter/material.dart';
import 'dart:async';

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 2), () {
      Navigator.pushReplacementNamed(context, '/login');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 🔹 Background Image (Full Screen)
          Positioned.fill(
            child: Image.asset(
              'assets/bg.png',
              fit: BoxFit.cover, // covers whole screen like Figma
            ),
          ),

          // 🔹 Centered Logo
          Center(
            child: Image.asset(
              'assets/logo.png',
              width: 140, // adjust according to Figma
            ),
          ),
        ],
      ),
    );
  }
}
