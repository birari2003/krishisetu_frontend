import 'dart:async';
import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:krishisetu/screens/new_auth_screen.dart';
import 'auth_screen.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/auth_services.dart';
import '../services/google_auth_service.dart';

class HomeScreen extends StatefulWidget {
  final String selectedLanguage;

  const HomeScreen({Key? key, this.selectedLanguage = 'en'}) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  String _userName = '';
  String _userEmail = '';
  final AuthService _authService = AuthService();
  final GoogleAuthService googleAuthService = GoogleAuthService();
  final syncEmail = GoogleAuthService.syncEmail;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userData = prefs.getString('userData');
      if (userData != null) {
        final user = jsonDecode(userData) as Map<String, dynamic>;
        setState(() {
          _userName = user['name']?.toString().split(' ').first ?? 'User';
          _userEmail = user['email']?.toString() ?? '';
        });
      }
    } catch (e) {
      print('Error loading user data: $e');
    }
  }

  Future<void> _logout() async {
    await _authService.logout();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const NewAuthScreen()),
      );
    }
  }

  Future<void> _syncEmail() async {
    try {
      final success = await GoogleAuthService.syncEmail();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success ? 'Opening browser for email sync...' : 'Failed to open browser'),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );
      }
    } catch (e) {
      print('Error in _syncEmail: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  // Build profile tab with user information
  Widget _buildProfileTab() {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile Header
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    // Profile Picture
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Theme.of(context).primaryColor,
                          width: 2,
                        ),
                      ),
                      child: ClipOval(
                        child: _userImage != null
                            ? Image.file(_userImage!, fit: BoxFit.cover)
                            : const Icon(Icons.person,
                                size: 60, color: Colors.grey),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _userName.isNotEmpty ? _userName : 'User',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (_userEmail.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        _userEmail,
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 16,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _pickImage,
                      icon: const Icon(Icons.camera_alt, size: 18),
                      label: const Text('Change Photo'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 10),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Account Section
            _buildSectionTitle('Account'),
            _buildListTile(
              icon: Icons.person_outline,
              title: 'Personal Information',
              onTap: () {
                // Navigate to personal info screen
              },
            ),
            _buildListTile(
              icon: Icons.lock_outline,
              title: 'Change Password',
              onTap: () {
                // Navigate to change password screen
              },
            ),
            _buildListTile(
              icon: Icons.notifications_none,
              title: 'Notifications',
              trailing: Switch(
                value: _notificationsEnabled,
                onChanged: (value) {
                  setState(() {
                    _notificationsEnabled = value;
                  });
                },
              ),
            ),

            const SizedBox(height: 24),

            // App Settings
            _buildSectionTitle('App Settings'),
            _buildListTile(
              icon: Icons.language,
              title: 'Language',
              subtitle: 'English',
              onTap: () {
                // Show language selection dialog
              },
            ),
            _buildListTile(
              icon: Icons.dark_mode_outlined,
              title: 'Dark Mode',
              trailing: Switch(
                value: _isDarkMode,
                onChanged: (value) {
                  setState(() {
                    _isDarkMode = value;
                    // TODO: Implement theme change
                  });
                },
              ),
            ),

            const SizedBox(height: 24),

            // Help & Support
            _buildSectionTitle('Help & Support'),
            _buildListTile(
              icon: Icons.help_outline,
              title: 'Help Center',
              onTap: () {
                // Navigate to help center
              },
            ),
            _buildListTile(
              icon: Icons.contact_support_outlined,
              title: 'Contact Support',
              onTap: () {
                // Open contact support
              },
            ),

            const SizedBox(height: 32),

            // Email Button
            Center(
              child: ElevatedButton.icon(
                onPressed: _syncEmail,
                icon: const Icon(Icons.sync, size: 18),
                label: const Text('Sync Email'),
                style: ElevatedButton.styleFrom(
                  foregroundColor: const Color.fromARGB(115, 19, 70, 6),
                  backgroundColor: const Color.fromARGB(255, 255, 255, 255),
                  side: const BorderSide(
                      color: Color.fromARGB(115, 19, 70, 6), width: 1),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Logout Button
            Center(
              child: ElevatedButton.icon(
                onPressed: _logout,
                icon: const Icon(Icons.logout, size: 18),
                label: const Text('Logout'),
                style: ElevatedButton.styleFrom(
                  foregroundColor: Colors.red,
                  backgroundColor: Colors.red[50],
                  padding:
                      const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                ),
              ),
            ),

            const SizedBox(height: 16),
            Text(
              'App Version 1.0.0',
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: Colors.grey[700],
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildListTile({
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: Colors.grey[200]!),
      ),
      child: ListTile(
        leading: Icon(icon, color: Colors.grey[700]),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        subtitle: subtitle != null ? Text(subtitle) : null,
        trailing:
            trailing ?? const Icon(Icons.chevron_right, color: Colors.grey),
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
    );
  }

  // Add these class variables
  bool _notificationsEnabled = true;
  bool _isDarkMode = false;
  File? _userImage;

  // Add image picker method
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _userImage = File(pickedFile.path);
      });
      // TODO: Upload image to server
    }
  }

  @override
  Widget build(BuildContext context) {
    // Define the pages for the bottom navigation
    final List<Widget> _pages = <Widget>[
      RegistrationForm(selectedLanguage: widget.selectedLanguage),
      DashboardPage(selectedLanguage: widget.selectedLanguage),
      _buildProfileTab(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text('Krishi Setu'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'logout') {
                _logout();
              }
            },
            itemBuilder: (BuildContext context) {
              return [
                PopupMenuItem(
                  enabled: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _userName.isNotEmpty ? _userName : 'User',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      if (_userEmail.isNotEmpty)
                        Text(
                          _userEmail,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                PopupMenuItem(
                  value: 'profile',
                  child: Row(
                    children: [
                      Icon(Icons.person, size: 20),
                      SizedBox(width: 8),
                      Text('Profile'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'logout',
                  child: Row(
                    children: [
                      Icon(Icons.logout, size: 20, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Logout', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ];
            },
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: CircleAvatar(
                backgroundColor: Colors.green,
                child: Text(
                  _userName.isNotEmpty ? _userName[0].toUpperCase() : 'U',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
      body: IndexedStack(
        // Use IndexedStack to preserve form state when switching tabs
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.app_registration),
            label: 'Register',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.green[800],
        onTap: _onItemTapped,
      ),
    );
  }
}

class RegistrationForm extends StatefulWidget {
  final String selectedLanguage;
  const RegistrationForm({Key? key, required this.selectedLanguage})
      : super(key: key);

  @override
  _RegistrationFormState createState() => _RegistrationFormState();
}

class DashboardPage extends StatefulWidget {
  final String selectedLanguage;

  const DashboardPage({Key? key, required this.selectedLanguage})
      : super(key: key);

  @override
  _DashboardPageState createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage>
    with WidgetsBindingObserver {
  final AuthService _authService = AuthService();
  late final SharedPreferences _prefs;
  Map<String, dynamic>? _farmerInfo;
  bool _isLoading = true;
  late final String selectedLanguage;

  @override
  void initState() {
    super.initState();
    selectedLanguage = widget.selectedLanguage;
    _initPrefs();
    _loadFarmerInfo();
  }

  Future<void> _initPrefs() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // MODIFIED: Added `if (mounted)` checks before every setState call
  Future<void> _loadFarmerInfo() async {
    try {
      print('🔍 Loading farmer info...');
      final prefs = await SharedPreferences.getInstance();

      print('📋 All SharedPreferences keys: ${prefs.getKeys()}');

      final userId = prefs.getString('userId');
      print('👤 User ID from SharedPreferences: $userId');

      final userDataStr = prefs.getString('userData');
      if (userDataStr != null) {
        print('📄 Found user data in SharedPreferences');
        try {
          final userData = jsonDecode(userDataStr);
          print('👤 User data: $userData');
        } catch (e) {
          print('❌ Error parsing user data: $e');
        }
      } else {
        print('ℹ️ No user data found in SharedPreferences');
      }

      if (userId != null) {
        print('🔍 Fetching farmer info for user ID: $userId');
        try {
          final farmer = await _authService.fetchFarmerInfoByUserId(userId);
          print('✅ Received farmer data: $farmer');

          if (mounted) {
            // FIX: Check if widget is still in the tree
            setState(() {
              _farmerInfo = farmer;
              _isLoading = false;
            });
          }
        } catch (e) {
          print('❌ Error fetching farmer info: $e');
          if (mounted) {
            // FIX: Check if widget is still in the tree
            setState(() {
              _isLoading = false;
            });
          }
        }
      } else {
        print('❌ No user ID found in SharedPreferences');
        if (mounted) {
          // FIX: Check if widget is still in the tree
          setState(() {
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      print('Error loading farmer info: $e');
      if (mounted) {
        // FIX: Check if widget is still in the tree
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // Method to check SharedPreferences state
  Future<Map<String, dynamic>> _checkSharedPreferences() async {
    await _initPrefs(); // Ensure prefs is initialized
    return {
      'userId': _prefs.getString('userId'),
      'userData': _prefs.getString('userData'),
      'allKeys': _prefs.getKeys().toList(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final translations = _getTranslations(language: widget.selectedLanguage);

    return Scaffold(
      // appBar: AppBar(
      //   title: Text('Dashboard'),
      //   actions: [
      //     IconButton(
      //       icon: Icon(Icons.refresh),
      //       onPressed: () {
      //         if (!_isLoading) { // Prevent multiple rapid presses
      //           setState(() {
      //             _isLoading = true;
      //             _farmerInfo = null; // Clear old data while refreshing
      //           });
      //           _loadFarmerInfo();
      //         }
      //       },
      //     ),
      //   ],
      // ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _checkSharedPreferences(),
        builder: (context, snapshot) {
          final prefsData = snapshot.data ?? {};

          if (_isLoading) {
            return Center(child: CircularProgressIndicator());
          }

          if (_farmerInfo != null) {
            return _buildFarmerDashboard(translations);
          }

          // Show debug info when no farmer data is available
          return SingleChildScrollView(
            padding: EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  translations['noData'] ?? 'No data available',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 20),
                Text('Debug Information:',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                Text('User ID: ${prefsData['userId'] ?? 'Not found'}'),
                if (prefsData['userData'] != null)
                  Text('User Data: ${prefsData['userData']}'),
                SizedBox(height: 10),
                Text('All SharedPreferences Keys:',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                ...(prefsData['allKeys'] as List<dynamic>? ?? [])
                    .map((key) => Text('- $key: ${_prefs.get(key)}'))
                    .toList(),
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _loadFarmerInfo,
                  child: Text('Retry Loading Data'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildFarmerDashboard(Map<String, String> translations) {
    final status = _farmerInfo?['status']?.toString().toLowerCase() ?? '';

    // Common card style
    final cardDecoration = BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.05),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    );

    if (status == 'pending') {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.pending_actions_rounded,
                      size: 48,
                      color: Colors.orange,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    translations['pendingApproval'] ??
                        'Application Under Review',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'We are currently reviewing your application. You will be notified once it has been processed.',
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.grey[600],
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    } else if (status == 'approved') {
      return RefreshIndicator(
        onRefresh: _loadFarmerInfo,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Status Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.green.shade50, Colors.lightGreen.shade50],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.green.shade100, width: 1),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.green.shade100,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.verified_rounded,
                            color: Colors.green,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                translations['approved']?.toUpperCase() ??
                                    'APPROVED',
                                style: TextStyle(
                                  color: Colors.green.shade800,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  letterSpacing: 1.2,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Your application has been approved!',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.green.shade900,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border:
                            Border.all(color: Colors.green.shade200, width: 1),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.calendar_today,
                              size: 16, color: Colors.green.shade700),
                          const SizedBox(width: 8),
                          Text(
                            'Approved on: ${_formatDate(_farmerInfo?['updated_at']?.toString())}',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.green.shade800,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _buildInfoCard(translations, _farmerInfo!),
            ],
          ),
        ),
      );
    } else if (status == 'rejected') {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.cancel_outlined,
                      size: 48,
                      color: Colors.red,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    translations['rejected']?.toUpperCase() ??
                        'APPLICATION REJECTED',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.red.shade700,
                      letterSpacing: 1.2,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'We regret to inform you that your application has not been approved.',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[800],
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Icon(Icons.info_outline,
                                color: Colors.blue.shade600, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              'Need Help?',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey.shade800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Please contact our support team for more information about why your application was rejected and how you can reapply.',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: () {
                            // TODO: Implement contact support
                          },
                          icon: const Icon(Icons.help_outline, size: 18),
                          label: const Text('Contact Support'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue.shade50,
                            foregroundColor: Colors.blue.shade700,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            elevation: 0,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    } else {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.search_off_rounded,
                size: 64,
                color: Colors.grey.shade400,
              ),
              const SizedBox(height: 16),
              Text(
                translations['noData'] ?? 'No Data Available',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'We could not find any application data.',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade500,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _loadFarmerInfo,
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('Refresh'),
                style: ElevatedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
  }

  Widget _buildInfoCard(
      Map<String, dynamic> translations, Map<String, dynamic> data) {
    // Helper function to parse JSON arrays safely
    String _parseJsonArray(dynamic value) {
      if (value == null) return 'Not specified';
      if (value is String) {
        try {
          final list = jsonDecode(value) as List;
          return list
              .map((e) => e.toString().trim())
              .where((e) => e.isNotEmpty)
              .join(', ');
        } catch (e) {
          return value.toString().isNotEmpty
              ? value.toString()
              : 'Not specified';
        }
      } else if (value is List) {
        return value
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .join(', ');
      }
      return value.toString().isNotEmpty ? value.toString() : 'Not specified';
    }

    final fullAddress = [
      data['address'],
      data['city'],
      data['district'],
      data['state'],
      data['pincode']
    ]
        .where((s) => s != null && s.toString().isNotEmpty)
        .map((e) => e.toString().trim())
        .toList();

    // Helper function to format date
    String _formatDate(String? dateStr) {
      if (dateStr == null || dateStr.isEmpty) return 'Not specified';
      try {
        final date = DateTime.parse(dateStr);
        return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
      } catch (e) {
        return dateStr;
      }
    }

    // Helper function to build section card
    Widget _buildSectionCard(
        {required String title,
        required List<Widget> children,
        IconData? icon}) {
      return Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Colors.grey.shade200, width: 1),
        ),
        margin: const EdgeInsets.only(bottom: 20),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 20, color: Theme.of(context).primaryColor),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2D3748),
                    ),
                  ),
                ],
              ),
              const Divider(height: 24, thickness: 1),
              ...children,
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Column(
        children: [
          // Personal Information Section
          _buildSectionCard(
            title: translations['personalInfo'] ?? 'Personal Information',
            icon: Icons.person_outline_rounded,
            children: [
              _buildInfoRow(translations['farmerName'] ?? 'Full Name',
                  data['farmer_name']),
              _buildInfoRow(
                  translations['age'] ?? 'Age', data['age']?.toString()),
              _buildInfoRow(translations['gender'] ?? 'Gender', data['gender']),
              _buildInfoRow(translations['contact'] ?? 'Contact Number',
                  data['contact_number']),
              _buildInfoRow(translations['aadharCard'] ?? 'Aadhaar Number',
                  data['aadhar_number']),
              _buildInfoRow(
                  'Date of Birth', _formatDate(data['dob']?.toString())),
              _buildInfoRow(
                  translations['email'] ?? 'Email Address', data['email']),
              if (fullAddress.isNotEmpty)
                _buildInfoRow(
                  translations['address'] ?? 'Address',
                  fullAddress.join(', '),
                ),
            ],
          ),

          // Farm Information Section
          _buildSectionCard(
            title: translations['farmInfo'] ?? 'Farm Information',
            icon: Icons.agriculture_rounded,
            children: [
              _buildInfoRow(
                translations['landArea'] ?? 'Land Area',
                data['land_area'] != null ? '${data['land_area']} acres' : null,
              ),
              _buildInfoRow(
                  translations['soilType'] ?? 'Soil Type', data['soil_type']),
              _buildInfoRow(
                'Irrigation Sources',
                _parseJsonArray(data['irrigation_sources']),
              ),
            ],
          ),

          // Crops Information Section
          if (data['crops'] != null &&
              data['crops'].toString().trim().isNotEmpty)
            _buildSectionCard(
              title: 'Crops Grown',
              icon: Icons.grass_rounded,
              children: [
                _buildInfoRow(
                  '',
                  _parseJsonArray(data['crops']),
                ),
              ],
            ),

          // Cultivation Details
          if (data['cultivation_type'] != null ||
              data['crop_description'] != null)
            _buildSectionCard(
              title: 'Cultivation Details',
              icon: Icons.eco_rounded,
              children: [
                if (data['cultivation_type'] != null)
                  _buildInfoRow('Cultivation Type', data['cultivation_type']),
                if (data['crop_description'] != null)
                  _buildInfoRow('Crop Description', data['crop_description']),
              ],
            ),

          // Additional Information
          _buildSectionCard(
            title: 'Additional Information',
            icon: Icons.info_outline_rounded,
            children: [
              _buildInfoRow('Occupation', data['occupation']),
              _buildInfoRow('Family Information', data['family_info']),
              _buildInfoRow('Work Type', data['work_type']),
            ],
          ),

          // Livestock Information
          if ((data['cattle'] != null &&
                  data['cattle'].toString().trim().isNotEmpty) ||
              data['poultry_info'] != null)
            _buildSectionCard(
              title: 'Livestock',
              icon: Icons.agriculture_rounded,
              children: [
                if (data['cattle'] != null &&
                    data['cattle'].toString().trim().isNotEmpty)
                  _buildInfoRow('Cattle', _parseJsonArray(data['cattle'])),
                if (data['poultry_info'] != null &&
                    data['poultry_info'].toString().trim().isNotEmpty)
                  _buildInfoRow('Poultry Information', data['poultry_info']),
              ],
            ),

          // Training Information
          if (data['training_type'] != null || data['feedback'] != null)
            _buildSectionCard(
              title: translations['trainingInfo'] ?? 'Training Information',
              icon: Icons.school_rounded,
              children: [
                if (data['training_type'] != null)
                  _buildInfoRow(translations['trainingType'] ?? 'Training Type',
                      data['training_type']),
                if (data['feedback'] != null)
                  _buildInfoRow(
                      translations['feedback'] ?? 'Feedback', data['feedback']),
              ],
            ),

          // Application Status
          _buildSectionCard(
            title: 'Application Status',
            icon: Icons.assignment_rounded,
            children: [
              _buildStatusBadge(
                  data['status']?.toString().toUpperCase() ?? 'UNKNOWN'),
              const SizedBox(height: 12),
              if (data['created_at'] != null)
                _buildInfoRow(
                    'Application Date', _formatDate(data['created_at'])),
              if (data['updated_at'] != null)
                _buildInfoRow('Last Updated', _formatDate(data['updated_at'])),
            ],
          ),
        ],
      ),
    );
  }
}

// Build a status badge widget
Widget _buildStatusBadge(String status) {
  Color backgroundColor;
  Color textColor;
  IconData icon;

  switch (status.toLowerCase()) {
    case 'approved':
      backgroundColor = Colors.green.shade50;
      textColor = Colors.green.shade800;
      icon = Icons.verified_rounded;
      break;
    case 'pending':
      backgroundColor = Colors.orange.shade50;
      textColor = Colors.orange.shade800;
      icon = Icons.pending_rounded;
      break;
    case 'rejected':
      backgroundColor = Colors.red.shade50;
      textColor = Colors.red.shade800;
      icon = Icons.cancel_rounded;
      break;
    default:
      backgroundColor = Colors.grey.shade100;
      textColor = Colors.grey.shade800;
      icon = Icons.help_outline_rounded;
  }

  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: textColor.withOpacity(0.2)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: textColor),
        const SizedBox(width: 6),
        Text(
          status,
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.w600,
            fontSize: 13,
            letterSpacing: 0.5,
          ),
        ),
      ],
    ),
  );
}

Widget _buildInfoRow(String label, String? value) {
  // Don't show rows with empty or null values
  if (value == null ||
      value.isEmpty ||
      value.toLowerCase() == 'n/a' ||
      value.toLowerCase() == 'not specified') {
    return const SizedBox.shrink();
  }

  return Padding(
    padding: const EdgeInsets.only(bottom: 14.0),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 1,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.grey[600],
              height: 1.4,
            ),
          ),
        ),
        const SizedBox(width: 12.0),
        Expanded(
          flex: 2,
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Color(0xFF1A202C),
              height: 1.4,
            ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    ),
  );
}

// Helper method to format date strings
String _formatDate(String? dateStr) {
  if (dateStr == null || dateStr.isEmpty) return 'Not specified';
  try {
    final date = DateTime.parse(dateStr);
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  } catch (e) {
    return dateStr;
  }
}

Map<String, String> _getTranslations({String language = 'en'}) {
  // Return the translations based on the selected language
  final isHindi = language == 'hi-IN'; // Match the exact code

  if (isHindi) {
    return {
      'pendingApproval': 'आपका अनुरोध लंबित है',
      'approved': 'आपका आवेदन स्वीकृत हो गया है!',
      'rejected':
          'आपका आवेदन अस्वीकार कर दिया गया है। कृपया प्रशासन से संपर्क करें।',
      'noData': 'कोई डेटा उपलब्ध नहीं है',
      'loading': 'लोड हो रहा है...',
      'personalInfo': 'व्यक्तिगत जानकारी',
      'farmerName': 'किसान का नाम',
      'age': 'उम्र',
      'gender': 'लिंग',
      'contact': 'संपर्क नंबर',
      'aadharCard': 'आधार कार्ड',
      'address': 'पता',
      'email': 'ईमेल',
      'landArea': 'जमीन का क्षेत्रफल',
      'soilType': 'मिट्टी का प्रकार',
      'farmInfo': 'खेती की जानकारी',
      // START: ADDED TRANSLATIONS
      'trainingInfo': 'प्रशिक्षण जानकारी',
      'trainingType': 'प्रशिक्षण प्रकार',
      'feedback': 'प्रतिक्रिया',
      // END: ADDED TRANSLATIONS
    };
  }

  return {
    'pendingApproval': 'Your request is pending approval',
    'approved': 'Your application has been approved!',
    'rejected':
        'Your application has been rejected. Please contact the administrator.',
    'noData': 'No data available',
    'loading': 'Loading...',
    'personalInfo': 'Personal Information',
    'farmerName': 'Name',
    'age': 'Age',
    'gender': 'Gender',
    'contact': 'Contact',
    'aadharCard': 'Aadhaar',
    'address': 'Address',
    'email': 'Email',
    'landArea': 'Land Area',
    'soilType': 'Soil Type',
    'farmInfo': 'Farm Information',
    // START: ADDED TRANSLATIONS
    'trainingInfo': 'Training Information',
    'trainingType': 'Training Type',
    'feedback': 'Feedback',
    // END: ADDED TRANSLATIONS
  };
}

class _RegistrationFormState extends State<RegistrationForm>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  // Form controllers
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _farmerNameController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _contactController = TextEditingController();
  final TextEditingController _aadharController = TextEditingController();
  final TextEditingController _landAreaController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _occupationController = TextEditingController();
  final TextEditingController _familyInfoController = TextEditingController();
  final TextEditingController _cropDescriptionController =
      TextEditingController();
  final TextEditingController _poultryInfoController = TextEditingController();
  final TextEditingController _feedbackController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _districtController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();

  // State variables
  String? selectedGender;
  String? selectedCultivationType;
  String? selectedTrainingType;
  String? selectedWorkType;
  String? selectedSoilType;
  DateTime? _selectedDate;
  File? _passportPhoto;
  List<String> selectedCrops = [];
  List<String> selectedIrrigationSources = [];
  List<String> selectedCattle = [];

  // Translations
  final Map<String, Map<String, dynamic>> translations = {
    'en-US': {
      'title': 'Farmer Registration Form',
      'personalInfo': 'Personal Information',
      'farmerName': 'Farmer Name',
      'age': 'Age',
      'gender': 'Gender',
      'male': 'Male',
      'female': 'Female',
      'other': 'Other',
      'contact': 'Mobile Number',
      'aadharCard': 'Aadhaar Card Number',
      'address': 'Address',
      'email': 'Email (Optional)',
      'dob': 'Date of Birth',
      'selectDate': 'Select Date',
      'passportPhoto': 'Passport Size Photo',
      'uploadPhoto': 'Upload Photo',
      'farmInfo': 'Farm Information',
      'landArea': 'Land Area (in Acres)',
      'soilType': 'Soil Type',
      'soilTypes': [
        'Alluvial',
        'Black',
        'Red',
        'Laterite',
        'Desert',
        'Mountain'
      ],
      'irrigationSources': 'Sources of Irrigation',
      'irrigationOptions': [
        'Well',
        'Borewell',
        'Canal',
        'River',
        'Pond',
        'Other'
      ],
      'farmingDetails': 'Farming Details',
      'cropsGrown': 'Crops Grown (Select multiple)',
      'cultivationType': 'Cultivation Method',
      'traditional': 'Traditional',
      'modern': 'Modern',
      'organic': 'Organic',
      'cropDescription': 'Description of Crops',
      'otherInfo': 'Other Information',
      'occupation': 'Occupation',
      'familyInfo': 'Family Information',
      'workType': 'Additional Work Type',
      'workTypes': ['Extra Work/Job', 'Business/Support Work'],
      'cattleBreeder': 'Cattle Owned (Select multiple)',
      'cattleOptions': ['Cow', 'Buffalo', 'Goat', 'Sheep', 'None'],
      'poultryInfo': 'Poultry Information (e.g., number of chickens)',
      'trainingProgram': 'Training Programs',
      'trainingType': 'Select Training Type',
      'feedback': 'Feedback / Opinion',
      'submit': 'Submit Registration',
      'reset': 'Reset Form',
      'crops': [
        'Wheat',
        'Rice',
        'Corn',
        'Soybean',
        'Sugarcane',
        'Cotton',
        'Gram',
        'Sunflower'
      ],
      'trainings': [
        'Modern Farming Techniques',
        'Organic Farming',
        'Pest Management',
        'Soil Health'
      ],
      'requiredField': 'This field is required',
      'invalidContact': 'Please enter a valid 10-digit mobile number',
      'invalidAadhar': 'Please enter a valid 12-digit Aadhaar number',
      'invalidEmail': 'Please enter a valid email address',
      'optional': 'Optional'
    },
    'hi-IN': {
      'title': 'किसान पंजीकरण फॉर्म',
      'personalInfo': 'व्यक्तिगत जानकारी',
      'farmerName': 'किसान का नाम',
      'age': 'उम्र',
      'gender': 'लिंग',
      'male': 'पुरुष',
      'female': 'महिला',
      'other': 'अन्य',
      'contact': 'मोबाइल नंबर',
      'aadharCard': 'आधार कार्ड नंबर',
      'address': 'पता',
      'email': 'ईमेल (वैकल्पिक)',
      'dob': 'जन्म तिथि',
      'selectDate': 'तारीख चुनें',
      'passportPhoto': 'पासपोर्ट साइज फोटो',
      'uploadPhoto': 'फोटो अपलोड करें',
      'farmInfo': 'खेत की जानकारी',
      'landArea': 'भूमि क्षेत्र (एकड़ में)',
      'soilType': 'मिट्टी का प्रकार',
      'soilTypes': ['जलोढ़', 'काली', 'लाल', 'लैटेराइट', 'रेगिस्तानी', 'पहाड़ी'],
      'irrigationSources': 'सिंचाई के स्रोत',
      'irrigationOptions': ['कुआं', 'बोरवेल', 'नहर', 'नदी', 'तालाब', 'अन्य'],
      'farmingDetails': 'खेती का विवरण',
      'cropsGrown': 'उगाई जाने वाली फसलें (कई चुनें)',
      'cultivationType': 'खेती की विधि',
      'traditional': 'पारंपरिक',
      'modern': 'आधुनिक',
      'organic': 'जैविक',
      'cropDescription': 'फसलों का विवरण',
      'otherInfo': 'अन्य जानकारी',
      'occupation': 'व्यवसाय',
      'familyInfo': 'परिवार की जानकारी',
      'workType': 'अतिरिक्त कार्य प्रकार',
      'workTypes': ['अतिरिक्त काम/नौकरी', 'व्यवसाय/सहायक कार्य'],
      'cattleBreeder': 'पालतू पशु (कई चुनें)',
      'cattleOptions': ['गाय', 'भैंस', 'बकरी', ' भेड़', 'कोई नहीं'],
      'poultryInfo': 'मुर्गीपालन की जानकारी (जैसे, मुर्गियों की संख्या)',
      'trainingProgram': 'प्रशिक्षण कार्यक्रम',
      'trainingType': 'प्रशिक्षण प्रकार चुनें',
      'feedback': 'प्रतिक्रिया / राय',
      'submit': 'पंजीकरण जमा करें',
      'reset': 'फॉर्म रीसेट करें',
      'crops': [
        'गेहूं',
        'चावल',
        'मक्का',
        'सोयाबीन',
        'गन्ना',
        'कपास',
        'चना',
        'सूरजमुखी'
      ],
      'pendingApproval': 'Your request is pending approval',
      'approved': 'Your application has been approved!',
      'errorLoading': 'Error loading farmer information',
      'noData': 'No farmer data found',
      'loading': 'Loading...',
      'trainings': [
        'आधुनिक कृषि तकनीक',
        'जैविक खेती',
        'कीट प्रबंधन',
        'मृदा स्वास्थ्य'
      ],
      'requiredField': 'यह फ़ील्ड आवश्यक है',
      'invalidContact': 'कृपया एक वैध 10-अंकीय मोबाइल नंबर दर्ज करें',
      'invalidAadhar': 'कृपया एक वैध 12-अंकीय आधार संख्या दर्ज करें',
      'invalidEmail': 'कृपया एक वैध ईमेल पता दर्ज करें',
      'optional': 'वैकल्पिक'
    },
    'mr-IN': {
      'title': 'शेतकरी नोंदणी फॉर्म',
      'personalInfo': 'वैयक्तिक माहिती',
      'farmerName': 'शेतकऱ्याचे नाव',
      'age': 'वय',
      'gender': 'लिंग',
      'male': 'पुरुष',
      'female': 'महिला',
      'other': 'इतर',
      'contact': 'मोबाइल नंबर',
      'aadharCard': 'आधार कार्ड नंबर',
      'address': 'पत्ता',
      'email': 'ईमेल (पर्यायी)',
      'dob': 'जन्म तारीख',
      'selectDate': 'तारीख निवडा',
      'passportPhoto': 'पासपोर्ट आकाराचा फोटो',
      'uploadPhoto': 'फोटो अपलोड करा',
      'farmInfo': 'शेतीची माहिती',
      'landArea': 'जमीन क्षेत्र (एकर मध्ये)',
      'soilType': 'मातीचा प्रकार',
      'soilTypes': ['गाळाची', 'काळी', 'लाल', 'जांभी', 'वाळवंटी', 'पर्वतीय'],
      'irrigationSources': 'सिंचनाचे स्रोत',
      'irrigationOptions': ['विहीर', 'बोरवेल', 'कालवा', 'नदी', 'तलाव', 'इतर'],
      'farmingDetails': 'शेती तपशील',
      'cropsGrown': 'पिकवलेली पिके (अनेक निवडा)',
      'cultivationType': 'लागवड पद्धत',
      'traditional': 'पारंपारिक',
      'modern': 'आधुनिक',
      'organic': 'सेंद्रिय',
      'cropDescription': 'पिकांचे वर्णन',
      'otherInfo': 'इतर माहिती',
      'occupation': 'व्यवसाय',
      'familyInfo': 'कौटुंबिक माहिती',
      'workType': 'अतिरिक्त कामाचा प्रकार',
      'workTypes': ['अतिरिक्त काम/नोकरी', 'व्यवसाय/सहाय्यक काम'],
      'cattleBreeder': 'मालकीची गुरे (अनेक निवडा)',
      'cattleOptions': ['गाय', 'म्हैस', 'शेळी', 'मेंढी', 'काहीही नाही'],
      'poultryInfo': 'पोल्ट्री माहिती (उदा. कोंबड्यांची संख्या)',
      'trainingProgram': 'प्रशिक्षण कार्यक्रम',
      'trainingType': 'प्रशिक्षण प्रकार निवडा',
      'feedback': 'अभिप्राय / मत',
      'submit': 'नोंदणी सादर करा',
      'reset': 'फॉर्म रीसेट करा',
      'crops': [
        'गहू',
        'तांदूळ',
        'मका',
        'सोयाबीन',
        'ऊस',
        'कापूस',
        'हरभरा',
        'सूर्यफूल'
      ],
      'trainings': [
        'आधुनिक शेती तंत्रज्ञान',
        'सेंद्रिय शेती',
        'कीड व्यवस्थापन',
        'जमिनीचे आरोग्य'
      ],
      'requiredField': 'हे फील्ड आवश्यक आहे',
      'invalidContact': 'कृपया वैध १०-अंकी मोबाइल नंबर प्रविष्ट करा',
      'invalidAadhar': 'कृपया वैध १२-अंकी आधार क्रमांक प्रविष्ट करा',
      'invalidEmail': 'कृपया वैध ईमेल पत्ता प्रविष्ट करा',
      'optional': 'पर्यायी'
    },
  };

  // Get the selected language from the parent widget
  String get selectedLanguage => widget.selectedLanguage;

  String getText(String key) {
    final languageMap = translations[selectedLanguage];
    if (languageMap == null || !languageMap.containsKey(key)) {
      // Fallback to English if selected language or key is not found
      return translations['en-US']?[key] ?? key;
    }
    return languageMap[key] ?? key;
  }

  List<String> getList(String key) {
    final languageMap = translations[selectedLanguage];
    if (languageMap == null || !languageMap.containsKey(key)) {
      // Fallback to English if selected language or key is not found
      return List<String>.from(translations['en-US']?[key] ?? []);
    }
    return List<String>.from(languageMap[key] ?? []);
  }

  Future<void> _checkLoginStatus() async {
    final authService = AuthService();
    final isLoggedIn = await authService.isSessionValid();
    if (!isLoggedIn && mounted) {
      // If not logged in, navigate to auth screen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const NewAuthScreen(selectedLanguage: 'en-US'),
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
        duration: const Duration(milliseconds: 700), vsync: this);
    _checkLoginStatus();
    _fadeAnimation =
        CurvedAnimation(parent: _animationController, curve: Curves.easeIn);
    _animationController.forward();
  }

  // Dispose all controllers
  @override
  void dispose() {
    _animationController.dispose();
    _farmerNameController.dispose();
    _ageController.dispose();
    _contactController.dispose();
    _aadharController.dispose();
    _landAreaController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _districtController.dispose();
    _stateController.dispose();
    _emailController.dispose();
    _dobController.dispose();
    _occupationController.dispose();
    _familyInfoController.dispose();
    _cropDescriptionController.dispose();
    _poultryInfoController.dispose();
    _feedbackController.dispose();
    super.dispose();
  }

  // --- Helper Functions ---
  Future<void> _pickImage() async {
    try {
      final ImagePicker picker = ImagePicker();

      // Try to get the image from the gallery
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 70,
        maxWidth: 1000,
      );

      if (image == null) return; // User canceled the picker

      // Handle the image file
      try {
        // On web, we can use the XFile directly
        if (kIsWeb) {
          if (mounted) {
            setState(() {
              _passportPhoto = File(image.path);
            });
          }
          return;
        }

        // For mobile/desktop, check if the file exists and is valid
        final file = File(image.path);
        final exists = await file.exists();

        if (!exists) {
          // If file doesn't exist, try to get it from the cache
          final bytes = await image.readAsBytes();
          final tempDir = await getTemporaryDirectory();
          final tempFile = File(
              '${tempDir.path}/${DateTime.now().millisecondsSinceEpoch}.jpg');
          await tempFile.writeAsBytes(bytes);

          if (mounted) {
            setState(() {
              _passportPhoto = tempFile;
            });
          }
          return;
        }

        // Check file size if file exists
        final fileSize = await file.length();
        if (fileSize > 5 * 1024 * 1024) {
          throw Exception('Image size should be less than 5MB');
        }

        if (mounted) {
          setState(() {
            _passportPhoto = file;
          });
        }
      } catch (e) {
        // If we get a _Namespace error, try to read the file as bytes
        if (e.toString().contains('_Namespace')) {
          try {
            final bytes = await image.readAsBytes();
            final tempDir = await getTemporaryDirectory();
            final tempFile = File(
                '${tempDir.path}/${DateTime.now().millisecondsSinceEpoch}.jpg');
            await tempFile.writeAsBytes(bytes);

            if (mounted) {
              setState(() {
                _passportPhoto = tempFile;
              });
            }
          } catch (e) {
            _showError('Failed to process image: ${e.toString()}');
          }
        } else {
          rethrow;
        }
      }
    } catch (e) {
      _showError('Error selecting image: ${e.toString()}');
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 4),
        ),
      );
    }
    print('Image Picker Error: $message');
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _dobController.text = "${picked.toLocal()}".split(' ')[0];
      });
    }
  }

  bool _isSubmitting = false;

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_isSubmitting) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('userId');
      final token = prefs.getString('token');

      if (userId == null || token == null) {
        throw Exception('User not authenticated. Please log in again.');
      }

      // Create the farmer info map
      final Map<String, dynamic> farmerData = {
        'user_id': int.parse(userId), // Ensure user_id is included
        'farmer_name': _farmerNameController.text.trim(),
        'age': int.tryParse(_ageController.text.trim()) ?? 0,
        'gender': selectedGender,
        'contact_number': _contactController.text.trim(),
        'aadhar_number': _aadharController.text.trim(),
        'dob': _selectedDate?.toIso8601String().split('T')[0],
        'address': _addressController.text.trim(),
        'city': _cityController.text.trim(),
        'district': _districtController.text.trim(),
        'state': _stateController.text.trim(),
        'email': _emailController.text.trim().isNotEmpty
            ? _emailController.text.trim()
            : null,
        'land_area': double.tryParse(_landAreaController.text.trim()),
        'soil_type': selectedSoilType,
        'irrigation_sources': selectedIrrigationSources,
        'crops': selectedCrops,
        'cultivation_type': selectedCultivationType,
        'crop_description': _cropDescriptionController.text.trim(),
        'occupation': _occupationController.text.trim(),
        'family_info': _familyInfoController.text.trim(),
        'work_type': selectedWorkType,
        'cattle': selectedCattle,
        'poultry_info': _poultryInfoController.text.trim(),
        'training_type': selectedTrainingType,
        'feedback': _feedbackController.text.trim(),
        'language_code': widget.selectedLanguage,
      };

      // Add passport photo if available
      if (_passportPhoto != null) {
        try {
          final List<int> imageBytes = await _passportPhoto!.readAsBytes();
          if (imageBytes.isNotEmpty) {
            farmerData['passport_photo'] = base64Encode(imageBytes);
          }
        } catch (e) {
          print('Error reading image file: $e');
          // Continue without the photo if there's an error
        }
      }

      // Call the API
      final url = 'http://192.168.43.43:5000/api/farmers/add_farmer_info';
      print('Sending request to: $url');
      print('Request body: ${jsonEncode(farmerData)}');

      final response = await http
          .post(
        Uri.parse(url),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(farmerData),
      )
          .timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw TimeoutException(
              'The connection has timed out. Please try again.');
        },
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (mounted) {
        if (response.statusCode >= 200 && response.statusCode < 300) {
          // Success
          _resetForm();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Farmer information submitted successfully!'),
              backgroundColor: Colors.green[700],
            ),
          );
        } else {
          // Handle error response
          String errorMessage = 'Failed to submit farmer information';
          try {
            // Try to parse error message from response
            final responseBody = jsonDecode(response.body);
            errorMessage = responseBody['message'] ?? errorMessage;
          } catch (e) {
            // If response is not valid JSON, use the raw response
            errorMessage =
                'Server error: ${response.statusCode} - ${response.body}';
          }
          throw Exception(errorMessage);
        }
      }
    } on TimeoutException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
      print('Error submitting form: $e');
    } on SocketException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
      print('Error submitting form: $e');
    } on HttpException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
      print('Error submitting form: $e');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
      print('Error submitting form: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  void _resetForm() {
    _formKey.currentState!.reset();
    setState(() {
      _farmerNameController.clear();
      _ageController.clear();
      _contactController.clear();
      _aadharController.clear();
      _landAreaController.clear();
      _addressController.clear();
      _cityController.clear();
      _districtController.clear();
      _stateController.clear();
      _emailController.clear();
      _dobController.clear();
      _occupationController.clear();
      _familyInfoController.clear();
      _cropDescriptionController.clear();
      _poultryInfoController.clear();
      _feedbackController.clear();
      selectedGender = null;
      selectedCultivationType = null;
      selectedTrainingType = null;
      selectedWorkType = null;
      selectedSoilType = null;
      _selectedDate = null;
      _passportPhoto = null;
      selectedCrops.clear();
      selectedIrrigationSources.clear();
      selectedCattle.clear();
    });
  }

  // --- UI Builder Widgets ---
  Widget _buildSectionTitle(String title, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 16),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 12),
          Text(title,
              style: TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  Widget _buildTextFormField(String label, TextEditingController controller,
      {bool isRequired = true,
      TextInputType? keyboardType,
      int maxLines = 1,
      String? Function(String?)? validator}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator: validator ??
            (isRequired
                ? (value) {
                    if (value == null || value.isEmpty)
                      return getText('requiredField');
                    return null;
                  }
                : null),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: Colors.green.shade800),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade400),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.green.shade600, width: 2),
          ),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
    );
  }

  Widget _buildDropdown(String label, String? value, List<String> items,
      Function(String?) onChanged,
      {bool isRequired = true}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<String>(
        value: value,
        onChanged: onChanged,
        validator: isRequired
            ? (val) =>
                (val == null || val.isEmpty) ? getText('requiredField') : null
            : null,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: Colors.green.shade800),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade400),
          ),
          filled: true,
          fillColor: Colors.white,
        ),
        items: items
            .map((item) =>
                DropdownMenuItem<String>(value: item, child: Text(item)))
            .toList(),
      ),
    );
  }

  Widget _buildMultiSelect(
      String title, List<String> allItems, List<String> selectedItems) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.green.shade800)),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade400),
              borderRadius: BorderRadius.circular(12),
              color: Colors.white,
            ),
            padding: const EdgeInsets.all(12),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: allItems.map((item) {
                bool isSelected = selectedItems.contains(item);
                return FilterChip(
                  label: Text(item),
                  selected: isSelected,
                  onSelected: (bool selected) {
                    setState(() {
                      if (selected) {
                        selectedItems.add(item);
                      } else {
                        selectedItems.remove(item);
                      }
                    });
                  },
                  selectedColor: Colors.green.shade200,
                  checkmarkColor: Colors.green.shade800,
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(getText('title'),
            style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
        elevation: 2,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.green.shade50, Colors.grey.shade50],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- Personal Information ---
                  _buildSectionTitle(getText('personalInfo'), Icons.person,
                      Colors.blue.shade700),
                  _buildTextFormField(
                      getText('farmerName'), _farmerNameController),
                  _buildTextFormField(getText('age'), _ageController,
                      keyboardType: TextInputType.number),
                  _buildDropdown(
                      getText('gender'),
                      selectedGender,
                      [getText('male'), getText('female'), getText('other')],
                      (v) => setState(() => selectedGender = v)),
                  _buildTextFormField(getText('contact'), _contactController,
                      keyboardType: TextInputType.phone, validator: (v) {
                    if (v == null || v.isEmpty) return getText('requiredField');
                    if (v.length != 10) return getText('invalidContact');
                    return null;
                  }),
                  _buildTextFormField(getText('aadharCard'), _aadharController,
                      keyboardType: TextInputType.number, validator: (v) {
                    if (v == null || v.isEmpty) return getText('requiredField');
                    if (v.length != 12) return getText('invalidAadhar');
                    return null;
                  }),
                  TextFormField(
                    controller: _dobController,
                    readOnly: true,
                    decoration: InputDecoration(
                      labelText: getText('dob'),
                      labelStyle: TextStyle(color: Colors.green.shade800),
                      suffixIcon: Icon(Icons.calendar_today,
                          color: Colors.green.shade700),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade400),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    onTap: () => _selectDate(context),
                    validator: (v) => (v == null || v.isEmpty)
                        ? getText('requiredField')
                        : null,
                  ),
                  const SizedBox(height: 16),
                  _buildTextFormField(getText('address'), _addressController,
                      maxLines: 3),
                  _buildTextFormField('City', _cityController),
                  _buildTextFormField('District', _districtController),
                  _buildTextFormField('State', _stateController),
                  _buildTextFormField(getText('email'), _emailController,
                      isRequired: false,
                      keyboardType: TextInputType.emailAddress, validator: (v) {
                    if (v != null &&
                        v.isNotEmpty &&
                        !RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(v)) {
                      return getText('invalidEmail');
                    }
                    return null;
                  }),
                  const SizedBox(height: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          '${getText('passportPhoto')} (${getText('optional')})',
                          style: TextStyle(
                              fontSize: 14, color: Colors.grey.shade700)),
                      const SizedBox(height: 8),
                      InkWell(
                        onTap: _pickImage,
                        child: Container(
                          height: 120,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade400),
                            borderRadius: BorderRadius.circular(12),
                            color: Colors.white,
                          ),
                          child: _passportPhoto == null
                              ? Center(
                                  child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                      Icon(Icons.add_a_photo,
                                          color: Colors.grey.shade600),
                                      const SizedBox(height: 4),
                                      Text(getText('uploadPhoto'),
                                          style: TextStyle(
                                              color: Colors.grey.shade600))
                                    ]))
                              : Stack(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(11),
                                      child: Image.file(_passportPhoto!,
                                          fit: BoxFit.cover,
                                          width: double.infinity,
                                          height: double.infinity),
                                    ),
                                    Positioned(
                                      top: 4,
                                      right: 4,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: Colors.black54,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: IconButton(
                                          icon: const Icon(Icons.close,
                                              color: Colors.white, size: 18),
                                          onPressed: () {
                                            setState(() {
                                              _passportPhoto = null;
                                            });
                                          },
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ],
                  ),

                  // --- Farm Information ---
                  _buildSectionTitle(
                      getText('farmInfo'), Icons.eco, Colors.green.shade800),
                  _buildTextFormField(getText('landArea'), _landAreaController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true)),
                  _buildDropdown(
                      getText('soilType'),
                      selectedSoilType,
                      getList('soilTypes'),
                      (v) => setState(() => selectedSoilType = v)),
                  _buildMultiSelect(getText('irrigationSources'),
                      getList('irrigationOptions'), selectedIrrigationSources),

                  // --- Farming Details ---
                  _buildSectionTitle(getText('farmingDetails'),
                      Icons.agriculture, Colors.orange.shade800),
                  _buildMultiSelect(
                      getText('cropsGrown'), getList('crops'), selectedCrops),
                  _buildDropdown(
                      getText('cultivationType'),
                      selectedCultivationType,
                      [
                        getText('traditional'),
                        getText('modern'),
                        getText('organic')
                      ],
                      (v) => setState(() => selectedCultivationType = v)),
                  _buildTextFormField(
                      getText('cropDescription'), _cropDescriptionController,
                      isRequired: false, maxLines: 3),

                  // --- Other Information ---
                  _buildSectionTitle(
                      getText('otherInfo'), Icons.info, Colors.purple.shade700),
                  _buildTextFormField(
                      getText('occupation'), _occupationController),
                  _buildTextFormField(
                      getText('familyInfo'), _familyInfoController,
                      isRequired: false, maxLines: 2),
                  _buildDropdown(
                      getText('workType'),
                      selectedWorkType,
                      getList('workTypes'),
                      (v) => setState(() => selectedWorkType = v),
                      isRequired: false),
                  _buildMultiSelect(getText('cattleBreeder'),
                      getList('cattleOptions'), selectedCattle),
                  _buildTextFormField(
                      getText('poultryInfo'), _poultryInfoController,
                      isRequired: false),
                  _buildDropdown(
                      getText('trainingType'),
                      selectedTrainingType,
                      getList('trainings'),
                      (v) => setState(() => selectedTrainingType = v),
                      isRequired: false),
                  _buildTextFormField(getText('feedback'), _feedbackController,
                      isRequired: false, maxLines: 4),

                  const SizedBox(height: 30),

                  // --- Action Buttons ---
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _resetForm,
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                            side: BorderSide(color: Colors.grey.shade600),
                          ),
                          child: Text(getText('reset'),
                              style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey.shade800)),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton.icon(
                          onPressed: _isSubmitting
                              ? null
                              : _submitForm, // Disable button when submitting
                          icon: _isSubmitting
                              ? Container(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                      color: Colors.white, strokeWidth: 3))
                              : const Icon(Icons.check_circle_outline,
                                  color: Colors.white),
                          label: Text(getText('submit'),
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green.shade600,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
