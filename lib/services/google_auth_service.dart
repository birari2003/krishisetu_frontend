import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/google_sign_in_config.dart';

class GoogleAuthService {
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    clientId: GoogleSignInConfig.clientId,
    scopes: GoogleSignInConfig.scopes,
  );

  // Start the Google Sign-In flow
  Future<Map<String, dynamic>> signInWithGoogle() async {
    try {
      // For Android, use Google Sign-In package
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        return {'success': false, 'message': 'Sign in was canceled'};
      }
      
      // Get the authentication tokens
      final GoogleSignInAuthentication googleAuth = 
          await googleUser.authentication;
      
      // Get additional user info
      final userInfo = await _getUserInfo(googleAuth.accessToken ?? '');
      
      // Save tokens and user info
      await _saveTokens(
        accessToken: googleAuth.accessToken ?? '',
        refreshToken: googleAuth.idToken ?? '',
        userInfo: userInfo ?? {
          'id': googleUser.id,
          'name': googleUser.displayName,
          'email': googleUser.email,
          'photoUrl': googleUser.photoUrl,
        },
      );
      
      return {
        'success': true,
        'token': googleAuth.accessToken,
        'user': userInfo ?? {
          'id': googleUser.id,
          'name': googleUser.displayName,
          'email': googleUser.email,
          'photoUrl': googleUser.photoUrl,
        }
      };

    
    } catch (e) {
      debugPrint('Google Sign In Error: $e');
      return {
        'success': false,
        'message': 'Error during sign in: ${e.toString()}',
      };
    }
  }

  // Get user info from Google
  Future<Map<String, dynamic>?> _getUserInfo(String accessToken) async {
    final response = await http.get(
      Uri.parse('https://www.googleapis.com/oauth2/v3/userinfo'),
      headers: {'Authorization': 'Bearer $accessToken'},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    return null;
  }

  // Save tokens and user info to local storage
  Future<void> _saveTokens({
    required String accessToken,
    required String refreshToken,
    required Map<String, dynamic> userInfo,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('google_access_token', accessToken);
    await prefs.setString('google_refresh_token', refreshToken);
    await prefs.setString('google_user_info', jsonEncode(userInfo));
  }


  // Check if user is already authenticated
  static Future<bool> isAuthenticated() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('google_refresh_token') != null;
  }

  // Get stored tokens
  static Future<Map<String, String>?> getStoredTokens() async {
    final prefs = await SharedPreferences.getInstance();
    final refreshToken = prefs.getString('google_refresh_token');
    final accessToken = prefs.getString('google_access_token');

    if (refreshToken == null || accessToken == null) {
      return null;
    }

    return {
      'access_token': accessToken,
      'refresh_token': refreshToken,
    };
  }

  // Sign out
  static Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('google_access_token');
    await prefs.remove('google_refresh_token');
    await prefs.remove('google_user_info');
  }
}
