/// API-related constants
class ApiConstants {
  // Use 10.0.2.2 for Android Emulator (maps to host's localhost)
  // Use localhost for iOS Simulator or web
  // Use your machine's IP (e.g., 192.168.1.x) for physical devices
  static const String baseUrl = 'http://10.0.2.2:5050/api';
  
  static const String vitalsEndpoint = '/vitals';
  static const String vitalsBatchEndpoint = '/vitals/batch';
  static const String pendingLogsEndpoint = '/vitals/pending';
  static const String retryLogsEndpoint = '/vitals/retry';
  static const String analyticsEndpoint = '/vitals/analytics';
  
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  
  static const String contentType = 'application/json';
  static const String accept = 'application/json';
  
  static const Map<String, String> defaultHeaders = {
    'Content-Type': contentType,
    'Accept': accept,
  };
}
