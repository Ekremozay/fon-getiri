class ApiConfig {
  static const String baseUrl = 'http://localhost:8000';

  static String get apiBase => baseUrl;

  static const Duration timeout = Duration(seconds: 30);
}
