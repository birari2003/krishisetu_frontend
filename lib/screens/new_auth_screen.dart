import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/auth_services.dart';
import '../services/google_auth_service.dart';
import '../widgets/google_sign_in_button.dart';
import 'home_screen.dart';
import 'admin_dashboard.dart';

class NewAuthScreen extends StatefulWidget {
  final String selectedLanguage;

  const NewAuthScreen({Key? key, this.selectedLanguage = 'en'}) : super(key: key);

  @override
  _NewAuthScreenState createState() => _NewAuthScreenState();
}

class _NewAuthScreenState extends State<NewAuthScreen> with SingleTickerProviderStateMixin {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final AuthService _authService = AuthService();
  final GoogleAuthService _googleAuthService = GoogleAuthService();

  bool _isLogin = true;
  bool _isLoading = false;
  bool _isGoogleLoading = false;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  // Translation strings
  Map<String, Map<String, String>> translations = {
    'en': {
      'title': 'Welcome Farmer',
      'subtitle': 'Your farming companion',
      'login': 'Login',
      'signup': 'Sign Up',
      'name': 'Name',
      'phone': 'Phone Number',
      'password': 'Password',
      'loginButton': 'Login',
      'signupButton': 'Sign Up',
      'switchToSignup': "Don't have an account? Sign Up",
      'switchToLogin': 'Already have an account? Login',
      'enterName': 'Enter your name',
      'enterPhone': 'Enter phone number',
      'enterPassword': 'Enter password',
      'requiredField': 'This field is required',
      'phoneLength': 'Phone number must be 10 digits',
      'passwordLength': 'Password must be at least 6 characters',
    },
    'hi': {
      'title': 'स्वागत किसान',
      'subtitle': 'आपका खेती का साथी',
      'login': 'लॉगिन',
      'signup': 'साइन अप',
      'name': 'नाम',
      'phone': 'फोन नंबर',
      'password': 'पासवर्ड',
      'loginButton': 'लॉगिन करें',
      'signupButton': 'साइन अप करें',
      'switchToSignup': 'खाता नहीं है? साइन अप करें',
      'switchToLogin': 'पहले से खाता है? लॉगिन करें',
      'enterName': 'अपना नाम दर्ज करें',
      'enterPhone': 'फोन नंबर दर्ज करें',
      'enterPassword': 'पासवर्ड दर्ज करें',
      'requiredField': 'यह फ़ील्ड आवश्यक है',
      'phoneLength': 'फोन नंबर 10 अंकों का होना चाहिए',
      'passwordLength': 'पासवर्ड कम से कम 6 अक्षरों का होना चाहिए',
    },
  };

