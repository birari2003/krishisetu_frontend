// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:shared_preferences/shared_preferences.dart'; // Import shared_preferences
// import '../services/auth_services.dart';
// import '../services/google_auth_service.dart';
// import '../widgets/google_sign_in_button.dart';
// import 'home_screen.dart';
// import 'admin_dashboard.dart';

// class AuthScreen extends StatefulWidget {
//   final String selectedLanguage;

//   const AuthScreen({Key? key, this.selectedLanguage = 'en'}) : super(key: key);

//   @override
//   _AuthScreenState createState() => _AuthScreenState();
// }

// class _AuthScreenState extends State<AuthScreen> with SingleTickerProviderStateMixin {
//   final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
//   final AuthService _authService = AuthService(); // Instantiate the service

//   bool _isLogin = true;
//   bool _isLoading = false;
//   bool _isGoogleLoading = false;
//   late AnimationController _animationController;
//   late Animation<double> _fadeAnimation;

//   final _nameController = TextEditingController();
//   final _phoneController = TextEditingController();
//   final _passwordController = TextEditingController();
//   final GoogleAuthService _googleAuthService = GoogleAuthService();

//   // Default role is set to 'farmer' in the backend
  
//   // MODIFIED: Standardized language codes to match LanguageSelectionScreen
//   Map<String, Map<String, String>> translations = {
//     'en-US': {
//       'title': 'Welcome Farmer',
//       'subtitle': 'Your farming companion',
//       'login': 'Login',
//       'signup': 'Sign Up',
//       'name': 'Name',
//       'phone': 'Phone Number',
//       'password': 'Password',
//       'loginButton': 'Login',
//       'signupButton': 'Sign Up',
//       'switchToSignup': 'Don\'t have an account? Sign Up',
//       'switchToLogin': 'Already have an account? Login',
//       'enterName': 'Enter your name',
//       'enterPhone': 'Enter phone number',
//       'enterPassword': 'Enter password',
//       'requiredField': 'This field is required',
//       'phoneLength': 'Phone number must be 10 digits',
//       'passwordLength': 'Password must be at least 6 characters',
//     },
//     'hi-IN': {
//       'title': 'स्वागत किसान',
//       'subtitle': 'आपका खेती का साथी',
//       'login': 'लॉगिन',
//       'signup': 'साइन अप',
//       'name': 'नाम',
//       'phone': 'फोन नंबर',
//       'password': 'पासवर्ड',
//       'loginButton': 'लॉगिन करें',
//       'signupButton': 'साइन अप करें',
//       'switchToSignup': 'खाता नहीं है? साइन अप करें',
//       'switchToLogin': 'पहले से खाता है? लॉगिन करें',
//       'enterName': 'अपना नाम दर्ज करें',
//       'enterPhone': 'फोन नंबर दर्ज करें',
//       'enterPassword': 'पासवर्ड दर्ज करें',
//       'requiredField': 'यह फ़ील्ड आवश्यक है',
//       'phoneLength': 'फोन नंबर 10 अंकों का होना चाहिए',
//       'passwordLength': 'पासवर्ड कम से कम 6 अक्षरों का होना चाहिए',
//     },
//     'mr-IN': {
//       'title': 'स्वागत शेतकरी',
//       'subtitle': 'तुमचा शेती साथीदार',
//       'login': 'लॉगिन',
//       'signup': 'साइन अप',
//       'name': 'नाव',
//       'phone': 'फोन नंबर',
//       'password': 'पासवर्ड',
//       'loginButton': 'लॉगिन करा',
//       'signupButton': 'साइन अप करा',
//       'switchToSignup': 'खाते नाही? साइन अप करा',
//       'switchToLogin': 'आधीपासून खाते आहे? लॉगिन करा',
//       'enterName': 'तुमचे नाव टाका',
//       'enterPhone': 'फोन नंबर टाका',
//       'enterPassword': 'पासवर्ड टाका',
//       'requiredField': 'हे फील्ड आवश्यक आहे',
//       'phoneLength': 'फोन नंबर 10 अंकी असणे आवश्यक आहे',
//       'passwordLength': 'पासवर्ड किमान 6 वर्णांचा असावा',
//     },
//   };

