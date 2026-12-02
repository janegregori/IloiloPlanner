import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'splash_screen.dart';
import 'planner_screen.dart';
import 'profile_screen.dart';
import 'search_screen.dart';



// APPLICATION ENTRY POINT - Starts the application.
void main() {
  runApp(const MyApp());
}

// ROOT WIDGET - Manages the application theme and navigation.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // APPLICATION THEME COLOR
  static const _green = Color(0xFF406735);



  // ROUTE MANAGEMENT - SCREEN NAVIGATION

  // Determines which screen to open based on the requested route.
  Route<void> _onGenerateRoute(RouteSettings settings) {
    final Widget screen;

    switch (settings.name) {

      case '/splash':
        screen = const SplashScreen();
        break;

      case '/search':
        screen = const SearchScreen();
        break;

      case '/planner':
        screen = const PlannerScreen();
        break;

      case '/profile':
        screen = const ProfileScreen();
        break;

      case '/home':
        screen = const HomeScreen();
        break;

      default:
        screen = const SplashScreen();
        break;
    }



    // SCREEN TRANSITION - for switching screens instantly without transition animation
    return PageRouteBuilder<void>(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => screen,
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
    );
  }


  @override
  Widget build(BuildContext context) {
    return MaterialApp(

      title: 'IloiloPlanner',
      debugShowCheckedModeBanner: false,


      // APPLICATION THEME 
      theme: ThemeData(

        // PRIMARY AND SECONDARY COLORS
        colorScheme: ColorScheme.fromSeed(
          seedColor: _green,
        ).copyWith(primary: _green, secondary: _green),
        primaryColor: _green,



        //LOADING INDICATOR COLOR
        progressIndicatorTheme: const ProgressIndicatorThemeData(
          color: _green,
        ),



        // TEXT SELECTION AND CURSOR COLORS
        textSelectionTheme: const TextSelectionThemeData(
          cursorColor: _green,
          selectionColor: Color(0x66406735),
          selectionHandleColor: _green,
        ),



        // TEXT COLOR
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(foregroundColor: _green),
        ),



        // POPUP MENU 
        popupMenuTheme: const PopupMenuThemeData(
          color: Colors.white,
          surfaceTintColor: Colors.transparent,
          textStyle: TextStyle(color: _green),
        ),
      ),



      // INITIAL ROUTE - Sets Splash as the first screen.
      initialRoute: '/splash',


      // ROUTE HANDLER - Handles screen navigation requests.
      onGenerateRoute: _onGenerateRoute,


      onGenerateInitialRoutes:
          (initialRoute) => [
            _onGenerateRoute(RouteSettings(name: initialRoute)),
          ],
    );
  }
}