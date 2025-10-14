import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'screens/splash_screen.dart';
import 'screens/new_auth_screen.dart';
import 'screens/home_screen.dart';
import 'screens/language_selection_screen.dart';
import 'services/auth_services.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Always start with splash screen
  runApp(const FarmerApp(
    initialRoute: '/splash',
  ));  
}

class FarmerApp extends StatelessWidget {
  final String initialRoute;
  
  const FarmerApp({
    Key? key,
    this.initialRoute = '/splash',
  }) : super(key: key);
  
  Future<Map<String, dynamic>> _loadUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userData = prefs.getString('userData');
      if (userData != null) {
        return jsonDecode(userData) as Map<String, dynamic>;
      }
    } catch (e) {
      print('Error loading user data: $e');
    }
    return {};
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Farmer Helper',
      theme: ThemeData(
        primarySwatch: Colors.green,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),  
      initialRoute: initialRoute,
      routes: {
        '/splash': (context) => SplashScreen(
              onGetStarted: () async {
                final authService = AuthService();
                final hasValidSession = await authService.isSessionValid();
                final prefs = await SharedPreferences.getInstance();
                final userData = prefs.getString('userData');
                
                if (hasValidSession && userData != null) {
                  Navigator.pushReplacementNamed(context, '/home');
                } else {
                  Navigator.pushReplacementNamed(context, '/language');
                }
              },
            ),
        '/language': (context) => const LanguageSelectionScreen(),
        '/auth': (context) => NewAuthScreen(),
        '/home': (context) {
          return FutureBuilder<Map<String, dynamic>>(
            future: _loadUserData(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }
              
              if (snapshot.hasData && snapshot.data != null) {
                return HomeScreen(selectedLanguage: snapshot.data!['language'] ?? 'en');
              }
              
              return const NewAuthScreen();
            },
          );
        },
      },
      debugShowCheckedModeBanner: false,
    );
  }
}