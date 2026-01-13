import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'HomeScreen.dart';
import 'LoginScreen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  // Check the login status and navigate accordingly
  Future<void> _checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final bool? loggedIn = prefs.getBool('loggedIn');

    // Delay to show the splash screen for a short period
    await Future.delayed(const Duration(seconds: 2));

    if (loggedIn == true) {
      // Navigate to HomeScreen if logged in
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    } else {
      // Navigate to LoginScreen if not logged in
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // Optional: set a background color
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            // Logo image
            Image.asset(
              'assets/Logo.png', // Path to your Logo.png
              height: 150, // Adjust the size as needed
              width: 150,
              fit: BoxFit.contain,
            ),
            const SizedBox(
              height: 30,
            ), // Add space between the logo and the loader
            // Circular loading indicator
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
