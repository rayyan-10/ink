import 'dart:convert';

/// QR Code Generator Utility
/// 
/// This utility class provides methods to generate test QR codes
/// for development and testing purposes.
class QRGenerator {
  /// Generate a test session QR code
  /// 
  /// This method generates a QR code with test session information.
  /// It's useful for testing the app without a real backend.
  static String generateTestSessionQR({
    String sessionId = 'test_session_123',
    String serverUrl = 'wss://localhost:8080',
  }) {
    final sessionData = {
      'session_id': sessionId,
      'server_url': serverUrl,
      'type': 'test',
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };
    
    return jsonEncode(sessionData);
  }
  
  /// Generate a simple session ID QR code
  /// 
  /// This method generates a simple QR code with just the session ID.
  static String generateSimpleSessionQR(String sessionId) {
    return 'session_$sessionId';
  }
  
  /// Generate a URL format QR code
  /// 
  /// This method generates a QR code in URL format.
  static String generateURLSessionQR({
    String sessionId = 'test_session_123',
    String baseUrl = 'https://example.com',
  }) {
    return '$baseUrl/session/$sessionId';
  }
  
  /// Get test QR code data for development
  /// 
  /// This method returns various test QR code formats for development.
  static Map<String, String> getTestQRCodes() {
    return {
      'Simple Session ID': generateSimpleSessionQR('dev_test_001'),
      'URL Format': generateURLSessionQR(
        sessionId: 'dev_test_002',
        baseUrl: 'https://inksense.example.com',
      ),
      'JSON Format': generateTestSessionQR(
        sessionId: 'dev_test_003',
        serverUrl: 'wss://inksense.example.com:8080',
      ),
    };
  }
}
