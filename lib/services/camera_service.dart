import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';

/// Camera Service
/// 
/// Handles camera initialization, preview, and streaming functionality.
/// This service manages the device's rear camera for live video capture.
class CameraService extends ChangeNotifier {
  CameraController? _controller;
  List<CameraDescription>? _cameras;
  bool _isInitialized = false;
  bool _isStreaming = false;
  String? _error;

  // Getters
  CameraController? get controller => _controller;
  bool get isInitialized => _isInitialized;
  bool get isStreaming => _isStreaming;
  String? get error => _error;
  List<CameraDescription>? get cameras => _cameras;

  /// Initialize the camera service
  /// 
  /// This method:
  /// 1. Gets available cameras from the device
  /// 2. Selects the rear camera (preferred for document scanning)
  /// 3. Initializes the camera controller
  /// 4. Sets up error handling
  Future<void> initialize() async {
    try {
      _error = null;
      
      // Get available cameras
      _cameras = await availableCameras();
      
      if (_cameras == null || _cameras!.isEmpty) {
        throw Exception('No cameras found on this device');
      }

      // Find rear camera (preferred for document scanning)
      CameraDescription? rearCamera;
      for (var camera in _cameras!) {
        if (camera.lensDirection == CameraLensDirection.back) {
          rearCamera = camera;
          break;
        }
      }

      // Fallback to first available camera if no rear camera
      rearCamera ??= _cameras!.first;

      // Initialize camera controller
      _controller = CameraController(
        rearCamera,
        ResolutionPreset.high, // High resolution for better quality
        enableAudio: false, // No audio needed for document scanning
        imageFormatGroup: ImageFormatGroup.yuv420,
      );

      await _controller!.initialize();
      _isInitialized = true;
      
      notifyListeners();
      
      debugPrint('Camera initialized successfully: ${rearCamera.name}');
    } catch (e) {
      _error = 'Failed to initialize camera: $e';
      _isInitialized = false;
      notifyListeners();
      debugPrint('Camera initialization error: $e');
    }
  }

  /// Start camera preview
  /// 
  /// This method starts the camera preview if not already running.
  /// The preview will be displayed in the UI.
  Future<void> startPreview() async {
    if (!_isInitialized || _controller == null) {
      throw Exception('Camera not initialized');
    }

    if (!_isStreaming) {
      try {
        // Ensure camera is fully initialized before starting stream
        if (!_controller!.value.isInitialized) {
          debugPrint('Camera not fully initialized, waiting...');
          await Future.delayed(Duration(milliseconds: 500));
          
          if (!_controller!.value.isInitialized) {
            throw Exception('Camera initialization timeout');
          }
        }
        
        // Add small delay to ensure ImageReader is ready
        await Future.delayed(Duration(milliseconds: 200));
        
        await _controller!.startImageStream(_onImageStream);
        _isStreaming = true;
        notifyListeners();
        debugPrint('Camera preview started');
      } catch (e) {
        debugPrint('Error starting camera preview: $e');
        _error = 'Failed to start camera preview: $e';
        notifyListeners();
        rethrow;
      }
    }
  }

  /// Stop camera preview
  /// 
  /// This method stops the camera preview and releases resources.
  Future<void> stopPreview() async {
    if (_controller != null && _isStreaming) {
      await _controller!.stopImageStream();
      _isStreaming = false;
      notifyListeners();
      debugPrint('Camera preview stopped');
    }
  }

  /// Start image streaming for WebRTC
  /// 
  /// This method starts the image stream with proper error handling
  /// and ensures the camera is ready before starting.
  Future<void> startImageStream(Function(CameraImage) onImage) async {
    if (!_isInitialized || _controller == null) {
      throw Exception('Camera not initialized');
    }

    if (_isStreaming) {
      debugPrint('Image stream already running');
      return;
    }

    try {
      // Ensure camera is fully initialized
      if (!_controller!.value.isInitialized) {
        debugPrint('Camera not fully initialized, waiting...');
        await Future.delayed(Duration(milliseconds: 500));
        
        if (!_controller!.value.isInitialized) {
          throw Exception('Camera initialization timeout');
        }
      }
      
      // Add delay to ensure ImageReader is ready
      await Future.delayed(Duration(milliseconds: 300));
      
      await _controller!.startImageStream(onImage);
      _isStreaming = true;
      notifyListeners();
      debugPrint('Image stream started successfully');
    } catch (e) {
      debugPrint('Error starting image stream: $e');
      _error = 'Failed to start image stream: $e';
      notifyListeners();
      rethrow;
    }
  }

  /// Capture image and convert to base64
  /// 
  /// This method captures an image from the camera and converts it to base64
  /// for sending to the INKSense server.
  Future<String?> captureImageAsBase64() async {
    if (!_isInitialized || _controller == null) {
      debugPrint('Camera not initialized for image capture');
      return null;
    }

    try {
      // Capture image
      final image = await _controller!.takePicture();
      
      // Read image bytes
      final Uint8List imageBytes = await image.readAsBytes();
      
      // Convert to base64
      final String base64Image = base64Encode(imageBytes);
      
      debugPrint('Image captured and converted to base64 (${base64Image.length} chars)');
      return base64Image;
    } catch (e) {
      debugPrint('Error capturing image: $e');
      return null;
    }
  }

  /// Handle image stream from camera
  /// 
  /// This callback is called for each frame captured by the camera.
  /// It can be used for real-time image processing or streaming.
  void _onImageStream(CameraImage image) {
    // This method can be used for real-time image processing
    // For WebRTC streaming, the image data will be handled by the WebRTC service
    debugPrint('Camera frame captured: ${image.width}x${image.height}');
  }

  /// Get current camera resolution
  /// 
  /// Returns the current camera resolution as a string.
  String getCurrentResolution() {
    if (_controller == null || !_isInitialized) {
      return 'Unknown';
    }
    
    final size = _controller!.value.previewSize;
    if (size == null) {
      return 'Unknown';
    }
    return '${size.width.toInt()}x${size.height.toInt()}';
  }

  /// Switch camera (if multiple cameras available)
  /// 
  /// This method switches between available cameras.
  Future<void> switchCamera() async {
    if (_cameras == null || _cameras!.length < 2) {
      throw Exception('No other cameras available');
    }

    try {
      final currentIndex = _cameras!.indexWhere(
        (camera) => camera.name == _controller!.description.name,
      );
      
      final nextIndex = (currentIndex + 1) % _cameras!.length;
      final nextCamera = _cameras![nextIndex];

      // Stop current preview
      await stopPreview();

      // Dispose current controller
      await _controller!.dispose();

      // Initialize new controller
      _controller = CameraController(
        nextCamera,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );

      await _controller!.initialize();
      _isInitialized = true;
      
      notifyListeners();
      debugPrint('Switched to camera: ${nextCamera.name}');
    } catch (e) {
      _error = 'Failed to switch camera: $e';
      notifyListeners();
      debugPrint('Camera switch error: $e');
    }
  }

  /// Dispose camera resources
  /// 
  /// This method properly disposes of camera resources to prevent memory leaks.
  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }
}
