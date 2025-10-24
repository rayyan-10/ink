import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// QR Scanner Service
/// 
/// Handles QR code scanning functionality for session connection.
/// This service manages the QR code scanner and extracts session information.
class QRScannerService extends ChangeNotifier {
  MobileScannerController? _controller;
  bool _isScanning = false;
  String? _lastScannedCode;
  String? _error;

  // Getters
  MobileScannerController? get controller => _controller;
  bool get isScanning => _isScanning;
  String? get lastScannedCode => _lastScannedCode;
  String? get error => _error;

  /// Initialize QR scanner
  /// 
  /// This method initializes the QR code scanner with proper configuration.
  /// It sets up the scanner to detect QR codes containing session information.
  void initialize() {
    _controller = MobileScannerController();
    _isScanning = true;
    _error = null;
    
    notifyListeners();
    debugPrint('QR Scanner initialized');
  }

  /// Handle QR code scan events
  /// 
  /// This method processes scanned QR codes and extracts session information.
  /// It validates the QR code format and extracts the session ID or URL.
  void onQRCodeScanned(BarcodeCapture capture) {
    if (!_isScanning) return;

    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;

    final scannedData = barcodes.first.rawValue;
    debugPrint('QR Code scanned: $scannedData');

    // Validate and process the scanned data
    final sessionInfo = _extractSessionInfo(scannedData);
    
    if (sessionInfo != null) {
      _lastScannedCode = scannedData;
      _error = null;
      _isScanning = false;
      notifyListeners();
      debugPrint('Valid session info extracted: $sessionInfo');
    } else {
      _error = 'Invalid QR code format. Please scan a valid session QR code.';
      notifyListeners();
      debugPrint('Invalid QR code format: $scannedData');
    }
  }

  /// Extract session information from QR code
  /// 
  /// This method validates and extracts session information from the scanned QR code.
  /// It supports multiple formats:
  /// - Direct session ID: "session_abc123"
  /// - URL with session ID: "https://example.com/session/abc123"
  /// - JSON format: '{"session_id": "abc123", "server_url": "wss://example.com"}'
  Map<String, String>? _extractSessionInfo(String? qrData) {
    if (qrData == null || qrData.isEmpty) {
      return null;
    }

    try {
      // Try to parse as JSON first
      if (qrData.startsWith('{') && qrData.endsWith('}')) {
        return _parseJsonSessionInfo(qrData);
      }
      
      // Try to extract from URL (including inksense:// protocol)
      if (qrData.startsWith('http') || qrData.startsWith('inksense://')) {
        return _parseUrlSessionInfo(qrData);
      }
      
      // Try direct session ID format
      if (qrData.startsWith('session_')) {
        return {
          'session_id': qrData,
          'type': 'direct',
        };
      }
      
      // Try simple session ID (alphanumeric)
      if (RegExp(r'^[a-zA-Z0-9_-]+$').hasMatch(qrData)) {
        return {
          'session_id': qrData,
          'type': 'simple',
        };
      }
      
      return null;
    } catch (e) {
      debugPrint('Error parsing QR code: $e');
      return null;
    }
  }

  /// Parse JSON format session info
  /// 
  /// Example: '{"session_id": "abc123", "server_url": "wss://example.com"}'
  Map<String, String>? _parseJsonSessionInfo(String jsonData) {
    try {
      // Simple JSON parsing (in production, use dart:convert)
      final cleanJson = jsonData.replaceAll('"', '').replaceAll('{', '').replaceAll('}', '');
      final pairs = cleanJson.split(',');
      
      final result = <String, String>{'type': 'json'};
      
      for (final pair in pairs) {
        final keyValue = pair.split(':');
        if (keyValue.length == 2) {
          result[keyValue[0].trim()] = keyValue[1].trim();
        }
      }
      
      if (result.containsKey('session_id')) {
        return result;
      }
      
      return null;
    } catch (e) {
      debugPrint('Error parsing JSON session info: $e');
      return null;
    }
  }

  /// Parse URL format session info
  /// 
  /// Example: "https://example.com/session/abc123" or "inksense://session/abc123"
  Map<String, String>? _parseUrlSessionInfo(String url) {
    try {
      final uri = Uri.parse(url);
      
      // Handle inksense://session/{sessionId} format
      if (uri.scheme == 'inksense' && uri.host == 'session') {
        final sessionId = uri.pathSegments.isNotEmpty ? uri.pathSegments.first : null;
        if (sessionId != null) {
          return {
            'session_id': sessionId,
            'server_url': 'inksense://session',
            'type': 'inksense',
          };
        }
      }
      
      // Handle regular HTTP URLs
      final pathSegments = uri.pathSegments;
      
      // Look for session ID in path segments
      for (int i = 0; i < pathSegments.length - 1; i++) {
        if (pathSegments[i] == 'session' && i + 1 < pathSegments.length) {
          return {
            'session_id': pathSegments[i + 1],
            'server_url': '${uri.scheme}://${uri.host}:${uri.port}',
            'type': 'url',
          };
        }
      }
      
      return null;
    } catch (e) {
      debugPrint('Error parsing URL session info: $e');
      return null;
    }
  }

  /// Get extracted session information
  /// 
  /// Returns the last successfully scanned session information.
  Map<String, String>? getSessionInfo() {
    if (_lastScannedCode == null) return null;
    return _extractSessionInfo(_lastScannedCode);
  }

  /// Reset scanner state
  /// 
  /// This method resets the scanner state for a new scan.
  void reset() {
    _lastScannedCode = null;
    _error = null;
    _isScanning = true;
    notifyListeners();
    debugPrint('QR Scanner reset');
  }

  /// Stop scanning
  /// 
  /// This method stops the QR code scanning process.
  void stopScanning() {
    _isScanning = false;
    notifyListeners();
    debugPrint('QR Scanner stopped');
  }

  /// Dispose scanner resources
  /// 
  /// This method properly disposes of scanner resources.
  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }
}