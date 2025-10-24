import 'package:flutter/foundation.dart';

/// App State Provider
/// 
/// Manages the overall application state and coordinates between different services.
/// This provider handles the main app flow and state transitions.
class AppStateProvider extends ChangeNotifier {
  AppState _currentState = AppState.initial;
  String? _currentSessionId;
  String? _error;
  bool _isLoading = false;

  // Getters
  AppState get currentState => _currentState;
  String? get currentSessionId => _currentSessionId;
  String? get error => _error;
  bool get isLoading => _isLoading;

  /// Set loading state
  /// 
  /// This method sets the loading state and notifies listeners.
  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  /// Set error state
  /// 
  /// This method sets the error state and notifies listeners.
  void setError(String? error) {
    _error = error;
    notifyListeners();
  }

  /// Clear error state
  /// 
  /// This method clears the error state and notifies listeners.
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Set current session ID
  /// 
  /// This method sets the current session ID and notifies listeners.
  void setSessionId(String? sessionId) {
    _currentSessionId = sessionId;
    notifyListeners();
  }

  /// Update app state
  /// 
  /// This method updates the app state and notifies listeners.
  void updateState(AppState newState) {
    _currentState = newState;
    notifyListeners();
    debugPrint('App state updated to: $newState');
  }

  /// Start QR scanning
  /// 
  /// This method transitions to the QR scanning state.
  void startQRScanning() {
    clearError();
    updateState(AppState.scanningQR);
    debugPrint('Started QR scanning');
  }

  /// QR scan successful
  /// 
  /// This method handles successful QR code scanning and extracts session info.
  void onQRScanSuccess(String sessionId) {
    _currentSessionId = sessionId;
    updateState(AppState.qrScanned);
    debugPrint('QR scan successful: $sessionId');
  }

  /// Start camera streaming
  /// 
  /// This method transitions to the camera streaming state.
  void startCameraStreaming() {
    clearError();
    updateState(AppState.streaming);
    debugPrint('Started camera streaming');
  }

  /// Stop streaming and disconnect
  /// 
  /// This method stops streaming and returns to the initial state.
  void stopStreaming() {
    _currentSessionId = null;
    updateState(AppState.initial);
    clearError();
    debugPrint('Stopped streaming');
  }

  /// Handle error
  /// 
  /// This method handles errors and updates the app state accordingly.
  void handleError(String error) {
    setError(error);
    updateState(AppState.error);
    debugPrint('Error occurred: $error');
  }

  /// Reset to initial state
  /// 
  /// This method resets the app to its initial state.
  void reset() {
    _currentState = AppState.initial;
    _currentSessionId = null;
    _error = null;
    _isLoading = false;
    notifyListeners();
    debugPrint('App state reset to initial');
  }

  /// Get current state description
  /// 
  /// Returns a human-readable description of the current app state.
  String getStateDescription() {
    switch (_currentState) {
      case AppState.initial:
        return 'Ready to scan QR code';
      case AppState.scanningQR:
        return 'Scanning QR code...';
      case AppState.qrScanned:
        return 'QR code scanned successfully';
      case AppState.streaming:
        return 'Streaming to session $_currentSessionId';
      case AppState.error:
        return 'Error: $_error';
    }
  }

  /// Check if can start streaming
  /// 
  /// Returns true if the app is in a state where streaming can be started.
  bool canStartStreaming() {
    return _currentState == AppState.qrScanned && _currentSessionId != null;
  }

  /// Check if can scan QR
  /// 
  /// Returns true if the app is in a state where QR scanning can be started.
  bool canScanQR() {
    return _currentState == AppState.initial || _currentState == AppState.error;
  }

  /// Check if is streaming
  /// 
  /// Returns true if the app is currently streaming.
  bool isStreaming() {
    return _currentState == AppState.streaming;
  }
}

/// App State Enum
/// 
/// Defines the different states the app can be in.
enum AppState {
  initial,      // App started, ready to scan QR
  scanningQR,   // Currently scanning QR code
  qrScanned,    // QR code scanned successfully
  streaming,    // Currently streaming camera feed
  error,        // Error state
}
