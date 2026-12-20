import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config/api_config.dart';
import '../models/property.dart';

class ApiService {
  // Get saved authentication token
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  // Common request headers
  static Future<Map<String, String>> headers({
    bool authenticated = false,
  }) async {
    final result = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };

    if (authenticated) {
      final token = await getToken();

      if (token != null) {
        result['Authorization'] = 'Bearer $token';
      }
    }

    return result;
  }

  // Login
  static Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) async {
    final response = await http.post(
      Uri.parse(ApiConfig.login),
      headers: await headers(),
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      final prefs = await SharedPreferences.getInstance();

      await prefs.setString('token', data['token']);
      await prefs.setString('role', data['user']['role']);

      return data;
    }

    throw Exception(data['message'] ?? 'Login failed');
  }

  // Register
  static Future<Map<String, dynamic>> register(
    String name,
    String email,
    String phone,
    String role,
    String password,
  ) async {
    final response = await http.post(
      Uri.parse(ApiConfig.register),
      headers: await headers(),
      body: jsonEncode({
        'name': name,
        'email': email,
        'phone': phone,
        'role': role,
        'password': password,
        'password_confirmation': password,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 201) {
      final prefs = await SharedPreferences.getInstance();

      await prefs.setString('token', data['token']);
      await prefs.setString('role', data['user']['role']);

      return data;
    }

    throw Exception(data['message'] ?? 'Registration failed');
  }

  // Get all available properties
  static Future<List<Property>> getProperties() async {
    final response = await http.get(
      Uri.parse(ApiConfig.properties),
      headers: await headers(),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      final List items = data['data']['data'];

      return items.map((item) {
        return Property.fromJson(item);
      }).toList();
    }

    throw Exception('Failed to load properties');
  }

  // Get one property
  static Future<Property> getProperty(int id) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.properties}/$id'),
      headers: await headers(),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return Property.fromJson(data['data']);
    }

    throw Exception('Failed to load property');
  }

  // Get owner's properties
  static Future<List<Property>> getMyProperties() async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/my-properties'),
      headers: await headers(authenticated: true),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      final List items = data['data']['data'];

      return items.map((item) {
        return Property.fromJson(item);
      }).toList();
    }

    throw Exception(data['message'] ?? 'Failed to load your properties');
  }

  static Future<int> createProperty(
    Map<String, dynamic> property,
  ) async {
    final response = await http.post(
      Uri.parse(ApiConfig.properties),
      headers: await headers(authenticated: true),
      body: jsonEncode(property),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 201) {
      return data['data']['id'];
    }

    throw Exception(data['message'] ?? 'Failed to create property');
  }

  // Update a property
  static Future<void> updateProperty(
    int id,
    Map<String, dynamic> property,
  ) async {
    final response = await http.put(
      Uri.parse('${ApiConfig.properties}/$id'),
      headers: await headers(authenticated: true),
      body: jsonEncode(property),
    );

    if (response.statusCode != 200) {
      final data = jsonDecode(response.body);
      throw Exception(data['message'] ?? 'Failed to update property');
    }
  }

  // Delete a property
  static Future<void> deleteProperty(int id) async {
    final response = await http.delete(
      Uri.parse('${ApiConfig.properties}/$id'),
      headers: await headers(authenticated: true),
    );

    if (response.statusCode != 200) {
      final data = jsonDecode(response.body);
      throw Exception(data['message'] ?? 'Failed to delete property');
    }
  }

  // Logout
  static Future<void> logout() async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/logout'),
      headers: await headers(authenticated: true),
    );

    if (response.statusCode != 200) {
      throw Exception('Logout failed');
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('role');
  }

  static Future<void> uploadPropertyImages(
    int propertyId,
    List<String> imagePaths,
  ) async {
    final token = await getToken();

    final request = http.MultipartRequest(
      'POST',
      Uri.parse(
        '${ApiConfig.properties}/$propertyId/images',
      ),
    );

    request.headers['Accept'] = 'application/json';

    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }

    for (final path in imagePaths) {
      request.files.add(
        await http.MultipartFile.fromPath(
          'images[]',
          path,
        ),
      );
    }

    final streamedResponse = await request.send();

    final response = await http.Response.fromStream(
      streamedResponse,
    );

    if (response.statusCode != 201) {
      final data = jsonDecode(response.body);

      throw Exception(
        data['message'] ?? 'Image upload failed',
      );
    }
  }
}
