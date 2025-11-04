import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:krishisetu/farmer_model.dart';
import 'package:http/http.dart' as http;
import 'package:krishisetu/screens/auth_screen.dart';
import 'package:krishisetu/screens/new_auth_screen.dart';
import 'package:krishisetu/screens/whatsapp_page.dart';
import 'package:krishisetu/services/auth_services.dart';
import 'package:shared_preferences/shared_preferences.dart';
// import 'farmer_model.dart';
import 'package:google_generative_ai/google_generative_ai.dart';


final List<Farmer> _allFarmers = [
  // Maharashtra - Pune
  Farmer(email: 'rahul.sharma@pune.com', state: 'Maharashtra', district: 'Pune', city: 'Pune', village: 'Hinjewadi'),
  Farmer(email: 'priya.patil@baramati.com', state: 'Maharashtra', district: 'Pune', city: 'Baramati', village: 'Malegaon'),
  Farmer(email: 'amit.deshmukh@shirur.com', state: 'Maharashtra', district: 'Pune', city: 'Shirur', village: 'Shikrapur'),
  Farmer(email: 'sneha.gaikwad@lonavala.com', state: 'Maharashtra', district: 'Pune', city: 'Lonavala', village: 'Kamshet'),
  
  // Maharashtra - Mumbai
  Farmer(email: 'vikram.naik@mumbai.com', state: 'Maharashtra', district: 'Mumbai', city: 'Mumbai', village: 'Dadar'),
  Farmer(email: 'ananya.shah@mumbai.com', state: 'Maharashtra', district: 'Mumbai', city: 'Mumbai', village: 'Bandra'),
  
  // Maharashtra - Satara
  Farmer(email: 'sanjay.pawar@satara.com', state: 'Maharashtra', district: 'Satara', city: 'Karad', village: 'Oglewadi'),
  Farmer(email: 'meera.jadhav@satara.com', state: 'Maharashtra', district: 'Satara', city: 'Satara', village: 'Wai'),
  
  // Karnataka - Bengaluru
  Farmer(email: 'arjun.rao@bengaluru.com', state: 'Karnataka', district: 'Bengaluru', city: 'Bengaluru', village: 'Koramangala'),
  Farmer(email: 'kavya.reddy@bengaluru.com', state: 'Karnataka', district: 'Bengaluru', city: 'Bengaluru', village: 'Indiranagar'),
  
  // Karnataka - Mysuru
  Farmer(email: 'ravi.kumar@mysuru.com', state: 'Karnataka', district: 'Mysuru', city: 'Mysuru', village: 'Vijaynagar'),
  Farmer(email: 'anita.iyer@mysuru.com', state: 'Karnataka', district: 'Mysuru', city: 'Srirangapatna', village: 'Srirangapatna'),
  
  // Kerala - Ernakulam
  Farmer(email: 'suresh.nair@kochi.com', state: 'Kerala', district: 'Ernakulam', city: 'Kochi', village: 'Fort Kochi'),
  Farmer(email: 'lekshmi.menon@ernakulam.com', state: 'Kerala', district: 'Ernakulam', city: 'Aluva', village: 'Kalamassery'),
  
  // Tamil Nadu - Coimbatore
  Farmer(email: 'aravind.kumar@coimbatore.com', state: 'Tamil Nadu', district: 'Coimbatore', city: 'Coimbatore', village: 'Peelamedu'),
  Farmer(email: 'priya.venkatesh@coimbatore.com', state: 'Tamil Nadu', district: 'Coimbatore', city: 'Tiruppur', village: 'Kangayam'),
];
class AdminDashboard extends StatefulWidget {
  const AdminDashboard({Key? key}) : super(key: key);

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _selectedIndex = 0;
  String _userName = '';
  String _userEmail = '';
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    // NEW ROBUST CODE in _loadUserData()
    try {
      final prefs = await SharedPreferences.getInstance();
      final userDataString = prefs.getString('userData');
      print(
          'DEBUG: userData from SharedPreferences is: $userDataString'); // <-- Add this line

      if (userDataString != null && userDataString.isNotEmpty) {
        final dynamic decodedData = jsonDecode(userDataString);

        // Check if the decoded data is actually a Map
        if (decodedData is Map<String, dynamic>) {
          setState(() {
            _userName = decodedData['name']?.toString() ?? 'Admin';
            _userEmail = decodedData['email']?.toString() ?? '';
          });
        } else {
          print('Warning: Decoded user data is not a valid Map.');
        }
      }
    } catch (e) {
      print('Error loading user data: $e');
    }
  }

  Future<void> _logout() async {
    await _authService.logout();
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const NewAuthScreen()),
        (route) => false,
      );
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Pages for bottom navigation
    final List<Widget> _pages = [
      const UsersPage(),
      const FarmersPage(),
      EmailPage(adminEmail: _userEmail),
      const WhatsAppPage(),
      const SettingsPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Dashboard"),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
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
                        _userName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      if (_userEmail.isNotEmpty)
                        Text(
                          _userEmail,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                const PopupMenuItem(
                  value: 'profile',
                  child: Row(
                    children: [
                      Icon(Icons.person, size: 20, color: Colors.grey),
                      SizedBox(width: 8),
                      Text('Profile'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'settings',
                  child: Row(
                    children: [
                      Icon(Icons.settings, size: 20, color: Colors.grey),
                      SizedBox(width: 8),
                      Text('Settings'),
                    ],
                  ),
                ),
                const PopupMenuItem(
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
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.white,
                    child: Text(
                      _userName.isNotEmpty ? _userName[0].toUpperCase() : 'A',
                      style: const TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_drop_down, color: Colors.white),
                ],
              ),
            ),
          ),
        ],
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: Colors.green[700],
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people),
            label: 'Farmers',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.email),
            label: 'Email',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat),
            label: 'WhatsApp',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