  String getText(String key) {
    final languageMap = translations[widget.selectedLanguage];
    if (languageMap == null) {
      return translations['en']?[key] ?? key;
    }
    return languageMap[key] ?? key;
  }

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _animationController.forward();
  }

  void _toggleMode() {
    setState(() {
      _isLogin = !_isLogin;
      _formKey.currentState?.reset();
    });
  }

  // Handle Google Sign In
  Future<void> _handleGoogleSignIn() async {
    if (mounted) {
      setState(() {
        _isGoogleLoading = true;
      });
    }

    try {
      final result = await _googleAuthService.signInWithGoogle();
      
      if (result['success'] == true) {
        _navigateAfterAuth();
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? 'Google sign in failed'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error during Google sign in: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isGoogleLoading = false;
        });
      }
    }
  }

  void _navigateAfterAuth() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => HomeScreen(selectedLanguage: widget.selectedLanguage),
      ),
    );
  }

  Future<void> _navigateBasedOnRole(String userId) async {
    try {
      // Fetch user data to get the role
      final userData = await _authService.getUserById(userId);
      if (userData != null && userData['role'] != null) {
        final role = userData['role'].toString().toLowerCase();
        
        // Save role to shared preferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('userRole', role);
        
        if (mounted) {
          if (role == 'admin') {
            print('🛠️ Role is admin, navigating to Admin Dashboard...');
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (context) => const AdminDashboard()),
              (route) => false,
            );
          } else {
            print('🏠 Role is farmer, navigating to Home Screen...');
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (context) => HomeScreen(selectedLanguage: widget.selectedLanguage),
              ),
              (route) => false,
            );
          }
        }
      } else {
        // If role not found, default to home screen
        print('⚠️ Role not found, defaulting to Home Screen');
        _navigateAfterAuth();
      }
    } catch (e) {
      print('Error during role-based navigation: $e');
      _navigateAfterAuth();
    }
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (mounted) {
      setState(() {
        _isLoading = true;
      });
    }

    try {
      Map<String, dynamic> result;

      if (_isLogin) {
        result = await _authService.login(
          phone: _phoneController.text.trim(),
          password: _passwordController.text.trim(),
        );

        if (mounted) {
          if (result['success'] == true) {
            final userData = result['user'];
            final token = result['token'];

            if (userData != null && userData['id'] != null && token != null) {
              await _authService.saveLoginData(userData['id'].toString(), token);
              
              // Save role to shared preferences
              final role = userData['role']?.toString().toLowerCase() ?? 'farmer';
              final prefs = await SharedPreferences.getInstance();
              await prefs.setString('userRole', role);
              
              // Navigate based on role from login response
              if (mounted) {
                if (role == 'admin') {
                  print('🛠️ Role is admin, navigating to Admin Dashboard...');
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (context) => const AdminDashboard()),
                    (route) => false,
                  );
                } else {
                  print('🏠 Role is farmer, navigating to Home Screen...');
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(
                      builder: (context) => HomeScreen(selectedLanguage: widget.selectedLanguage),
                    ),
                    (route) => false,
                  );
                }
              }
              return; // Add return to prevent showing error message
            }
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(result['message'] ?? 'Authentication failed'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      } else {
        result = await _authService.signup(
          name: _nameController.text.trim(),
          phone: _phoneController.text.trim(),
          password: _passwordController.text.trim(),
          role: 'farmer', // Default role for new signups
        );

        if (result['success'] == true) {
          final userData = result['user'];
          final token = result['token'];

          if (userData != null && userData['id'] != null && token != null) {
            await _authService.saveLoginData(userData['id'].toString(), token);
            // Navigate based on user role
            await _navigateBasedOnRole(userData['id'].toString());
            return; // Add return to prevent showing error message
          }
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? 'Authentication failed'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 40),
                  Text(
                    getText('title'),
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    getText('subtitle'),
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 40),
                  
                  // Name Field (only for signup)
                  if (!_isLogin) ...[
                    TextFormField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: getText('name'),
                        hintText: getText('enterName'),
                        prefixIcon: const Icon(Icons.person_outline),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return getText('requiredField');
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                  ],
                  
                  // Phone Field
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: getText('phone'),
                      hintText: getText('enterPhone'),
                      prefixIcon: const Icon(Icons.phone_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return getText('requiredField');
                      }
                      if (value.length != 10) {
                        return getText('phoneLength');
                      }
                      return null;
                    },
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Password Field
                  TextFormField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: getText('password'),
                      hintText: getText('enterPassword'),
                      prefixIcon: const Icon(Icons.lock_outline),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return getText('requiredField');
                      }
                      if (value.length < 6) {
                        return getText('passwordLength');
                      }
                      return null;
                    },
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Login/Signup Button
                  ElevatedButton(
                    onPressed: _isLoading ? null : _handleSubmit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            _isLogin ? getText('loginButton') : getText('signupButton'),
                            style: const TextStyle(fontSize: 16, color: Colors.white),
                          ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Divider with "or" text
                  Row(
                    children: [
                      const Expanded(child: Divider()),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(
                          'OR',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const Expanded(child: Divider()),
                    ],
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Google Sign In Button
                  GoogleSignInButton(
                    onPressed: _isGoogleLoading ? null : _handleGoogleSignIn,
                    isLoading: _isGoogleLoading,
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Toggle between login and signup
                  TextButton(
                    onPressed: _toggleMode,
                    child: Text(
                      _isLogin ? getText('switchToSignup') : getText('switchToLogin'),
                      style: const TextStyle(
                        color: Colors.blue,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _animationController.dispose();
    super.dispose();
  }
}