//   String getText(String key) {
//     final languageMap = translations[widget.selectedLanguage];
//     if (languageMap == null) {
//       // Fallback to English if selected language is not found
//       return translations['en-US']?[key] ?? key;
//     }
//     return languageMap[key] ?? key;
//   }

//   @override
//   void initState() {
//     super.initState();
//     _animationController = AnimationController(
//       duration: const Duration(milliseconds: 600),
//       vsync: this,
//     );
    
//     _fadeAnimation = Tween<double>(
//       begin: 0.0,
//       end: 1.0,
//     ).animate(CurvedAnimation(
//       parent: _animationController,
//       curve: Curves.easeInOut,
//     ));

//     _animationController.forward();
//   }

//   void _toggleMode() {
//     setState(() {
//       _isLogin = !_isLogin;
//       _formKey.currentState?.reset();
//     });
//   }

//   // Handle Google Sign In
//   Future<void> _handleGoogleSignIn() async {
//     if (mounted) {
//       setState(() {
//         _isGoogleLoading = true;
//       });
//     }

//     try {
//       final result = await _googleAuthService.signInWithGoogle();
      
//       if (result['success'] == true) {
//         // Navigate to home screen or dashboard based on user role
//         _navigateAfterAuth();
//       } else {
//         // Show error message
//         if (mounted) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(
//               content: Text(result['message'] ?? 'Google sign in failed'),
//               backgroundColor: Colors.red,
//             ),
//           );
//         }
//       }
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Error during Google sign in: $e'),
//             backgroundColor: Colors.red,
//           ),
//         );
//       }
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isGoogleLoading = false;
//         });
//       }
//     }
//   }

//   // Navigate to appropriate screen after successful authentication
//   void _navigateAfterAuth() {
//     // Check user role and navigate accordingly
//     // For now, just navigate to home screen
//     Navigator.of(context).pushReplacement(
//       MaterialPageRoute(
//         builder: (context) => const HomeScreen(),
//       ),
//     );
//   }

//   void _authenticate() async {
//     // Validate form first
//     if (!_formKey.currentState!.validate()) {
//       return;
//     }

//     // Set loading state
//     if (mounted) {
//       setState(() {
//         _isLoading = true;
//       });
//     }

//     try {
//       Map<String, dynamic> result;

//       if (_isLogin) {
//         // Perform Login
//         result = await _authService.login(
//           phone: _phoneController.text.trim(),
//           password: _passwordController.text.trim(),
//         );

//         if (mounted) {
//           print('🔑 Login result: $result'); // Debug log
          
//           if (result['success'] == true) {
//             print('✅ Login successful, processing response...');
            
//             // Save session data using the AuthService method
//             final userData = result['user'];
//             final token = result['token'];

//             if (userData != null && userData['id'] != null && token != null) {
//               try {
//                 // Save user data to SharedPreferences
//                 final prefs = await SharedPreferences.getInstance();
//                 await prefs.setString('userData', jsonEncode(userData));
                
//                 // Save session data using AuthService
//                 await _authService.saveLoginData(userData['id'].toString(), token);
                
