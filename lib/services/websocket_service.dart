import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/status.dart' as status;

/// WebSocket Service
/// 
/// Handles WebSocket communication with the signaling server.
/// This service manages the connection to the backend for session coordination.
class WebSocketService extends ChangeNotifier {
  WebSocketChannel? _channel;
  StreamSubscription? _subscription;
  bool _isConnected = false;
  String? _error;
  String? _sessionId;
  String? _serverUrl;

  // Getters
  bool get isConnected => _isConnected;
  String? get error => _error;
  String? get sessionId => _sessionId;
  String? get serverUrl => _serverUrl;

  /// Connect to INKSense WebSocket server
  /// 
  /// This method establishes a WebSocket connection to the INKSense server.
  /// It handles connection setup and error handling according to INKSense protocol.
  Future<void> connect(String serverUrl, String sessionId) async {
    try {
      _error = null;
      _sessionId = sessionId;
      _serverUrl = serverUrl;
      
      // Create WebSocket connection
      _channel = WebSocketChannel.connect(Uri.parse(serverUrl));
      
      // Listen for messages
      _subscription = _channel!.stream.listen(
        _onMessage,
        onError: _onError,
        onDone: _onDone,
      );
      
      // Send connection request according to INKSense protocol
      await _sendMessage({
        'type': 'connection_request',
        'sessionId': sessionId,
        'timestamp': DateTime.now().toIso8601String(),
        'clientType': 'mobile',
      });
      
      _isConnected = true;
      notifyListeners();
      
      debugPrint('Connected to INKSense server: $serverUrl');
    } catch (e) {
      _error = 'Failed to connect to INKSense server: $e';
      _isConnected = false;
      notifyListeners();
      debugPrint('WebSocket connection error: $e');
    }
  }

  /// Handle incoming messages
  /// 
  /// This method processes incoming WebSocket messages from the INKSense server.
  /// It handles different message types according to INKSense protocol.
  void _onMessage(dynamic message) {
    try {
      final data = jsonDecode(message);
      final messageType = data['type'] as String?;
      
      debugPrint('Received INKSense message: $messageType');
      
      switch (messageType) {
        case 'connection_response':
          _handleConnectionResponse(data);
          break;
        case 'processing_status':
          _handleProcessingStatus(data);
          break;
        case 'results':
          _handleResults(data);
          break;
        case 'error':
          _handleError(data);
          break;
        case 'heartbeat':
          _handleHeartbeat(data);
          break;
        case 'image_data_request':
          _handleImageDataRequest(data);
          break;
        default:
          debugPrint('Unknown INKSense message type: $messageType');
      }
    } catch (e) {
      debugPrint('Error processing INKSense message: $e');
    }
  }

  /// Handle connection response
  /// 
  /// This method handles the connection response from the INKSense server.
  void _handleConnectionResponse(Map<String, dynamic> data) {
    final success = data['success'] as bool? ?? false;
    
    if (success) {
      _error = null;
      debugPrint('Successfully connected to INKSense session: $_sessionId');
    } else {
      _error = data['error'] as String? ?? 'Failed to connect to session';
      debugPrint('Failed to connect to INKSense session: $_error');
    }
    
    notifyListeners();
  }

  /// Handle processing status updates
  /// 
  /// This method handles processing status updates from the INKSense server.
  void _handleProcessingStatus(Map<String, dynamic> data) {
    final status = data['data']?['status'] as String? ?? 'unknown';
    final progress = data['data']?['progress'] as double? ?? 0.0;
    
    debugPrint('Processing status: $status (${(progress * 100).toInt()}%)');
    // You can emit this status to UI components
  }

  /// Handle results from AI processing
  /// 
  /// This method handles the final results from the INKSense AI processing pipeline.
  void _handleResults(Map<String, dynamic> data) {
    final results = data['data'] as Map<String, dynamic>?;
    if (results != null) {
      debugPrint('Received INKSense results: ${results.keys.join(', ')}');
      // Process and display results
    }
  }

