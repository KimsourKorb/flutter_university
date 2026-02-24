class ApiConfig {
  // For iOS Simulator on same Mac - use localhost
  static const String baseUrl = 'http://localhost:8000/api/v1';
  
  // For real device - use your Mac's IP
  // static const String baseUrl = 'http://10.1.93.187:8000/api/v1';
  
  // For Android Emulator - use special address
  // static const String baseUrl = 'http://10.0.2.2:8000/api/v1';
  
  static const Duration timeout = Duration(seconds: 30);
  
  static void printConfig() {
    print('📡 API Base URL: $baseUrl');
  }
}