//                 print('✅ Login data saved successfully');
//               } catch (e) {
//                 print('❌ Error saving login data: $e');
//                 if (mounted) {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     const SnackBar(
//                       content: Text('Error saving login data. Please try again.'),
//                       backgroundColor: Colors.red,
//                     ),
//                   );
//                   setState(() => _isLoading = false);
//                 }
//                 return;
//               }
//             } else {
//               // Handle case where expected data is missing from login response
//               if (mounted) {
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   const SnackBar(
//                     content: Text('Login error: Incomplete data received.'),
//                     backgroundColor: Colors.red,
//                   ),
//                 );
//                 setState(() => _isLoading = false);
//               }
//               return;
//             }  
//             if (mounted) {
//               setState(() => _isLoading = false);
              
//               // Use a post-frame callback to ensure the context is still valid
//               WidgetsBinding.instance.addPostFrameCallback((_) {
//                 if (mounted) {
//                   final role = userData?['role'] ?? 'farmer';
//               if (role == 'admin') {
//                     print('🛠️ Navigating to Admin Dashboard...');
//                     Navigator.of(context).pushAndRemoveUntil(
//                       MaterialPageRoute(builder: (context) => const AdminDashboard()),
//                       (route) => false,
//                     );
//                   } else {
//                     print('🏠 Navigating to Home Screen...');
//                     Navigator.of(context).pushAndRemoveUntil(
//                       MaterialPageRoute(
//                         builder: (context) => HomeScreen(selectedLanguage: widget.selectedLanguage),
//                       ),
//                       (route) => false,
//                     );
//                   }
//                 }
//               });
//             }
//           } else {
//             print('❌ Login failed: ${result['message']}');
//             if (mounted) {
//               ScaffoldMessenger.of(context).showSnackBar(
//                 SnackBar(
//                   content: Text(result['message'] ?? 'Login failed. Please check your credentials.'),
//                   backgroundColor: Colors.red,
//                 ),
//               );
//               setState(() => _isLoading = false);
//             }
//           }
//         }
//       } else {
//         // Perform Signup
//         result = await _authService.signup(
//           name: _nameController.text.trim(),
//           phone: _phoneController.text.trim(),
//           password: _passwordController.text.trim(),
//           role: 'farmer', // Default role set to 'farmer'
//         );

//         if (mounted && result['success'] == true) {
//           // Clear form and switch to login after successful signup
//           _formKey.currentState?.reset();
//           _toggleMode();
          
//           // Show success message
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(
//               content: Text(result['message'] ?? 'Registration successful!'),
//               backgroundColor: Colors.green,
//             ),
//           );
//           return; // Skip the error message below
//         }
//       }

//       // Show error message if not successful and not login
//       if (mounted && result['success'] == false && !_isLogin) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text(result['message'] ?? 'An error occurred. Please try again.'),
//             backgroundColor: Colors.red,
//           ),
//         );
//       }
//     } catch (e) {
//       print('Authentication error: $e');
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('An unexpected error occurred. Please try again.'),
//             backgroundColor: Colors.red,
//           ),
//         );
//       }
//     } finally {
//       // Always ensure loading is false when done
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//         });
//       }
//     }
//   }

//   Widget _buildTextField(String labelText, String hintText, TextEditingController controller, {
//     bool obscureText = false,
//     TextInputType? keyboardType,
//     required String? Function(String?) validator,
//     required IconData icon,
//   }) {
//     return Container(
//       margin: const EdgeInsets.symmetric(vertical: 10),
//       child: TextFormField(
//         controller: controller,
//         obscureText: obscureText,
//         keyboardType: keyboardType,
//         style: const TextStyle(fontSize: 16),
//         validator: validator,
//         decoration: InputDecoration(
//           labelText: labelText,
//           hintText: hintText,
//           labelStyle: TextStyle(color: Colors.green.shade700),
//           hintStyle: TextStyle(color: Colors.grey.shade500),
//           filled: true,
//           fillColor: Colors.white,
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(15),
//             borderSide: BorderSide.none,
//           ),
//           focusedBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(15),
//             borderSide: BorderSide(color: Colors.green.shade600, width: 2),
//           ),
//           prefixIcon: Icon(icon, color: Colors.green.shade600),
//           contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
//         ),
//       ),
//     );
//   }

//   Widget _buildPhoneField() {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 16.0),
//       child: TextFormField(
//         controller: _phoneController,
//         keyboardType: TextInputType.phone,
//         style: const TextStyle(fontSize: 15),
//         inputFormatters: [
//           FilteringTextInputFormatter.digitsOnly,
//           LengthLimitingTextInputFormatter(10),
//         ],
//         decoration: InputDecoration(
//           labelText: getText('phone'),
//           hintText: getText('enterPhone'),
//           prefixIcon: Icon(Icons.phone_android_rounded, color: Colors.grey[600]),
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12.0),
//             borderSide: BorderSide(color: Colors.grey[300]!),
//           ),
//           enabledBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12.0),
//             borderSide: BorderSide(color: Colors.grey[300]!),
//           ),
//           focusedBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12.0),
//             borderSide: BorderSide(
//               color: Theme.of(context).primaryColor,
//               width: 2.0,
//             ),
//           ),
//           filled: true,
//           fillColor: Colors.grey[50],
//           contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
//         ),
//         validator: (value) {
//           if (value == null || value.isEmpty) {
//             return getText('requiredField');
//           }
//           if (value.length != 10) {
//             return getText('phoneLength');
//           }
//           return null;
//         },
//       ),
//     );
//   }

//   List<Widget> _buildNameField() {
//     return [
//       Container(
//         margin: const EdgeInsets.only(bottom: 16.0),
//         child: TextFormField(
//           controller: _nameController,
//           style: const TextStyle(fontSize: 15),
//           decoration: InputDecoration(
//             labelText: getText('name'),
//             hintText: getText('enterName'),
//             prefixIcon: Icon(Icons.person_outline, color: Colors.grey[600]),
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12.0),
//               borderSide: BorderSide(color: Colors.grey[300]!),
//             ),
//             enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12.0),
//               borderSide: BorderSide(color: Colors.grey[300]!),
//             ),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12.0),
//               borderSide: BorderSide(
//                 color: Theme.of(context).primaryColor,
//                 width: 2.0,
//               ),
//             ),
//             filled: true,
//             fillColor: Colors.grey[50],
//             contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
//           ),
//           validator: (value) {
//             if (value == null || value.isEmpty) {
//               return getText('requiredField');
//             }
//             return null;
//           },
//         ),
//       ),
//     ];
//   }

