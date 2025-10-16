import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  // IMPORTANT: Use 10.0.2.2 for Android Emulator to connect to localhost on your computer.
  // For a physical device, use your computer's local IP address (e.g., http://192.168.1.10:5000).
  // Base URLs
  // Base URLs - using 10.0.2.2 for Android emulator
  // static const String _baseUrl = 'https://farmer-app-backend.vercel.app/api';
  static const String _baseUrl = 'http://192.168.43.43:5000/api';

  static const String _usersUrl = '$_baseUrl/users';
  static const String farmersUrl = '$_baseUrl/farmers';
  static const Duration timeoutDuration = Duration(seconds: 30); // Increased from 10 to 30 seconds

  // Signup User
  Future<Map<String, dynamic>> signup({
    required String name,
    required String phone,
    required String password,
    required String role,
  }) async {
    print('Signing up with role: $role'); // Debug log
    try {
      print('Attempting to sign up with: $name, $phone');

      final response = await http
          .post(
            Uri.parse('$_usersUrl/signup'),
            headers: <String, String>{
              'Content-Type': 'application/json; charset=UTF-8',
            },
            body: jsonEncode({
              'name': name,
              'phone': phone,
              'password': password,
              'role': role,
              'selected_language': 'en', // Add default language
            }),
          )
          .timeout(const Duration(seconds: 10));

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');
      print('Request body sent: {'
          '"name": "$name", '
          '"phone": "$phone", '
          '"password": "******", '
          '"role": "$role", '
          '"selected_language": "en"'
          '}');

      final responseBody = jsonDecode(response.body);

      if (response.statusCode == 201) {
        // Save user ID to SharedPreferences
        final userId = responseBody['userId']?.toString();
        if (userId != null) {
          print('Saving new user ID to SharedPreferences: $userId');
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('userId', userId);
        }
        
        return {
          'success': true,
          'message': responseBody['message'] ?? 'Registration successful',
          'userId': userId
        };
      } else {
        return {
          'success': false,
          'message': responseBody['message'] ??
              'Registration failed. Please try again.'
        };
      }
    } catch (e) {
      print('Error during signup: $e');
      return {
        'success': false,
        'message':
            'Could not connect to the server. Please check your internet connection.'
      };
    }
  }

  // Save login data to SharedPreferences atomically
  Future<void> saveLoginData(String userId, String token) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Save all data in a batch operation
      await prefs.setString('userId', userId);
      await prefs.setString('token', token);
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      await prefs.setInt('loginTimestamp', timestamp);
      
      // Verify all data was saved
      final savedUserId = prefs.getString('userId');
      final savedToken = prefs.getString('token');
      final savedTimestamp = prefs.getInt('loginTimestamp');
      
      if (savedUserId == userId && savedToken == token && savedTimestamp == timestamp) {
        print('✅ Session data saved successfully for user: $userId');
        print('   - Token: ${token.substring(0, 10)}...');
        print('   - Timestamp: $timestamp');
      } else {
        print('❌ Failed to verify saved session data');
        print('   - User ID: ${savedUserId == userId ? '✅' : '❌'}');
        print('   - Token: ${savedToken != null ? '✅' : '❌'}');
        print('   - Timestamp: ${savedTimestamp != null ? '✅' : '❌'}');
        throw Exception('Failed to verify saved session data');
      }
    } catch (e) {
      print('❌ Error saving session data: $e');
      // Clear any partial data
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('userId');
      await prefs.remove('token');
      await prefs.remove('loginTimestamp');
      rethrow;
    }
  }

  // Check if user session is valid (within 7 days)
  Future<bool> isSessionValid() async {
    try {
      print('🔍 Starting session validation...');
      final prefs = await SharedPreferences.getInstance();
      
      // Get all keys for debugging
      final allKeys = prefs.getKeys();
      print('🔑 All stored keys: $allKeys');
      
      // Check if we have the required session data
      final userId = prefs.getString('userId');
      final token = prefs.getString('token');
      final loginTimestamp = prefs.getInt('loginTimestamp');
      
      // Debug print all values
      print('📋 Session data check:');
      print('   - User ID: ${userId ?? '❌ NULL'}');
      print('   - Token: ${token != null ? '✅ Exists (${token.length} chars)' : '❌ NULL'}');
      print('   - Timestamp: $loginTimestamp');
      
      if (userId == null || token == null || loginTimestamp == null) {
        print('❌ Session validation failed: Missing required session data');
        print('   - User ID missing: ${userId == null}');
        print('   - Token missing: ${token == null}');
        print('   - Timestamp missing: ${loginTimestamp == null}');
        return false;
      }
      
      // Check if session is within 7 days
      final loginTime = DateTime.fromMillisecondsSinceEpoch(loginTimestamp);
      final currentTime = DateTime.now();
      final difference = currentTime.difference(loginTime);
      final isValid = difference.inDays < 7;
      
      print('📅 Session age check:');
      print('   - Login time: $loginTime');
      print('   - Current time: $currentTime');
      print('   - Session age: ${difference.inDays} days, ${difference.inHours % 24} hours');
      print('   - Session valid: $isValid');
      
      if (!isValid) {
        print('❌ Session expired: More than 7 days old');
      }
      
      return isValid;
    } catch (e) {
      print('❌ Error validating session: $e');
      return false;
    }
  }

  // Get current user ID if logged in and session is valid
  Future<String?> getCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    if (await isSessionValid()) {
      return prefs.getString('userId');
    }
    return null;
  }

  // Login User
  Future<Map<String, dynamic>> login({
    required String phone,
    required String password,
  }) async {
    try {
      print('Attempting to login with phone: $phone');

      final response = await http
          .post(
            Uri.parse('$_usersUrl/login'),
            headers: <String, String>{
              'Content-Type': 'application/json; charset=UTF-8',
            },
            body: jsonEncode(<String, String>{
              'phone': phone,
              'password': password,
            }),
          )
          .timeout(timeoutDuration);

      print('Login response status: ${response.statusCode}');
      print('Login response body: ${response.body}');

      final responseBody = jsonDecode(response.body);
      print('Parsed response body: $responseBody');
      print('Response keys: ${responseBody.keys.toList()}');
      
      // Get role from response, checking both root level and nested in user object
      dynamic userRole = 'farmer';
      if (responseBody['user'] != null && responseBody['user'] is Map) {
        print('User object: ${responseBody['user']}');
        userRole = responseBody['user']['role']?.toString().toLowerCase() ?? 'farmer';
        print('User role from user object: $userRole');
      } else if (responseBody['role'] != null) {
        userRole = responseBody['role'].toString().toLowerCase();
        print('User role from root: $userRole');
      }
      
      print('Final determined role: $userRole');

      if (response.statusCode == 200) {
        final userId = responseBody['userId']?.toString() ?? 
                      (responseBody['user']?['id']?.toString() ?? 
                      responseBody['user']?['_id']?.toString());
                      
        final token = responseBody['token'] ?? responseBody['accessToken'];
        
        print('Extracted userId: $userId');
        print('Extracted token: $token');
        
        if (userId != null && token != null) {
          // Save login data including timestamp and role
          await saveLoginData(userId, token);
          
          // Save user role to shared preferences
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('userRole', userRole);
          print('Saved user role: $userRole');
          
          return {
            'success': true,
            'message': 'Login successful',
            'user': {
              'id': userId,
              'phone': phone,
              'role': userRole,
            },
            'token': token,
            'role': userRole,
          };
        } else {
          print('Warning: User ID or token is null');
          print('User ID: $userId');
          print('Token exists: ${token != null}');
          
          return {
            'success': false,
            'message': 'Login failed: Missing user ID or token',
          };
        }
      } else {
        return {
          'success': false,
          'message': responseBody['message'] ??
              'Invalid phone or password. Please try again.'
        };
      }
    } catch (e) {
      print('Error during login: $e');
      return {
        'success': false,
        'message': 'Failed to login. Please check your connection and try again.'
      };
    }
  }

  // Get user by ID
  Future<Map<String, dynamic>?> getUserById(String userId) async {
    try {
      final response = await http.get(
        Uri.parse('$_usersUrl/$userId'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(timeoutDuration);

      print('Get user by ID response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        final responseBody = jsonDecode(response.body);
        if (responseBody is Map && responseBody['user'] != null) {
          return responseBody['user'];
        }
      }
      return null;
    } catch (e) {
      print('Error getting user by ID: $e');
      return null;
    }
  }

  // Fetch all farmers
  Future<List<Map<String, dynamic>>> fetchFarmers() async {
    try {
      final url = '${AuthService.farmersUrl}/fetch_farmer_info';
      print('Fetching farmers from: $url');
      final response = await http.get(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      print('Fetch farmers response status: ${response.statusCode}');
      print('Fetch farmers response body: ${response.body}');

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Failed to load farmers: ${response.statusCode}');
      }
    } catch (e) {
      print('Error in fetchFarmers: $e');
      rethrow;
    }
  }

  // Fetch farmer info by user ID
  Future<Map<String, dynamic>?> fetchFarmerInfoByUserId(String userId) async {
    try {
      final url = '${AuthService.farmersUrl}/fetch_farmer_info';
      print('🔍 Fetching farmer info for user: $userId');
      print('🌐 Sending request to: $url');
      
      final response = await http.get(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      print('✅ Response status: ${response.statusCode}');
      print('📦 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        print('📊 Found ${data.length} farmer records');
        
        if (data.isEmpty) {
          print('⚠️ No farmer records found in the response');
          return null;
        }
        
        print('🔍 Looking for user with ID: $userId');
        final farmer = data.firstWhere(
          (farmer) {
            final farmerUserId = farmer['user_id']?.toString() ?? farmer['id']?.toString();
            final match = farmerUserId == userId;
            if (match) {
              print('🎯 Found matching farmer record: ${farmer['farmer_name'] ?? farmer['name']} (ID: $farmerUserId)');
            }
            return match;
          },
          orElse: () {
            print('❌ No matching farmer found for user ID: $userId');
            print('Available user IDs in response: ${data.map((f) => f['user_id']?.toString() ?? f['id']?.toString()).toList()}');
            return null;
          },
        );
        return farmer;
      } else {
        throw Exception('Failed to load farmer info: ${response.statusCode}');
      }
    } catch (e) {
      print('Error in fetchFarmerInfoByUserId: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> updateFarmerStatus(String farmerId, String status, {int maxRetries = 3}) async {
    int attempt = 0;
    const retryDelay = Duration(seconds: 2);
    
    while (true) {
      try {
        attempt++;
        print('Updating status for farmer $farmerId to $status (Attempt $attempt)');
        
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString('token');
        
        if (token == null) {
          throw Exception('No authentication token found');
        }

        final response = await http.put(
          Uri.parse('$farmersUrl/update_status/$farmerId'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({'status': status}),
        ).timeout(timeoutDuration);

        print('Update status response: ${response.statusCode} - ${response.body}');
        final responseData = jsonDecode(response.body);
        
        if (response.statusCode == 200) {
          return {'success': true, 'message': responseData['message']};
        } else if (response.statusCode >= 500 && attempt < maxRetries) {
          // If server error, retry after delay
          await Future.delayed(retryDelay * attempt);
          continue;
        } else {
          throw Exception(responseData['message'] ?? 'Failed to update status');
        }
      } on TimeoutException catch (_) {
        if (attempt < maxRetries) {
          print('Request timed out, retrying... (Attempt $attempt of $maxRetries)');
          await Future.delayed(retryDelay * attempt);
          continue;
        }
        rethrow;
      } catch (e) {
        if (attempt < maxRetries && e is! FormatException) {
          print('Error occurred, retrying... (Attempt $attempt of $maxRetries): $e');
          await Future.delayed(retryDelay * attempt);
          continue;
        }
        print('Error updating farmer status: $e');
        rethrow;
      }
    }
  }

  // Add this method inside the AuthService class

  Future<void> sendWhatsAppNotification({
    required String number,
    required String message,
  }) async {
    try {
      // Use the same base URL as your other services
      const String url = '$_baseUrl/whatsapp/send';
      print('Sending WhatsApp notification to: $number');

      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode({
          'number': number,
          'message': message,
        }),
      ).timeout(const Duration(seconds: 20)); // Longer timeout for this request

      if (response.statusCode == 200) {
        print('✅ WhatsApp notification request sent successfully.');
      } else {
        print('❌ Failed to send WhatsApp notification: ${response.body}');
        // Silently fail for now, but you could handle this error more gracefully
      }
    } catch (e) {
      print('❌ Error sending WhatsApp notification request: $e');
    }
  }

  // Logout user
  Future<void> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('userData');
      await prefs.remove('loginTimestamp');
      await prefs.remove('token');
      await prefs.remove('userId');
      print('✅ User logged out successfully');
    } catch (e) {
      print('❌ Error during logout: $e');
      rethrow;
    }
  }

  // Add Farmer Information
  Future<Map<String, dynamic>> addFarmerInfo({
    required String userId,
    required Map<String, dynamic> farmerData,
    String? token,
  }) async {
    try {
      print('Attempting to add farmer info for user: $userId');

      final response = await http
          .post(
            Uri.parse('${AuthService.farmersUrl}/add_farmer_info'),
            headers: <String, String>{
              'Content-Type': 'application/json; charset=UTF-8',
              if (token != null) 'Authorization': 'Bearer $token',
            },
            body: jsonEncode({
              'userId': userId,
              ...farmerData,
            }),
          )
          .timeout(const Duration(seconds: 10));

      print('Add farmer info response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      final responseBody = jsonDecode(response.body);

      if (response.statusCode == 201) {
        return {
          'success': true,
          'message':
              responseBody['message'] ?? 'Farmer information added successfully',
          'farmer': responseBody['farmer'],
        };
      } else {
        return {
          'success': false,
          'message':
              responseBody['message'] ?? 'Failed to add farmer information',
        };
      }
    } catch (e) {
      print('Error adding farmer information: $e');
      return {
        'success': false,
        'message':
            'Could not connect to the server. Please check your internet connection.',
      };
    }
  }
}