/// App-wide configuration constants
class AppConfig {
  // API Configuration
  static const String apiBaseUrl = 'http://10.0.2.2:8000'; // Android emulator localhost
  static const String apiVersion = 'v1';
  
  // Firebase Configuration (from google-services.json)
  static const String firebaseProjectId = 'chillara-app';
  
  // App Information
  static const String appName = 'Chillara';
  static const String appVersion = '1.0.0';
  
  // Timeouts
  static const Duration apiTimeout = Duration(seconds: 30);
  static const Duration connectionTimeout = Duration(seconds: 15);
  
  // Cache
  static const Duration cacheValidDuration = Duration(hours: 1);
  
  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;
}