//   Widget _buildPasswordField() {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 16.0),
//       child: TextFormField(
//         controller: _passwordController,
//         obscureText: true,
//         style: const TextStyle(fontSize: 15),
//         decoration: InputDecoration(
//           labelText: getText('password'),
//           hintText: getText('enterPassword'),
//           prefixIcon: Icon(Icons.lock_outline, color: Colors.grey[600]),
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12.0),
//             borderSide: BorderSide(color: Colors.grey[300]!),
//           ),
//           enabledBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12.0),
//             borderSide: BorderSide(color: Colors.grey[300]!),
//           ),
//           focusedBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12.0),
//             borderSide: BorderSide(
//               color: Theme.of(context).primaryColor,
//               width: 2.0,
//             ),
//           ),
//           filled: true,
//           fillColor: Colors.grey[50],
//           contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
//         ),
//         validator: (value) {
//           if (value == null || value.isEmpty) {
//             return getText('requiredField');
//           }
//           if (value.length < 6) {
//             return getText('passwordLength');
//           }
//           return null;
//         },
//       ),
//     );
//           ),
//         ),
//         filled: true,
//         fillColor: Colors.grey[50],
//         contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
//       ),
//       validator: (value) {
//         if (value == null || value.isEmpty) {
//           return getText('requiredField');
//         }
//         if (value.length != 10) {
//           return getText('phoneLength');
//         }
//         return null;
//       },
//     ),
//   );
// }

// List<Widget> _buildNameField() {
//   return [
//     Container(
//       margin: const EdgeInsets.only(bottom: 16.0),
//       child: TextFormField(
//         controller: _nameController,
//         style: const TextStyle(fontSize: 15),
//         decoration: InputDecoration(
//           labelText: getText('name'),
//           hintText: getText('enterName'),
//           prefixIcon: Icon(Icons.person_outline, color: Colors.grey[600]),
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12.0),
//             borderSide: BorderSide(color: Colors.grey[300]!),
//           ),
//           enabledBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12.0),
//             borderSide: BorderSide(color: Colors.grey[300]!),
//           ),
//           focusedBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12.0),
//             borderSide: BorderSide(
//               color: Theme.of(context).primaryColor,
//               width: 2.0,
//             ),
//           ),
//           filled: true,
//           fillColor: Colors.grey[50],
//           contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
//         ),
//         validator: (value) {
//           if (value == null || value.isEmpty) {
//             return getText('requiredField');
//           }
//           return null;
//         },
//       ),
//     ),
//   ];
// }

// Widget _buildPasswordField() {
//   return Container(
//     margin: const EdgeInsets.only(bottom: 16.0),
//     child: TextFormField(
//       controller: _passwordController,
//       obscureText: true,
//       style: const TextStyle(fontSize: 15),
//       decoration: InputDecoration(
//         labelText: getText('password'),
//         hintText: getText('enterPassword'),
//         prefixIcon: Icon(Icons.lock_outline, color: Colors.grey[600]),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12.0),
//           borderSide: BorderSide(color: Colors.grey[300]!),
//         ),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12.0),
//           borderSide: BorderSide(color: Colors.grey[300]!),
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12.0),
//           borderSide: BorderSide(
//             color: Theme.of(context).primaryColor,
//             width: 2.0,
//           ),
//         ),
//         filled: true,
//         fillColor: Colors.grey[50],
//         contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
//       ),
//       validator: (value) {
//         if (value == null || value.isEmpty) {
//           return getText('requiredField');
//         }
//         if (value.length < 6) {
//           return getText('passwordLength');
//         }
//         return null;
//       },
//     ),
//   );
// }

