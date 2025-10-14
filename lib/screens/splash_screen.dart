// import 'package:flutter/material.dart';
// import 'dart:async';
// import 'language_selection_screen.dart';

// class SplashScreen extends StatefulWidget {
//   @override
//   _SplashScreenState createState() => _SplashScreenState();
// }

// class _SplashScreenState extends State<SplashScreen>
//     with TickerProviderStateMixin {
//   late AnimationController _fadeController;
//   late AnimationController _scaleController;
//   late Animation<double> _fadeAnimation;
//   late Animation<double> _scaleAnimation;

//   @override
//   void initState() {
//     super.initState();
    
//     _fadeController = AnimationController(
//       duration: Duration(seconds: 2),
//       vsync: this,
//     );
    
//     _scaleController = AnimationController(
//       duration: Duration(milliseconds: 1500),
//       vsync: this,
//     );

//     _fadeAnimation = Tween<double>(
//       begin: 0.0,
//       end: 1.0,
//     ).animate(CurvedAnimation(
//       parent: _fadeController,
//       curve: Curves.easeIn,
//     ));

//     _scaleAnimation = Tween<double>(
//       begin: 0.5,
//       end: 1.0,
//     ).animate(CurvedAnimation(
//       parent: _scaleController,
//       curve: Curves.elasticOut,
//     ));

//     _startAnimations();
//     _navigateToLanguageSelection();
//   }

//   void _startAnimations() {
//     _fadeController.forward();
//     _scaleController.forward();
//   }

//   void _navigateToLanguageSelection() {
//     Timer(Duration(seconds: 3), () {
//       Navigator.pushReplacement(
//         context,
//         PageRouteBuilder(
//           pageBuilder: (context, animation, secondaryAnimation) =>
//               LanguageSelectionScreen(),
//           transitionsBuilder: (context, animation, secondaryAnimation, child) {
//             return FadeTransition(opacity: animation, child: child);
//           },
//           transitionDuration: Duration(milliseconds: 800),
//         ),
//       );
//     });
//   }

//   @override
//   void dispose() {
//     _fadeController.dispose();
//     _scaleController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Container(
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//             colors: [
//               Colors.green.shade700,
//               Colors.green.shade400,
//               Colors.lightGreen.shade300,
//             ],
//           ),
//         ),
//         child: Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               AnimatedBuilder(
//                 animation: _scaleController,
//                 builder: (context, child) {
//                   return Transform.scale(
//                     scale: _scaleAnimation.value,
//                     child: Container(
//                       width: 150,
//                       height: 150,
//                       decoration: BoxDecoration(
//                         shape: BoxShape.circle,
//                         color: Colors.white,
//                         boxShadow: [
//                           BoxShadow(
//                             color: Colors.black26,
//                             blurRadius: 20,
//                             offset: Offset(0, 10),
//                           ),
//                         ],
//                       ),
//                       child: Icon(
//                         Icons.agriculture,
//                         size: 80,
//                         color: Colors.green.shade700,
//                       ),
//                     ),
//                   );
//                 },
//               ),
//               SizedBox(height: 30),
//               FadeTransition(
//                 opacity: _fadeAnimation,
//                 child: Text(
//                   'Farmer Helper',
//                   style: TextStyle(
//                     fontSize: 32,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.white,
//                     shadows: [
//                       Shadow(
//                         offset: Offset(2, 2),
//                         blurRadius: 4,
//                         color: Colors.black26,
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               SizedBox(height: 10),
//               FadeTransition(
//                 opacity: _fadeAnimation,
//                 child: Text(
//                   'Empowering Farmers with Knowledge',
//                   style: TextStyle(
//                     fontSize: 16,
//                     color: Colors.white70,
//                     fontStyle: FontStyle.italic,
//                   ),
//                 ),
//               ),
//               SizedBox(height: 50),
//               FadeTransition(
//                 opacity: _fadeAnimation,
//                 child: CircularProgressIndicator(
//                   valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//                   strokeWidth: 3,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }




import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
// import 'package:lucide_icons/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:krishisetu/extensions/string_extension.dart';
import 'package:krishisetu/screens/auth_screen.dart';
import 'package:krishisetu/screens/home_screen.dart';
import 'package:krishisetu/screens/admin_dashboard.dart';
import 'package:krishisetu/services/auth_services.dart';
import 'package:krishisetu/screens/admin_dashboard.dart' as admin;
import 'package:krishisetu/screens/language_selection_screen.dart';