  /// Handle errors from INKSense server
  /// 
  /// This method handles error messages from the INKSense server.
  void _handleError(Map<String, dynamic> data) {
    _error = data['message'] as String? ?? 'Unknown error occurred';
    notifyListeners();
    debugPrint('INKSense error: $_error');
  }

  /// Handle heartbeat messages
  /// 
  /// This method handles heartbeat messages to keep the connection alive.
  void _handleHeartbeat(Map<String, dynamic> data) {
    debugPrint('Received heartbeat from INKSense server');
    // Respond with heartbeat acknowledgment
    _sendMessage({
      'type': 'heartbeat_ack',
      'sessionId': _sessionId,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  /// Handle image data requests
  /// 
  /// This method handles requests for image data from the INKSense server.
  void _handleImageDataRequest(Map<String, dynamic> data) {
    debugPrint('Received image data request from INKSense server');
    // This would trigger the camera to capture and send image data
  }

  /// Handle WebSocket errors
  /// 
  /// This method handles WebSocket connection errors.
  void _onError(dynamic error) {
    _error = 'WebSocket error: $error';
    _isConnected = false;
    notifyListeners();
    debugPrint('WebSocket error: $error');
  }

  /// Handle WebSocket connection closed
  /// 
  /// This method handles WebSocket connection closure.
  void _onDone() {
    _isConnected = false;
    notifyListeners();
    debugPrint('WebSocket connection closed');
  }

  /// Send message to server
  /// 
  /// This method sends a message to the signaling server.
  Future<void> _sendMessage(Map<String, dynamic> message) async {
    if (_channel == null || !_isConnected) {
      throw Exception('WebSocket not connected');
    }
    
    try {
      _channel!.sink.add(jsonEncode(message));
      debugPrint('Sent message: ${message['type']}');
    } catch (e) {
      _error = 'Failed to send message: $e';
      notifyListeners();
      debugPrint('Send message error: $e');
    }
  }

  /// Send image data to INKSense server
  /// 
  /// This method sends image data to the INKSense server for processing.
  Future<void> sendImageData(String base64Image, {String? imageType}) async {
    await _sendMessage({
      'type': 'image_data',
      'sessionId': _sessionId,
      'data': {
        'image': base64Image,
        'imageType': imageType ?? 'jpeg',
        'timestamp': DateTime.now().toIso8601String(),
      },
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  /// Send processing status update
  /// 
  /// This method sends processing status updates to the INKSense server.
  Future<void> sendProcessingStatus(String status, double progress) async {
    await _sendMessage({
      'type': 'processing_status',
      'sessionId': _sessionId,
      'data': {
        'status': status,
        'progress': progress,
      },
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  /// Send heartbeat acknowledgment
  /// 
  /// This method sends heartbeat acknowledgment to keep the connection alive.
  Future<void> sendHeartbeatAck() async {
    await _sendMessage({
      'type': 'heartbeat_ack',
      'sessionId': _sessionId,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  /// Disconnect from server
  /// 
  /// This method disconnects from the signaling server and cleans up resources.
  Future<void> disconnect() async {
    try {
      if (_channel != null) {
        await _channel!.sink.close(status.goingAway);
        _channel = null;
      }
      
      await _subscription?.cancel();
      _subscription = null;
      
      _isConnected = false;
      _sessionId = null;
      _serverUrl = null;
      _error = null;
      
      notifyListeners();
      debugPrint('Disconnected from signaling server');
    } catch (e) {
      _error = 'Failed to disconnect: $e';
      notifyListeners();
      debugPrint('Disconnect error: $e');
    }
  }

  /// Get connection status
  /// 
  /// Returns a human-readable connection status string.
  String getConnectionStatus() {
    if (_error != null) {
      return 'Error: $_error';
    }
    
    if (_isConnected) {
      return 'Connected to Session $_sessionId';
    }
    
    return 'Disconnected';
  }

  /// Dispose WebSocket resources
  /// 
  /// This method properly disposes of WebSocket resources to prevent memory leaks.
  @override
  void dispose() {
    disconnect();
    super.dispose();
  }
}