// Widget _buildAuthButton() {
//   return SizedBox(
//     width: double.infinity,
//     height: 56.0,
//     child: Column(
//       children: [
//         ElevatedButton(
//           onPressed: _isLoading ? null : _submitForm,
//           style: ElevatedButton.styleFrom(
//             backgroundColor: Colors.green[700],
//             foregroundColor: Colors.white,
//             padding: const EdgeInsets.symmetric(vertical: 16),
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(8),
//             ),
//           ),
//           child: _isLoading
//               ? const SizedBox(
//                   height: 20,
//                   width: 20,
//                   child: CircularProgressIndicator(
//                     strokeWidth: 2,
//                     valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
    
//     return Scaffold(
//       backgroundColor: Colors.white,
//       body: AnnotatedRegion<SystemUiOverlayStyle>(
//         value: SystemUiOverlayStyle.dark.copyWith(
//           statusBarColor: Colors.transparent,
//         ),
//         child: Theme(
//           data: Theme.of(context).copyWith(
//             primaryColor: Colors.green,
//             colorScheme: Theme.of(context).colorScheme.copyWith(
//                   primary: Colors.green,
//                   secondary: Colors.green,
//                 ),
//             elevatedButtonTheme: ElevatedButtonThemeData(
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.green,
//               ),
//             ),
//           ),
//           child: SafeArea(
//             child: SingleChildScrollView(
//               physics: const BouncingScrollPhysics(),
//               child: Container(
//                 height: size.height - MediaQuery.of(context).padding.top,
//                 padding: const EdgeInsets.symmetric(horizontal: 24.0),
//                 child: Form(
//                   key: _formKey,
//                   child: Column(
//                     children: [
//                       // Header Section
//                       Padding(
//                         padding: const EdgeInsets.only(top: 40.0, bottom: 20.0),
//                         child: FadeTransition(
//                           opacity: _fadeAnimation,
//                           child: Column(
//                             children: [
//                               Container(
//                                 padding: const EdgeInsets.all(16),
//                                 decoration: BoxDecoration(
//                                   color: Colors.green.shade100,
//                                   shape: BoxShape.circle,
//                                 ),
//                                 child: Icon(
//                                   Icons.agriculture_rounded,
//                                   size: 50,
//                                   color: Colors.green.shade800,
//                                 ),
//                               ),
//                               const SizedBox(height: 20),
//                               Text(
//                                 getText('title'),
//                                 style: const TextStyle(
//                                   fontSize: 28.0,
//                                   fontWeight: FontWeight.bold,
//                                   color: Colors.black87,
//                                 ),
//                               ),
//                               const SizedBox(height: 8.0),
//                               Text(
//                                 getText('subtitle'),
//                                 style: TextStyle(
//                                   fontSize: 15.0,
//                                   color: Colors.grey[600],
//                                   fontWeight: FontWeight.w500,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
                      
//                       // Form Fields
//                       Expanded(
//                         child: SingleChildScrollView(
//                           physics: const BouncingScrollPhysics(),
//                           child: Column(
//                             children: [
//                               if (!_isLogin) ..._buildNameField(),
//                               _buildPhoneField(),
//                               _buildPasswordField(),
//                               const SizedBox(height: 16.0),
//                               _buildAuthButton(),
//                               const SizedBox(height: 16.0),
//                               _buildModeSwitch(),
//                             ],
//                           ),
//                         ),
//                       ),
                      
//                       // Footer
//                       Padding(
//                         padding: const EdgeInsets.only(bottom: 24.0, top: 16.0),
//                         child: Text(
//                           '© ${DateTime.now().year} Krishisetu. All rights reserved.',
//                           style: TextStyle(
//                             color: Colors.grey[500],
//                             fontSize: 12,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }