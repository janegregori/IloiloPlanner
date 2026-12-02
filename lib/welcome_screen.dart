// IMPORTS
import 'dart:async';

import 'package:flutter/material.dart';

import 'home_screen.dart';
import 'local_auth.dart';
import 'login_screen.dart';


// WELCOME SCREEN - Uses StatefulWidget to manage the timer.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}



class _WelcomeScreenState extends State<WelcomeScreen> {

  // STATE MANAGEMENT - Stores the welcome screen timer.
  late final Timer _welcomeTimer;



  // INITIALIZATION - Displays the welcome screen for 2 seconds.
  @override
  void initState() {
    super.initState();
    _welcomeTimer = Timer(const Duration(seconds: 2), _openNextScreen);
  }



  // SESSION CHECK - Checks if the user is already logged in.
  Future<void> _openNextScreen() async {
    bool isLoggedIn;

    try {
      isLoggedIn = await LocalAuth.hasActiveSession();
    } catch (error) {

      // ERROR HANDLING - Requires login if the session cannot be read.
      debugPrint('Could not restore session: ${error.runtimeType}');
      isLoggedIn = false;
    }



    // SCREEN NAVIGATION - Determines which screen to open.
    // True: Opens the Home Screen.
    // False: Opens the Login Screen.
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder:
            (context) => isLoggedIn ? const HomeScreen() : const LoginScreen(),
      ),
    );
  }



  // RESOURCE MANAGEMENT - Cancels the timer when the screen is removed.
  @override
  void dispose() {
    _welcomeTimer.cancel();
    super.dispose();
  }



  // ==========================================================
  // USER INTERFACE - WELCOME SCREEN
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      // UI: SCREEN BACKGROUND - Sets the green background.
      backgroundColor: const Color(0xFF406735),

      // UI: SCREEN LAYOUT
      body: Stack(
        fit: StackFit.expand,
        children: [

          // UI: APPLICATION LOGO - Displays the logo at the center.
          Center(
            child: Image.asset(
              'assets/images/logo.png',
              width: 96,
              height: 96,
              fit: BoxFit.contain,
              semanticLabel: 'IloiloPlanner logo',
            ),
          ),



          // UI: APPLICATION TAGLINE - Displays the text below the logo.
          const Center(
            child: Padding(
              padding: EdgeInsets.only(top: 160),
              child: Text(
                'Discover, Plan, Visit Iloilo.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}