// Data model for a slide
class SplashScreenSlide {
  final int id;
  final String image;
  final String title;
  final String subtitle;

  const SplashScreenSlide({
    required this.id,
    required this.image,
    required this.title,
    required this.subtitle,
  });
}

// Static data for the slides
const List<SplashScreenSlide> slides = [
  SplashScreenSlide(
    id: 1,
    image: 'assets/1.jpg',
    title: 'Smart Farming',
    subtitle: 'Technology meets Agriculture',
  ),
  SplashScreenSlide(
    id: 2,
    image: 'assets/5.png',
    title: 'Grow Together',
    subtitle: 'Connecting farmers with opportunities',
  ),
  SplashScreenSlide(
    id: 3,
    image: 'assets/3.png',
    title: 'Modern Solutions',
    subtitle: 'Bridging traditional farming with innovation',
  ),
  SplashScreenSlide(
    id: 4,
    image: 'assets/7.jpeg',
    title: 'KrishiSetu',
    subtitle: 'Your farming companion',
  ),
];

class SplashScreen extends StatefulWidget {
  final VoidCallback onGetStarted;

  const SplashScreen({super.key, required this.onGetStarted});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  int _currentSlide = 0;
  bool _showContent = false;
  Timer? _autoPlayTimer;
  Timer? _manualInterventionTimer;
  
  // A PageController can be used if a swipe gesture is preferred.
  // For this implementation, we use an AnimatedSwitcher for smoother cross-fades.
  // final PageController _pageController = PageController();

  final AuthService _authService = AuthService();
  
  // Store the user role and loading state
  String? _userRole;
  bool _isLoading = false;
  bool _showGetStarted = false;
  
  @override
  void initState() {
    super.initState();
    // Start auto-play
    _startAutoPlay();
    // Show content after a short delay
    Timer(500.ms, () {
      if (mounted) {
        setState(() => _showContent = true);
      }
    });
    
    // Check authentication status and navigate accordingly
    _checkAuthStatus();
  }
  
  Future<void> _checkAuthStatus() async {
    try {
      final isLoggedIn = await _authService.isSessionValid();
      if (isLoggedIn) {
        final userId = await _authService.getCurrentUserId();
        if (userId != null) {
          final prefs = await SharedPreferences.getInstance();
          
          // Get user data from SharedPreferences
          final userDataString = prefs.getString('userData');
          _userRole = 'farmer'; // Default role
          
          if (userDataString != null) {
            try {
              final userData = jsonDecode(userDataString);
              _userRole = userData['role']?.toString().toLowerCase() ?? 'farmer';
              print('Found user role in userData: $_userRole');
            } catch (e) {
              print('Error parsing userData: $e');
            }
          }
          
          // Fallback to old role storage if not found in userData
          if (_userRole == 'farmer') {
            _userRole = prefs.getString('userRole') ?? 'farmer';
            print('Using fallback userRole: $_userRole');
          }
          
          // Debug: Print all keys and values from SharedPreferences
          print('=== SharedPreferences Debug ===');
          final allKeys = prefs.getKeys();
          for (var key in allKeys) {
            print('$key: ${prefs.get(key)}');
          }
          print('Final determined role: $_userRole');
          print('==============================');
          
          // Instead of auto-navigating, show the Get Started button
          if (mounted) {
            setState(() {
              _showGetStarted = true;
              _isLoading = false;
            });
          }
        } else {
          // No user ID found, show get started to go to login
          if (mounted) {
            setState(() {
              _showGetStarted = true;
              _isLoading = false;
            });
          }
        }
      } else {
        // Not logged in, show get started to go to login
        if (mounted) {
          setState(() {
            _showGetStarted = true;
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      print('Error checking auth status: $e');
      // In case of error, still show get started button
      if (mounted) {
        setState(() {
          _showGetStarted = true;
          _isLoading = false;
        });
      }
    }
  }
  
  void _handleGetStarted() {
    if (_isLoading) return;
    
    setState(() {
      _isLoading = true;
    });
    
    if (_userRole == 'admin') {
      print('✅ User tapped Get Started - Navigating to Admin Dashboard');
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => admin.AdminDashboard()),
      );
    } else if (_userRole != null) {
      print('🌾 User tapped Get Started - Navigating to Farmer Home Screen');
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => HomeScreen(selectedLanguage: 'en'),
        ),
      );
    } else {
      print('🔐 User tapped Get Started - Navigating to Login');
      _navigateToLogin();
    }
  }

