import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config/api_config.dart';

class AuthService {
  // Save token after successful login or registration
  Future<void> _saveAuthData(
    String token,
    Map<String, dynamic> user,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('auth_token', token);
    await prefs.setString('user_data', jsonEncode(user));
  }

  // Get saved token
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  // Get saved user information
  Future<Map<String, dynamic>?> getSavedUser() async {
    final prefs = await SharedPreferences.getInstance();

    final userData = prefs.getString('user_data');

    if (userData == null) {
      return null;
    }

    return jsonDecode(userData) as Map<String, dynamic>;
  }

  // Register new user
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    required String role,
    String? phone,
  }) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/register'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'name': name,
        'email': email,
        'phone': phone,
        'role': role,
        'password': password,
        'password_confirmation': passwordConfirmation,
      }),
    );

    final data = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode == 201 || response.statusCode == 200) {
      if (data['token'] != null && data['user'] != null) {
        await _saveAuthData(
          data['token'],
          Map<String, dynamic>.from(data['user']),
        );
      }

      return data;
    }

    throw Exception(
      data['message'] ?? 'Registration failed',
    );
  }

  // Login user
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/login'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    final data = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode == 200) {
      await _saveAuthData(
        data['token'],
        Map<String, dynamic>.from(data['user']),
      );

      return data;
    }

    throw Exception(
      data['message'] ?? 'Login failed',
    );
  }

  // Get currently authenticated user from Laravel
  Future<Map<String, dynamic>> getUser() async {
    final token = await getToken();

    if (token == null) {
      throw Exception('Please login first');
    }

    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/user'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final data = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode == 200) {
      return data;
    }

    throw Exception(
      data['message'] ?? 'Unable to retrieve user',
    );
  }

  // Logout user
  Future<void> logout() async {
    final token = await getToken();

    if (token != null) {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/logout'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode != 200) {
        throw Exception('Logout failed: ${response.body}');
      }
    }

    final prefs = await SharedPreferences.getInstance();

    await prefs.remove('auth_token');
    await prefs.remove('user_data');
  }

  // Check whether the user is logged in
  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }
}
