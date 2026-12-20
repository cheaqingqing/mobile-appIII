class ApiConfig {
  // Android Emulator
  static const String baseUrl =
      'http://10.0.2.2:8000/api';

  // image storage URL
  static const String storageUrl =
      'http://10.0.2.2:8000/storage';

  static const String properties = '$baseUrl/properties';
  static const String login = '$baseUrl/login';
  static const String register = '$baseUrl/register';
}