  void _navigateToLogin() {
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => LanguageSelectionScreen()),
      );
    }
  }

  void _startAutoPlay() {
    _autoPlayTimer?.cancel();
    _autoPlayTimer = Timer.periodic(3.seconds, (timer) {
      _nextSlide();
    });
  }

  void _stopAutoPlay() {
    _autoPlayTimer?.cancel();
    _manualInterventionTimer?.cancel();
    // Resume auto-play after 5 seconds of manual interaction
    _manualInterventionTimer = Timer(5.seconds, () {
      _startAutoPlay();
    });
  }

  void _nextSlide() {
    if (mounted) {
      setState(() => _currentSlide = (_currentSlide + 1) % slides.length);
    }
  }

  void _prevSlide() {
    if (mounted) {
      setState(() => _currentSlide = (_currentSlide - 1 + slides.length) % slides.length);
      _stopAutoPlay();
    }
  }

  void _goToSlide(int index) {
    if (mounted) {
      setState(() => _currentSlide = index);
      _stopAutoPlay();
    }
  }

  @override
  void dispose() {
    _autoPlayTimer?.cancel();
    _manualInterventionTimer?.cancel();
    // _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          // 1. Image Carousel Background
          _buildBackgroundImage(),
          
          // 2. Floating Elements
          _buildFloatingElements(),
          
          // 3. Navigation Arrows
          // _buildNavigationArrows(),

          // 4. Content Overlay
          _buildContentOverlay(),
          
          // 5. Dots Indicator
          // _buildDotsIndicator(),

          _buildGetStartedButton(onPressed: _handleGetStarted),

          // 7. Progress Bar
          _buildProgressBar(screenSize),
        ],
      ),
    );
  }

  Widget _buildBackgroundImage() {
    return Stack(
      children: [
        // Background image with fade and scale animation
        AnimatedSwitcher(
          duration: 800.ms,
          transitionBuilder: (child, animation) {
            return FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                scale: Tween<double>(begin: 1.1, end: 1.0).animate(animation),
                child: child,
              ),
            );
          },
          child: Container(
            key: ValueKey<int>(_currentSlide),
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage(slides[_currentSlide].image),
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
        // Gradient overlay
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color.fromARGB(153, 0, 0, 0),
                Color.fromARGB(51, 0, 0, 0),
                Colors.transparent
              ],
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
            ),
          ),
        ),
      ],
    );
  }
  
  Widget _buildFloatingElements() {
    return Stack(
      children: [
        Positioned(
          top: 80,
          left: 32,
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.3),
              shape: BoxShape.circle,
            ),
          ).animate(onPlay: (c) => c.repeat()).moveY(
            begin: 0, end: -15, duration: 4.seconds, curve: Curves.easeInOut
          ).then().moveY(
            begin: -15, end: 0, duration: 4.seconds, curve: Curves.easeInOut
          ).rotate(duration: 4.seconds).fade(
            begin: 0.6, end: 0.8, duration: 4.seconds
          ).then().fade(begin: 0.8, end: 0.6, duration: 4.seconds),
        ),
        Positioned(
          top: 160,
          right: 48,
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.25),
              shape: BoxShape.circle,
            ),
          ).animate(onPlay: (c) => c.repeat(), delay: 1.seconds).moveY(
            begin: 0, end: 20, duration: 5.seconds, curve: Curves.easeInOut
          ).then().moveY(
            begin: 20, end: 0, duration: 5.seconds, curve: Curves.easeInOut
          ).rotate(end: -0.1, duration: 5.seconds).fade(
            begin: 0.5, end: 0.7, duration: 5.seconds
          ).then().fade(begin: 0.7, end: 0.5, duration: 5.seconds),
        ),
         Positioned(
          bottom: 160,
          left: 64,
          child: Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
          ).animate(onPlay: (c) => c.repeat(), delay: 2.seconds).moveY(
            begin: 0, end: -10, duration: 6.seconds, curve: Curves.easeInOut
          ).then().moveY(
            begin: -10, end: 0, duration: 6.seconds, curve: Curves.easeInOut
          ).rotate(end: 0.05, duration: 6.seconds).fade(
            begin: 0.4, end: 0.6, duration: 6.seconds
          ).then().fade(begin: 0.6, end: 0.4, duration: 6.seconds),
        ),
      ],
    );
  }

  Widget _buildNavigationArrows() {
    return Align(
      alignment: Alignment.center,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildArrowButton(LucideIcons.chevronLeft, _prevSlide),
            _buildArrowButton(LucideIcons.chevronRight, _nextSlide),
          ],
        ),
      ),
    );
  }

  Widget _buildArrowButton(IconData icon, VoidCallback onPressed) {
    return Material(
      color: Colors.white.withOpacity(0.2),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: Container(
          padding: const EdgeInsets.all(8.0),
          child: Icon(icon, color: Colors.white, size: 24),
        ),
      ),
    );
  }
  
  Widget _buildContentOverlay() {
    return Stack(
      children: [
        // Logo fixed at the top center
        Positioned(
          top: 60,
          left: 0,
          right: 0,
          child: AnimatedOpacity(
            opacity: _showContent ? 1.0 : 0.0,
            duration: 800.ms,
            curve: Curves.easeOut,
            child: Center(
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: const LinearGradient(colors: [
                    Colors.greenAccent,
                    Colors.green
                  ]),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 20,
                      offset: Offset(0, 10),
                    )
                  ],
                ),
                child: const Icon(LucideIcons.sprout, color: Colors.white, size: 64),
              ),
            ),
          ),
        ),
        // Main content centered in the remaining space
        Positioned.fill(
          top: 200, // Adjust this value based on your logo size and desired spacing
          child: AnimatedOpacity(
            opacity: _showContent ? 1.0 : 0.0,
            duration: 800.ms,
            curve: Curves.easeOut,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Dynamic Tagline
                AnimatedSwitcher(
                  duration: 500.ms,
                  transitionBuilder: (child, animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.5),
                          end: Offset.zero
                        ).animate(animation),
                        child: child,
                      ),
                    );
                  },
                  child: Column(
                    key: ValueKey<int>(_currentSlide),
                    children: [
                      Text(
                        slides[_currentSlide].title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 24,
                          color: Color.fromARGB(255, 255, 255, 255),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        slides[_currentSlide].subtitle,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.white.withOpacity(0.8),
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                // Main Tagline
                // Text(
                //   "Bridging Farmers with Growth",
                //   textAlign: TextAlign.center,
                //   style: TextStyle(
                //     fontSize: 20,
                //     color: Colors.white.withOpacity(0.9),
                //     fontWeight: FontWeight.w500,
                //   ),
                // ).animate().slideY(
                //   delay: 600.ms, duration: 600.ms, begin: 0.5
                // ).fade(),
              ],
            ),
          ),
        ),
      ],
    ).animate().slideY(begin: 0.1);
  }

  // Widget _buildDotsIndicator() {
  //   return Positioned(
  //     bottom: 128,
  //     left: 0,
  //     right: 0,
  //     child: Row(
  //       mainAxisAlignment: MainAxisAlignment.center,
  //       children: List.generate(slides.length, (index) {
  //         bool isActive = index == _currentSlide;
  //         return GestureDetector(
  //           onTap: () => _goToSlide(index),
  //           child: AnimatedContainer(
  //             duration: 300.ms,
  //             margin: const EdgeInsets.symmetric(horizontal: 4.0),
  //             width: isActive ? 12.0 : 12.0,
  //             height: 12.0,
  //             decoration: BoxDecoration(
  //               shape: BoxShape.circle,
  //               color: isActive ? Colors.white : Colors.white.withOpacity(0.5),
  //               boxShadow: isActive ? [
  //                 const BoxShadow(color: Colors.black26, blurRadius: 4, spreadRadius: 1)
  //               ] : [],
  //             ),
  //           ),
  //         );
  //       }),
  //     ),
  //   );
  // }

  Widget _buildGetStartedButton({required VoidCallback onPressed}) {
    return Positioned(
      bottom: 50,
      left: 0,
      right: 0,
      child: Center(
        child: AnimatedOpacity(
          opacity: _showGetStarted ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 500),
          child: _isLoading 
              ? const CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
                )
              : ElevatedButton(
                  onPressed: onPressed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[700],
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 5,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'GET STARTED',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.arrow_forward,
                        size: 20,
                        color: Colors.white,
                      ),
                    ],
                  ),
                ),
        ).animate(delay: 1.seconds).slideY(
          duration: 600.ms,
          begin: 1.5,
          curve: Curves.easeOut,
        ).fade(),
      ),
    );
  }

  Widget _buildProgressBar(Size screenSize) {
    return Positioned(
      bottom: 0,
      left: 0,
      child: AnimatedContainer(
        duration: 500.ms,
        curve: Curves.easeInOut,
        height: 4,
        width: ((_currentSlide + 1) / slides.length) * screenSize.width,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.greenAccent, Colors.green],
          ),
        ),
      ),
    );
  }
}