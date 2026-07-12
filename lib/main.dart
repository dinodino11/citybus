import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/login_screen.dart';
import 'screens/passenger_home_screen.dart';
import 'screens/driver_screen.dart';
import 'screens/owner_screen.dart';
import 'screens/admin_screen.dart';

// This is the starting point of the entire CityBus app
// When the app opens it checks if someone is already logged in
// If yes it sends them to their screen, if no it shows the login screen

void main() {
  runApp(const CityBusApp());
}

class CityBusApp extends StatelessWidget {
  const CityBusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CityBus',
      debugShowCheckedModeBanner: false, // Removes the debug banner
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1D9E75), // Green theme
        ),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}

// Splash screen checks if user is already logged in
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkLogin();
  }

  // Checks if user is already logged in
  // If yes sends them to correct screen
  // If no shows login screen
  Future<void> _checkLogin() async {
    await Future.delayed(const Duration(seconds: 2)); // Show splash for 2 secs

    final prefs = await SharedPreferences.getInstance();
    final role = prefs.getString('role');

    if (!mounted) return;

    if (role == null) {
      // Not logged in - show login screen
      Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (_) => const LoginScreen()));
    } else if (role == 'passenger') {
      Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (_) => const PassengerHomeScreen()));
    } else if (role == 'driver') {
      Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (_) => const DriverScreen()));
    } else if (role == 'bus_owner') {
      Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (_) => const OwnerScreen()));
    } else if (role == 'admin') {
      Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (_) => const AdminScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1a3a5c),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // App logo
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: const Color(0xFF1D9E75),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(Icons.directions_bus,
                  color: Colors.white, size: 60),
            ),
            const SizedBox(height: 20),
            const Text(
              'CityBus',
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Real-time Bus Tracking · Sri Lanka',
              style: TextStyle(color: Colors.white60, fontSize: 14),
            ),
            const SizedBox(height: 40),
            const CircularProgressIndicator(color: Color(0xFF1D9E75)),
          ],
        ),
      ),
    );
  }
}