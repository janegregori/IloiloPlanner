// IMPORTS
import 'dart:async';
import 'package:flutter/material.dart';
import 'welcome_screen.dart';


// SPLASH SCREEN - Uses StatefulWidget to manage the animation.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}



class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {

  // ANIMATION CONTROLLER - Controls the loading animation.
  late final AnimationController _controller;

  // TIMER - Controls how long the Splash Screen is displayed.
  late final Timer _welcomeTimer;



  // INITIALIZATION - Starts the animation and timer.
  @override
  void initState() {
    super.initState();

    // Repeats the animation every 750 milliseconds in alternating directions.
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 750),
    )..repeat(reverse: true);



    // Displays the Splash Screen for 4 seconds.
    _welcomeTimer = Timer(const Duration(seconds: 4), _openWelcomeScreen);
  }



  // SCREEN NAVIGATION - Automatically opens the Welcome Screen.
  void _openWelcomeScreen() {
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (context) => const WelcomeScreen()),
    );
  }



  @override
  void dispose() {
    _welcomeTimer.cancel();
    _controller.dispose();
    super.dispose();
  }



  

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      // Sets the green background.
      backgroundColor: const Color(0xFF406735),

  
      body: Stack(
        fit: StackFit.expand,
        children: [

          // APPLICATION LOGO 
          Center(
            child: Image.asset(
              'assets/images/logo.png',
              width: 88,
              height: 88,
              fit: BoxFit.contain,
              semanticLabel: 'IloiloPlanner logo',
            ),
          ),



          // LOADING ANIMATION - Displays two animated circles.
          Align(
            alignment: const Alignment(0, 0.45),
            child: Semantics(
              label: 'Loading IloiloPlanner',
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {

                  // Creates a smooth pulsing animation.
                  final pulse = Curves.easeInOut.transform(_controller.value);

                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [

                      // GREEN LOADING CIRCLE - Shrinks and expands.
                      Transform.scale(
                        scale: 1.0 - 0.15 * pulse,
                        child: const _LoadingDot(
                          size: 38,
                          topColor: Color(0xFF489F49),
                          bottomColor: Color(0xFF19451F),
                        ),
                      ),



                      // YELLOW LOADING CIRCLE - Expands and shrinks.
                      Transform.scale(
                        scale: 1.0 + 0.15 * pulse,
                        child: const _LoadingDot(
                          size: 19,
                          topColor: Color(0xFFFFDF56),
                          bottomColor: Color(0xFFB49442),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}


class _LoadingDot extends StatelessWidget {
  const _LoadingDot({
    required this.size,
    required this.topColor,
    required this.bottomColor,
  });



  // CIRCLE PROPERTIES - Stores the size and colors.
  final double size;
  final Color topColor;
  final Color bottomColor;



  // UI: LOADING CIRCLE DESIGN
  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(

        //  CIRCLE SHAPE
        shape: BoxShape.circle,



        // UI: GRADIENT COLOR - Blends the top and bottom colors.
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [topColor, bottomColor],
        ),



        // UI: CIRCLE SHADOW
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 3, offset: Offset(0, 2)),
        ],
      ),
    );
  }
}