// ---------------- ADMIN DASHBOARD ----------------
class UsersPage extends StatelessWidget {
  const UsersPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with Welcome Message
          Text(
            'Welcome Back, Admin!',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.green[800],
                ),
          ),
          const SizedBox(height: 4),
          Text(
            'Here\'s what\'s happening with your farm network',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          const SizedBox(height: 24),

          // Stats Overview Cards
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.1,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            children: [
              _buildStatCard(
                context,
                title: 'Total Farmers',
                value: '1,245',
                change: '+12% from last month',
                icon: Icons.people_alt_rounded,
                color: Colors.blue[700]!,
              ),
              _buildStatCard(
                context,
                title: 'Active Today',
                value: '342',
                change: '+8.5% from yesterday',
                icon: Icons.trending_up_rounded,
                color: Colors.green[700]!,
              ),
              _buildStatCard(
                context,
                title: 'Pending Approvals',
                value: '28',
                change: '5 new today',
                icon: Icons.pending_actions_rounded,
                color: Colors.orange[700]!,
              ),
              _buildStatCard(
                context,
                title: 'Monthly Revenue',
                value: '₹2.4L',
                change: '↑15% from last month',
                icon: Icons.currency_rupee_rounded,
                color: Colors.purple[700]!,
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Quick Actions Section
          Text(
            'Quick Actions',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
          ),
          const SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 2.0,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            children: [
              _buildActionCard(
                context,
                title: 'Add New Admin',
                subtitle: 'Grant admin privileges',
                icon: Icons.person_add_alt_1_rounded,
                color: Colors.blue[700]!,
              ),
              _buildActionCard(
                context,
                title: 'Send Announcement',
                subtitle: 'Broadcast message',
                icon: Icons.announcement_rounded,
                color: Colors.green[700]!,
              ),
              _buildActionCard(
                context,
                title: 'Generate Report',
                subtitle: 'Export data & insights',
                icon: Icons.bar_chart_rounded,
                color: Colors.purple[700]!,
              ),
              _buildActionCard(
                context,
                title: 'System Settings',
                subtitle: 'Configure platform',
                icon: Icons.settings_rounded,
                color: Colors.grey[700]!,
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Recent Activity Section
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Recent Activity',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                      TextButton(
                        onPressed: () {},
                        child: const Text('View All'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildActivityItem(
                    context,
                    icon: Icons.person_add,
                    title: 'New farmer registered',
                    subtitle: 'Rajesh Kumar joined 2 hours ago',
                    time: '2h ago',
                    color: Colors.green,
                  ),
                  const Divider(height: 24),
                  _buildActivityItem(
                    context,
                    icon: Icons.verified_user,
                    title: 'Account verified',
                    subtitle: '5 accounts verified today',
                    time: '5h ago',
                    color: Colors.blue,
                  ),
                  const Divider(height: 24),
                  _buildActivityItem(
                    context,
                    icon: Icons.warning_amber,
                    title: 'Suspicious activity',
                    subtitle: 'Unusual login attempt detected',
                    time: '1d ago',
                    color: Colors.orange,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required String title,
    required String value,
    required String change,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 1,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Flexible(
                  child: Text(
                    title,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                      fontSize: 12,
                      height: 1.2,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(icon, size: 16, color: color),
                ),
              ],
            ),
            const Spacer(),
            Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.black87,
                fontSize: 16,
                height: 1.2,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              change,
              style: TextStyle(
                color: Colors.green[700],
                fontWeight: FontWeight.w500,
                fontSize: 10,
                height: 1.2,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 1,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: Colors.grey[200]!),
      ),
      child: InkWell(
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$title clicked')),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 18, color: color),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        height: 1.2,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12,
                        height: 1.2,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActivityItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required String time,
    required Color color,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 18, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        Text(
          time,
          style: TextStyle(
            color: Colors.grey[500],
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

// ---------------- FARMERS PAGE ----------------
class FarmersPage extends StatefulWidget {
  const FarmersPage({Key? key}) : super(key: key);

  @override
  _FarmersPageState createState() => _FarmersPageState();
}

class _FarmersPageState extends State<FarmersPage> {
  final AuthService _authService = AuthService();
  final TextEditingController _searchController = TextEditingController();
  List<dynamic> _farmers = [];
  List<dynamic> _filteredFarmers = [];
  bool _isLoading = true;
  String _error = '';
  bool _isUpdating = false;
  String? _selectedStatus; // null means all statuses

  // ... existing code ...

  @override
  void initState() {
    super.initState();
    _loadFarmers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadFarmers() async {
    try {
      final farmers = await _authService.fetchFarmers();
      // print('Fetched farmers data: $farmers'); // Debug log
      if (mounted) {
        setState(() {
          _farmers = farmers;
          _filterFarmers(); // Apply current filter to the new data
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Failed to load farmers';
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  // Inside _FarmersPageState class

  Future<void> _updateFarmerStatus(String farmerId, String status) async {
    if (_isUpdating) return;

    setState(() {
      _isUpdating = true;
    });

    try {
      final result = await _authService.updateFarmerStatus(farmerId, status);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text(result['message'] ?? 'Status updated successfully')),
        );

        // Send WhatsApp Notification
        try {
          // Find the farmer from the list to get their details
          final farmer = _farmers.cast<Map<String, dynamic>?>().firstWhere(
                (f) =>
                    f != null &&
                    (f['_id'] ?? f['id'] ?? f['farmer_id']).toString() ==
                        farmerId,
                orElse: () => null,
              );

          if (farmer != null) {
            final farmerName = farmer['farmer_name']?.toString() ?? 'Farmer';
            final contactNumber = farmer['contact_number']?.toString()?.trim();

            print('Preparing to send WhatsApp notification to: $contactNumber');

            if (contactNumber != null && contactNumber.isNotEmpty) {
              String notificationMessage = status == 'approved'
                  ? 'Dear $farmerName, your registration with KrishiSetu has been approved. Welcome! 🎉'
                  : 'Dear $farmerName, we regret to inform you that your registration with KrishiSetu has been rejected. Please contact support for more details.';

              print('Sending WhatsApp message: $notificationMessage');

              // Call the service method
              await _authService.sendWhatsAppNotification(
                number: contactNumber,
                message: notificationMessage,
              );
            } else {
              print('⚠️ No valid contact number found for farmer: $farmerId');
            }
          } else {
            print('⚠️ Farmer not found with ID: $farmerId');
          }
        } catch (e) {
          print('⚠️ Error sending WhatsApp notification: $e');
          // Don't show error to user as it's not critical for the main flow
        }
        // --- END OF NEW CODE ---

        // Refresh the farmers list
        await _loadFarmers();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUpdating = false;
        });
      }
    }
  }

  // Build status chip with icon
  Widget _buildStatusChip(String status) {
    IconData icon;
    Color backgroundColor;
    Color textColor;
    String label;

    switch (status.toLowerCase()) {
      case 'approved':
        icon = Icons.check_circle_outline;
        backgroundColor = Colors.green[50]!;
        textColor = Colors.green[800]!;
        label = 'Approved';
        break;
      case 'rejected':
        icon = Icons.cancel_outlined;
        backgroundColor = Colors.red[50]!;
        textColor = Colors.red[800]!;
        label = 'Rejected';
        break;
      case 'pending':
      default:
        icon = Icons.pending_outlined;
        backgroundColor = Colors.orange[50]!;
        textColor = Colors.orange[800]!;
        label = 'Pending';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: textColor.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: textColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: textColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  // Build stat item for the summary cards
  Widget _buildStatItem(
      String label, String value, IconData icon, Color color) {
    return Container(
      width: 140,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 18, color: color),
              ),
              const Spacer(),
              Text(
                value,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[700],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // Build detail item with icon and text
  Widget _buildDetailItem(IconData icon, String label, String value) {
    return Expanded(
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 6),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Handle status update with confirmation
  void _handleStatusUpdate(Map<String, dynamic> farmer, String status) {
    final id = farmer['_id'] ?? farmer['id'] ?? farmer['farmer_id'];
    if (id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error: Could not find farmer ID'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Show confirmation dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Confirm ${status == 'approved' ? 'Approval' : 'Rejection'}',
          style: TextStyle(
            color: status == 'approved' ? Colors.green[800] : Colors.red[800],
          ),
        ),
        content: Text(
          'Are you sure you want to ${status == 'approved' ? 'approve' : 'reject'} ${farmer['farmer_name'] ?? 'this farmer'}\'s registration?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: status == 'approved' ? Colors.green : Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(context);
              _updateFarmerStatus(id.toString(), status);
            },
            child: Text(status == 'approved' ? 'Approve' : 'Reject'),
          ),
        ],
      ),
    );
  }

  void _filterFarmers({String? searchQuery}) {
    if (_selectedStatus == null || _selectedStatus!.isEmpty) {
      _filteredFarmers = List.from(_farmers);
    } else {
      _filteredFarmers = _farmers
          .where((farmer) =>
              (farmer['status'] ?? '').toLowerCase() ==
              _selectedStatus!.toLowerCase())
          .toList();
    }

    // Apply search filter if query is provided
    if (searchQuery != null && searchQuery.isNotEmpty) {
      final query = searchQuery.toLowerCase();
      _filteredFarmers = _filteredFarmers.where((farmer) {
        final name = (farmer['farmer_name'] ?? '').toString().toLowerCase();
        final phone = (farmer['contact_number'] ?? '').toString().toLowerCase();
        final aadhar = (farmer['aadhar_number'] ?? '').toString().toLowerCase();
        return name.contains(query) ||
            phone.contains(query) ||
            aadhar.contains(query);
      }).toList();
    }
  }

  // Build loading skeleton
  Widget _buildLoadingSkeleton() {
    return ListView.builder(
      itemCount: 5,
      itemBuilder: (context, index) => Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 60,
                    height: 24,
                    color: Colors.grey[200],
                    margin: const EdgeInsets.only(right: 12),
                  ),
                  const Spacer(),
                  Container(
                    width: 80,
                    height: 24,
                    color: Colors.grey[200],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                height: 16,
                color: Colors.grey[200],
                margin: const EdgeInsets.only(bottom: 8),
              ),
              Container(
                width: 200,
                height: 16,
                color: Colors.grey[200],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    width: 100,
                    height: 36,
                    color: Colors.grey[200],
                    margin: const EdgeInsets.only(left: 8),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 80,
                    height: 36,
                    color: Colors.grey[200],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header with title and filter
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Farmers Directory',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedStatus,
                    hint: const Text('Status', style: TextStyle(fontSize: 14)),
                    icon: const Icon(Icons.filter_list, size: 20),
                    items: [
                      const DropdownMenuItem(
                        value: null,
                        child:
                            Text('All Farmers', style: TextStyle(fontSize: 14)),
                      ),
                      ...['pending', 'approved', 'rejected'].map((status) {
                        return DropdownMenuItem(
                          value: status,
                          child: Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                margin: const EdgeInsets.only(right: 8),
                                decoration: BoxDecoration(
                                  color: status == 'approved'
                                      ? Colors.green
                                      : status == 'rejected'
                                          ? Colors.red
                                          : Colors.orange,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              Text(
                                status[0].toUpperCase() + status.substring(1),
                                style: const TextStyle(fontSize: 14),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ],
                    onChanged: (String? newValue) {
                      setState(() {
                        _selectedStatus = newValue;
                        _filterFarmers();
                      });
                    },
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Search bar
          Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
            ),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search farmers...',
                hintStyle: TextStyle(color: Colors.grey[500]),
                border: InputBorder.none,
                icon: Icon(Icons.search, color: Colors.grey[500]),
                suffixIcon: IconButton(
                  icon:
                      Icon(Icons.filter_alt_outlined, color: Colors.grey[600]),
                  onPressed: () {
                    // TODO: Implement advanced filters
                  },
                ),
              ),
              onChanged: (value) {
                setState(() {
                  if (value.isEmpty) {
                    _filterFarmers();
                  } else {
                    _filterFarmers(searchQuery: value);
                  }
                });
              },
            ),
          ),
          const SizedBox(height: 16),

          // Stats summary
          if (!_isLoading && _farmers.isNotEmpty) ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildStatItem(
                    'Total Farmers',
                    _farmers.length.toString(),
                    Icons.people_outline,
                    Colors.blue[700]!,
                  ),
                  _buildStatItem(
                    'Approved',
                    _farmers
                        .where((f) =>
                            (f['status'] ?? '').toString().toLowerCase() ==
                            'approved')
                        .length
                        .toString(),
                    Icons.verified_user,
                    Colors.green[700]!,
                  ),
                  _buildStatItem(
                    'Pending',
                    _farmers
                        .where((f) =>
                            (f['status'] ?? '').toString().toLowerCase() ==
                            'pending')
                        .length
                        .toString(),
                    Icons.pending_actions,
                    Colors.orange[700]!,
                  ),
                  _buildStatItem(
                    'Rejected',
                    _farmers
                        .where((f) =>
                            (f['status'] ?? '').toString().toLowerCase() ==
                            'rejected')
                        .length
                        .toString(),
                    Icons.block,
                    Colors.red[700]!,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Farmers list
          Expanded(
            child: _isLoading
                ? _buildLoadingSkeleton()
                : _error.isNotEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.error_outline,
                                size: 48, color: Colors.red[400]),
                            const SizedBox(height: 16),
                            Text(
                              _error,
                              style: const TextStyle(
                                  color: Colors.red, fontSize: 16),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            ElevatedButton.icon(
                              onPressed: _loadFarmers,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Retry'),
                            ),
                          ],
                        ),
                      )
                    : _filteredFarmers.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  _farmers.isEmpty
                                      ? Icons.people_outline
                                      : Icons.filter_alt_off,
                                  size: 64,
                                  color: Colors.grey[400],
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  _farmers.isEmpty
                                      ? 'No farmers registered yet'
                                      : 'No farmers match your filter',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey[600],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                if (_farmers.isNotEmpty &&
                                    _selectedStatus != null) ...[
                                  const SizedBox(height: 8),
                                  TextButton(
                                    onPressed: () {
                                      setState(() {
                                        _selectedStatus = null;
                                        _filterFarmers();
                                      });
                                    },
                                    child: const Text('Clear filters'),
                                  ),
                                ],
                              ],
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: _loadFarmers,
                            child: ListView.builder(
                              itemCount: _filteredFarmers.length,
                              itemBuilder: (context, index) {
                                final farmer = _filteredFarmers[index];
                                final status = (farmer['status'] as String?)
                                        ?.toLowerCase() ??
                                    'pending';
                                final name =
                                    farmer['farmer_name']?.toString() ??
                                        'No Name';
                                final phone =
                                    farmer['contact_number']?.toString() ??
                                        'N/A';
                                final aadhar =
                                    farmer['aadhar_number']?.toString() ??
                                        'Not provided';
                                final registrationDate =
                                    farmer['createdAt'] != null
                                        ? DateTime.parse(farmer['createdAt'])
                                            .toString()
                                            .split(' ')[0]
                                        : 'N/A';

                                return Card(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  elevation: 1,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    side: BorderSide(
                                      color: Colors.grey[200]!,
                                      width: 1,
                                    ),
                                  ),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(12),
                                    onTap: () {
                                      // TODO: Navigate to farmer details
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          // Header row with name and status
                                          Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              // Avatar with first letter of name
                                              Container(
                                                width: 42,
                                                height: 42,
                                                decoration: BoxDecoration(
                                                  color: Colors.green[100],
                                                  shape: BoxShape.circle,
                                                ),
                                                alignment: Alignment.center,
                                                child: Text(
                                                  name.isNotEmpty
                                                      ? name[0].toUpperCase()
                                                      : '?',
                                                  style: TextStyle(
                                                    color: Colors.green[800],
                                                    fontSize: 18,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 12),
                                              // Name and contact info
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Row(
                                                      children: [
                                                        Text(
                                                          name,
                                                          style:
                                                              const TextStyle(
                                                            fontSize: 16,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                          ),
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                        ),
                                                        const Spacer(),
                                                        _buildStatusChip(
                                                            status),
                                                      ],
                                                    ),
                                                    const SizedBox(height: 4),
                                                    Row(
                                                      children: [
                                                        Icon(Icons.phone,
                                                            size: 14,
                                                            color: Colors
                                                                .grey[600]),
                                                        const SizedBox(
                                                            width: 4),
                                                        Text(
                                                          phone,
                                                          style: TextStyle(
                                                            fontSize: 13,
                                                            color: Colors
                                                                .grey[700],
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),

                                          // Divider
                                          const Divider(
                                              height: 24, thickness: 1),

                                          // Details row
                                          Row(
                                            children: [
                                              _buildDetailItem(
                                                Icons.credit_card,
                                                'Aadhar',
                                                aadhar,
                                              ),
                                              const SizedBox(width: 16),
                                              _buildDetailItem(
                                                Icons.calendar_today,
                                                'Registered',
                                                registrationDate,
                                              ),
                                            ],
                                          ),

                                          // Action buttons
                                          if (status == 'pending')
                                            const SizedBox(height: 16),

                                          if (status == 'pending')
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.end,
                                              children: [
                                                // Reject button
                                                TextButton(
                                                  style: TextButton.styleFrom(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 16,
                                                        vertical: 8),
                                                    backgroundColor:
                                                        Colors.red[50],
                                                    shape:
                                                        RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              20),
                                                    ),
                                                  ),
                                                  onPressed: _isUpdating
                                                      ? null
                                                      : () =>
                                                          _handleStatusUpdate(
                                                              farmer,
                                                              'rejected'),
                                                  child: Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      Icon(Icons.close,
                                                          size: 16,
                                                          color:
                                                              Colors.red[700]),
                                                      const SizedBox(width: 4),
                                                      Text(
                                                        'Reject',
                                                        style: TextStyle(
                                                          color:
                                                              Colors.red[700],
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                // Approve button
                                                ElevatedButton(
                                                  style:
                                                      ElevatedButton.styleFrom(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 20,
                                                        vertical: 8),
                                                    backgroundColor:
                                                        Colors.green[600],
                                                    shape:
                                                        RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              20),
                                                    ),
                                                    elevation: 0,
                                                  ),
                                                  onPressed: _isUpdating
                                                      ? null
                                                      : () =>
                                                          _handleStatusUpdate(
                                                              farmer,
                                                              'approved'),
                                                  child: const Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      Icon(Icons.check,
                                                          size: 16,
                                                          color: Colors.white),
                                                      SizedBox(width: 4),
                                                      Text(
                                                        'Approve',
                                                        style: TextStyle(
                                                          color: Colors.white,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
          )
        ],
      ),
    );
  }
}

// ---------------- EMAIL PAGE ----------------
class EmailPage extends StatefulWidget {
  final String adminEmail;

  const EmailPage({Key? key, required this.adminEmail}) : super(key: key);

  @override
  _EmailPageState createState() => _EmailPageState();
}

class _EmailPageState extends State<EmailPage> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();
  final _aiPromptController = TextEditingController();
  
  // State for selected emails
  final Set<String> _selectedEmails = {};

  bool _isGeneratingEmail = false;
  bool _isAIMode = false;
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, dynamic>> _chatMessages = [];

  static const String _apiKey = 'YOUR_GEMINI_API_KEY'; // Replace with your key securely
  late final GenerativeModel _model;
  late final ChatSession _chat;

  @override
  void initState() {
    super.initState();
    _model = GenerativeModel(
      model: 'gemini-pro',
      apiKey: _apiKey,
    );
    _chat = _model.startChat();
    _addSystemMessage();
  }

  void _addSystemMessage() {
    _chatMessages.add({
      'role': 'system',
      'content': 'You are a helpful assistant that helps write professional emails. Generate concise, clear email content based on the user\'s prompts.',
    });
  }

  // --- AI and Message Handling Methods ---
  Future<void> _generateEmail() async {
    final prompt = _aiPromptController.text.trim();
    if (prompt.isEmpty) return;

    await _sendMessageToDeepSeek(prompt);
    _aiPromptController.clear();
  }

//     try {
//       // Check for disaster-related keywords
//       final disasterKeywords = ['flood', 'drought', 'cyclone', 'disaster', 'emergency', 'crisis', 'rain', 'storm'];
//       final hasDisasterKeyword = disasterKeywords.any((word) => prompt.contains(word));
      
//       String response;
      
//       if (hasDisasterKeyword) {
//         // Generate a professional disaster response email
//         response = '''Subject: Urgent: Disaster Relief Support for Affected Farmers

// Dear [Recipient's Name],

// I hope this message finds you well. I am writing to bring to your immediate attention the critical situation our farming community is currently facing due to [specific disaster].

// Key Concerns:
// - Widespread damage to crops and agricultural land
// - Immediate need for financial assistance and relief materials
// - Requirement for rehabilitation support for affected farmers
// - Urgent need for crop insurance claim processing

// Requested Support:
// 1. Immediate deployment of relief teams to assess the damage
// 2. Financial assistance for affected farmers
// 3. Provision of seeds and agricultural inputs for the next planting season
// 4. Temporary shelter and food supplies for displaced families
// 5. Expedited processing of insurance claims

// We would appreciate your prompt attention to this matter and request an emergency meeting to discuss immediate relief measures. Our team is available at your earliest convenience.

// Please let us know how we can collaborate to support our farming community during this challenging time.

// Sincerely,
// [Your Name]
// [Your Position]
// [Your Contact Information]''';
//       } else {
//         // Default response for other queries
//         response = 'Thank you for your message. Could you please provide more details about your request so I can assist you better?';
//       }
      
//       setState(() {
//         _chatMessages.add({'role': 'assistant', 'content': response});
//         _isGeneratingEmail = false;
//         _messageController.text = response; // Auto-fill the email form
//       });
//     } catch (e) {
//       setState(() {
//         _chatMessages.add({'role': 'assistant', 'content': 'Sorry, I encountered an error. Please try again.'});
//         _isGeneratingEmail = false;
//       });
//     }
//   }

  void _parseAndFillEmail(String emailContent) {
    final lines = emailContent.split('\n');
    String? subject;
    final body = StringBuffer();
    for (var line in lines) {
      if (line.startsWith('Subject:')) {
        subject = line.replaceFirst('Subject:', '').trim();
      } else if (!line.startsWith('To:') && !line.startsWith('From:')) {
        body.writeln(line);
      }
    }
    setState(() {
      _subjectController.text = subject ?? '';
      _messageController.text = body.toString().trim();
    });
  }

  void _addMessage(String role, String content) {
    setState(() {
      _chatMessages.add({'role': role, 'content': content});
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }
  
  // --- NEW: Method to show the filter sheet ---
  void _showFilterSheet() {
    // Create a local set to track selections within the modal
    final Set<String> tempSelectedEmails = Set<String>.from(_selectedEmails);
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        // Move state variables outside to maintain their values
        String? selectedState;
        String? selectedDistrict;
        String? selectedCity;
        String? selectedVillage;
        
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {

            // Initialize with current selections if they exist
            selectedState ??= _selectedEmails.isNotEmpty 
                ? _allFarmers.firstWhere((f) => _selectedEmails.contains(f.email), orElse: () => _allFarmers.first).state 
                : null;
                
            // Get unique values for dropdowns based on current selections
            final states = _allFarmers.map((f) => f.state).toSet().toList()..sort();
            
            // Filter districts based on selected state
            List<String> districts = [];
            if (selectedState != null) {
              districts = _allFarmers
                  .where((f) => f.state == selectedState)
                  .map((f) => f.district)
                  .toSet()
                  .toList()
                  ..sort();
                  
              // If we have a selected district that's not in the current state's districts, clear it
              if (selectedDistrict != null && !districts.contains(selectedDistrict)) {
                selectedDistrict = null;
                selectedCity = null;
                selectedVillage = null;
              }
            }
            
            // Filter cities based on selected district
            List<String> cities = [];
            if (selectedDistrict != null) {
              cities = _allFarmers
                  .where((f) => f.district == selectedDistrict)
                  .map((f) => f.city)
                  .toSet()
                  .toList()
                  ..sort();
                  
              // If we have a selected city that's not in the current district's cities, clear it
              if (selectedCity != null && !cities.contains(selectedCity)) {
                selectedCity = null;
                selectedVillage = null;
              }
            }
            
            // Filter villages based on selected city
            List<String> villages = [];
            if (selectedCity != null) {
              villages = _allFarmers
                  .where((f) => f.city == selectedCity)
                  .map((f) => f.village)
                  .toSet()
                  .toList()
                  ..sort();
                  
              // If we have a selected village that's not in the current city's villages, clear it
              if (selectedVillage != null && !villages.contains(selectedVillage)) {
                selectedVillage = null;
              }
            }
            
            // Filter farmers based on all selections
            List<Farmer> filteredFarmers = _allFarmers.where((farmer) {
              bool matches = true;
              if (selectedState != null) matches = matches && farmer.state == selectedState;
              if (selectedDistrict != null) matches = matches && farmer.district == selectedDistrict;
              if (selectedCity != null) matches = matches && farmer.city == selectedCity;
              if (selectedVillage != null) matches = matches && farmer.village == selectedVillage;
              return matches;
            }).toList();

            return DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.8,
              maxChildSize: 0.8,
              builder: (_, controller) => Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Filter Recipients', style: Theme.of(context).textTheme.headlineMedium),
                    const SizedBox(height: 16),
                    // State Dropdown
                    DropdownButtonFormField<String>(
                      value: selectedState,
                      decoration: InputDecoration(
                        labelText: 'State',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                      ),
                      hint: const Text('Select State'),
                      onChanged: (String? newValue) {
                        setModalState(() {
                          selectedState = newValue;
                          selectedDistrict = null;
                          selectedCity = null;
                          selectedVillage = null;
                        });
                      },
                      items: states.map<DropdownMenuItem<String>>((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value),
                        );
                      }).toList(),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // District Dropdown (only show if state is selected)
                    if (selectedState != null)
                      DropdownButtonFormField<String>(
                        value: selectedDistrict,
                        decoration: InputDecoration(
                          labelText: 'District',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                        ),
                        hint: const Text('Select District'),
                        onChanged: (String? newValue) {
                          setModalState(() {
                            selectedDistrict = newValue;
                            selectedCity = null;
                            selectedVillage = null;
                          });
                        },
                        items: districts.map<DropdownMenuItem<String>>((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value),
                          );
                        }).toList(),
                      ),
                    
                    if (selectedDistrict != null) const SizedBox(height: 16),
                    
                    // City Dropdown (only show if district is selected)
                    if (selectedDistrict != null)
                      DropdownButtonFormField<String>(
                        value: selectedCity,
                        decoration: InputDecoration(
                          labelText: 'City',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                        ),
                        hint: const Text('Select City'),
                        onChanged: (String? newValue) {
                          setModalState(() {
                            selectedCity = newValue;
                            selectedVillage = null;
                          });
                        },
                        items: cities.map<DropdownMenuItem<String>>((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value),
                          );
                        }).toList(),
                      ),
                    
                    if (selectedCity != null) const SizedBox(height: 16),
                    
                    // Village Dropdown (only show if city is selected)
                    if (selectedCity != null)
                      DropdownButtonFormField<String>(
                        value: selectedVillage,
                        decoration: InputDecoration(
                          labelText: 'Village',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                        ),
                        hint: const Text('Select Village'),
                        onChanged: (String? newValue) {
                          setModalState(() {
                            selectedVillage = newValue;
                          });
                        },
                        items: villages.map<DropdownMenuItem<String>>((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value),
                          );
                        }).toList(),
                      ),
                    const SizedBox(height: 16),
                    const Divider(),
                    // Farmers List
                    Expanded(
                      child: ListView(
                        controller: controller,
                        children: [
                          CheckboxListTile(
                            title: const Text('Select All', style: TextStyle(fontWeight: FontWeight.bold)),
                            value: filteredFarmers.isNotEmpty && 
                                   filteredFarmers.every((farmer) => tempSelectedEmails.contains(farmer.email)),
                            onChanged: (bool? value) {
                              setModalState(() {
                                if (value == true) {
                                  tempSelectedEmails.addAll(filteredFarmers.map((f) => f.email));
                                } else {
                                  tempSelectedEmails.removeWhere((email) => 
                                    filteredFarmers.any((farmer) => farmer.email == email)
                                  );
                                }
                              });
                            },
                            controlAffinity: ListTileControlAffinity.leading,
                          ),
                          const Divider(),
                          ...filteredFarmers.map((farmer) {
                            return CheckboxListTile(
                              title: Text(farmer.email),
                              value: tempSelectedEmails.contains(farmer.email),
                              onChanged: (bool? value) {
                                setModalState(() {
                                  if (value == true) {
                                    tempSelectedEmails.add(farmer.email);
                                  } else {
                                    tempSelectedEmails.remove(farmer.email);
                                  }
                                });
                              },
                              controlAffinity: ListTileControlAffinity.leading,
                            );
                          }).toList(),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
                      onPressed: () {
                        setState(() {
                           _selectedEmails.clear();
                           _selectedEmails.addAll(tempSelectedEmails);
                        });
                        Navigator.pop(context);
                      },
                      child: Text('Confirm (${tempSelectedEmails.length} Selected)'),
                    )
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _sendEmail() {
    if (_formKey.currentState!.validate() && _selectedEmails.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Sending email to ${_selectedEmails.length} recipients...')),
      );
      setState(() {
        _selectedEmails.clear();
        _subjectController.clear();
        _messageController.clear();
      });
    } else if (_selectedEmails.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one recipient.')),
      );
    }
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    _aiPromptController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
  
  // --- AI Chat Interface with DeepSeek API ---
  Future<void> _sendMessageToDeepSeek(String message) async {
    const apiKey = '37cc701d-6e56-4ced-b116-d8a482f16b7c'; // Replace with your actual API key
    final url = Uri.parse('https://api.sambanova.ai/v1/chat/completions');
    
    setState(() {
      _chatMessages.add({'role': 'user', 'content': message});
      _isGeneratingEmail = true;
    });

    try {
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $apiKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'stream': false,
          'model': 'DeepSeek-V3.1-Terminus',
          'messages': [
            {'role': 'system', 'content': 'You are a helpful assistant that helps write professional emails. Generate concise, clear email content based on the user\'s prompts.'},
            {'role': 'user', 'content': message},
          ],
        }),
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final aiResponse = responseData['choices'][0]['message']['content'];
        
        setState(() {
          _chatMessages.add({'role': 'assistant', 'content': aiResponse});
          _isGeneratingEmail = false;
        });
      } else {
        throw Exception('Failed to get response from DeepSeek API');
      }
    } catch (e) {
      setState(() {
        _chatMessages.add({'role': 'assistant', 'content': 'Sorry, I encountered an error. Please try again.'});
        _isGeneratingEmail = false;
      });
    }
  }

  List<Widget> _buildAIChatInterface() {
    return [
      Container(
        constraints: const BoxConstraints(minHeight: 200, maxHeight: 400),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(8.0),
                itemCount: _chatMessages.length,
                itemBuilder: (context, index) {
                  final message = _chatMessages[index];
                  if (message['role'] == 'system') return const SizedBox.shrink();
                  final isUser = message['role'] == 'user';
                  return Align(
                    alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 4.0),
                      padding: const EdgeInsets.all(12.0),
                      decoration: BoxDecoration(
                        color: isUser ? Colors.green[50] : Colors.grey[100],
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(message['content']),
                          if (!isUser) const SizedBox(height: 8),
                          if (!isUser) Align(
                            alignment: Alignment.centerRight,
                            child: InkWell(
                              onTap: () {
                                Clipboard.setData(ClipboardData(text: message['content']));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Response copied to clipboard')),
                                );
                              },
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: const [
                                  Icon(Icons.content_copy, size: 14, color: Colors.blue),
                                  SizedBox(width: 4),
                                  Text('Copy', style: TextStyle(fontSize: 12, color: Colors.blue)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            if (_isGeneratingEmail) const Padding(padding: EdgeInsets.all(8.0), child: CircularProgressIndicator()),
            Container(
              padding: const EdgeInsets.all(8.0),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                border: Border(top: BorderSide(color: Colors.grey[300]!)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _aiPromptController,
                      decoration: InputDecoration(
                        hintText: 'Describe the email you want to write...',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(20.0)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                      ),
                      onSubmitted: (_) => _generateEmail(),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.send, color: Colors.green),
                    onPressed: _isGeneratingEmail ? null : _generateEmail,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      if (_messageController.text.isNotEmpty)
        Text('Edit the generated email below or continue chatting with the AI.', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
      if (_messageController.text.isNotEmpty) const SizedBox(height: 16),
    ];
  }


  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Toggle Tabs (Unchanged)
            Container(
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.all(4),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _isAIMode = false),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: !_isAIMode ? Colors.white : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Send Email',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: !_isAIMode ? FontWeight.bold : FontWeight.normal,
                            color: !_isAIMode ? Colors.green[800] : Colors.grey[600],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _isAIMode = true),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: _isAIMode ? Colors.white : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.auto_awesome, size: 16, color: _isAIMode ? Colors.green[800] : Colors.grey[600]),
                            const SizedBox(width: 6),
                            Text('AI Assistant', style: TextStyle(fontWeight: _isAIMode ? FontWeight.bold : FontWeight.normal, color: _isAIMode ? Colors.green[800] : Colors.grey[600])),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            if (_isAIMode) ..._buildAIChatInterface(),

            if (!_isAIMode || _messageController.text.isNotEmpty) ...[
              // --- From Field (Select Senders) ---
              TextFormField(
                readOnly: true,
                onTap: _showFilterSheet,
                decoration: InputDecoration(
                  labelText: 'From',
                  hintText: _selectedEmails.isEmpty ? 'Select senders' : '${_selectedEmails.length} senders selected',
                  prefixIcon: const Icon(Icons.group_outlined, color: Colors.grey),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                ),
              ),
              const SizedBox(height: 8),

              // --- Chips for selected senders ---
              // if (_selectedEmails.isNotEmpty)
              //   Wrap(
              //     spacing: 6.0,
              //     runSpacing: 6.0,
              //     children: _selectedEmails.map((email) => Chip(
              //       label: Text(email),
              //       onDeleted: () => setState(() => _selectedEmails.remove(email)),
              //       deleteIconColor: Colors.red[400],
              //     )).toList(),
              //   ),

              // const SizedBox(height: 16),
              
              // --- To Field (Recipients) ---
              TextFormField(
                initialValue: '${widget.adminEmail}gov@gmail.com',
                readOnly: true,
                maxLines: null,
                decoration: InputDecoration(
                  labelText: 'To',
                  filled: true,
                  fillColor: Colors.grey[200],
                  prefixIcon: const Icon(Icons.mail_outline, color: Colors.grey),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _subjectController,
                decoration: InputDecoration(
                  labelText: 'Subject',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                ),
                validator: (value) => value == null || value.isEmpty ? 'Please enter a subject' : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _messageController,
                decoration: InputDecoration(
                  labelText: 'Message',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                ),
                maxLines: 8,
                validator: (value) => value == null || value.isEmpty ? 'Please enter your message' : null,
              ),
              const SizedBox(height: 24),
            ],

            ElevatedButton(
              onPressed: _sendEmail,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green[700],
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.0),
                ),
              ),
              child: const Text('Send Email', style: TextStyle(fontSize: 16, color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------- SETTINGS PAGE ----------------
class SettingsPage extends StatefulWidget {
  const SettingsPage({Key? key}) : super(key: key);

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _notificationsEnabled = true;
  bool _darkMode = false;
  String _selectedLanguage = 'English';
  final List<String> _languages = ['English', 'हिंदी', 'मराठी'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader('Appearance'),
            _buildSettingItem(
              icon: Icons.dark_mode,
              title: 'Dark Mode',
              trailing: Switch(
                value: _darkMode,
                onChanged: (value) {
                  setState(() {
                    _darkMode = value;
                    // TODO: Implement theme switching
                  });
                },
                activeColor: Colors.green[700],
              ),
            ),
            _buildSettingItem(
              icon: Icons.language,
              title: 'Language',
              trailing: DropdownButton<String>(
                value: _selectedLanguage,
                underline: const SizedBox(),
                items: _languages.map((String language) {
                  return DropdownMenuItem<String>(
                    value: language,
                    child: Text(language),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    setState(() {
                      _selectedLanguage = newValue;
                      // TODO: Implement language change
                    });
                  }
                },
              ),
            ),
            const SizedBox(height: 16),
            _buildSectionHeader('Notifications'),
            _buildSettingItem(
              icon: Icons.notifications_active,
              title: 'Enable Notifications',
              trailing: Switch(
                value: _notificationsEnabled,
                onChanged: (value) {
                  setState(() {
                    _notificationsEnabled = value;
                    // TODO: Save notification preference
                  });
                },
                activeColor: Colors.green[700],
              ),
            ),
            const SizedBox(height: 16),
            _buildSectionHeader('Account'),
            _buildSettingItem(
              icon: Icons.person,
              title: 'Edit Profile',
              onTap: () {
                // TODO: Navigate to edit profile
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Edit profile coming soon')),
                );
              },
            ),
            _buildSettingItem(
              icon: Icons.lock,
              title: 'Change Password',
              onTap: () {
                // TODO: Navigate to change password
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Change password coming soon')),
                );
              },
            ),
            const SizedBox(height: 24),
            Center(
              child: ElevatedButton.icon(
                icon: const Icon(Icons.logout),
                label: const Text('Logout'),
                onPressed: () async {
                  try {
                    // Clear all shared preferences
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.clear();

                    // Navigate to splash screen which will handle the auth flow
                    if (mounted) {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const NewAuthScreen()),
                        (route) => false,
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Error during logout')),
                      );
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[50],
                  foregroundColor: Colors.red,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.grey,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildSettingItem({
    required IconData icon,
    required String title,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 4.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: ListTile(
        leading: Icon(icon, color: Colors.green[700]),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
        trailing: trailing,
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        dense: true,
      ),
    );
  }
}
