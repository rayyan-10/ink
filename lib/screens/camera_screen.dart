import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:camera/camera.dart';

import '../providers/app_state_provider.dart';
import '../services/camera_service.dart';
import '../services/webrtc_service.dart';
import '../services/websocket_service.dart';

/// Camera Screen
/// 
/// This screen displays the live camera feed and streaming controls.
/// It handles the main streaming functionality of the app.
class CameraScreen extends StatefulWidget {
  const CameraScreen({Key? key}) : super(key: key);

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  bool _isInitialized = false;
  bool _isConnecting = false;

  @override
  void initState() {
    super.initState();
    // Initialize streaming when the screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeStreaming();
    });
  }

  /// Initialize streaming
  /// 
  /// This method initializes the camera streaming and WebSocket connection.
  Future<void> _initializeStreaming() async {
    // Prevent multiple initializations
    if (_isInitialized || _isConnecting) {
      debugPrint('Streaming already initialized or connecting');
      return;
    }
    
    _isConnecting = true;
    
    try {
      final appState = Provider.of<AppStateProvider>(context, listen: false);
      final cameraService = Provider.of<CameraService>(context, listen: false);
      final webrtcService = Provider.of<WebRTCService>(context, listen: false);
      final websocketService = Provider.of<WebSocketService>(context, listen: false);
      
      appState.setLoading(true);
      
      // Start camera preview
      await cameraService.startPreview();
      
      // Connect to INKSense WebSocket server
      if (appState.currentSessionId != null) {
        // Connect to INKSense WebSocket server
        await websocketService.connect(
          'ws://localhost:8080/ws', // INKSense WebSocket URL
          appState.currentSessionId!,
        );
        
        // Also connect to WebRTC service for compatibility
        await webrtcService.connectToSession(appState.currentSessionId!);
        
        // Start camera streaming
        await webrtcService.startCameraStream();
      }
      
      _isInitialized = true;
      _isConnecting = false;
      appState.setLoading(false);
      
      debugPrint('INKSense streaming initialized successfully');
    } catch (e) {
      _isConnecting = false;
      final appState = Provider.of<AppStateProvider>(context, listen: false);
      appState.setLoading(false);
      appState.handleError('Failed to initialize INKSense streaming: $e');
      debugPrint('INKSense streaming initialization error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Streaming'),
        centerTitle: true,
        backgroundColor: Colors.blue[600],
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => _showSettings(context),
          ),
        ],
      ),
      body: Consumer<AppStateProvider>(
        builder: (context, appState, child) {
          if (appState.isLoading) {
            return _buildLoadingState();
          }
          
          return _buildStreamingState(context, appState);
        },
      ),
    );
  }

  /// Build loading state
  /// 
  /// This method builds the loading state UI while initializing streaming.
  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.blue[600]!),
          ),
          const SizedBox(height: 20),
          const Text(
            'Initializing streaming...',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  /// Build streaming state
  /// 
  /// This method builds the main streaming UI with camera preview and controls.
  Widget _buildStreamingState(BuildContext context, AppStateProvider appState) {
    return Column(
      children: [
        // Camera preview
        Expanded(
          flex: 3,
          child: _buildCameraPreview(),
        ),
        
        // Controls and status
        Expanded(
          flex: 1,
          child: _buildControls(context, appState),
        ),
      ],
    );
  }

  /// Build camera preview
  /// 
  /// This method builds the camera preview widget.
  Widget _buildCameraPreview() {
    return Consumer<CameraService>(
      builder: (context, cameraService, child) {
        if (!cameraService.isInitialized || cameraService.controller == null) {
          return _buildCameraError();
        }
        
        return Container(
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: AspectRatio(
              aspectRatio: cameraService.controller!.value.aspectRatio,
              child: CameraPreview(cameraService.controller!),
            ),
          ),
        );
      },
    );
  }

  /// Build camera error state
  /// 
  /// This method builds the error state when camera is not available.
  Widget _buildCameraError() {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.camera_alt_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'Camera not available',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Please check camera permissions',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build controls section
  /// 
  /// This method builds the controls section below the camera preview.
  Widget _buildControls(BuildContext context, AppStateProvider appState) {
    return SingleChildScrollView(
      child: Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Status information
            _buildStatusInfo(context, appState),
            
            const SizedBox(height: 20),
            
            // Control buttons
            _buildControlButtons(context, appState),
          ],
        ),
      ),
    );
  }

  /// Build status information
  /// 
  /// This method builds the status information display.
  Widget _buildStatusInfo(BuildContext context, AppStateProvider appState) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Icons.info_outline,
                color: Colors.blue[600],
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Streaming Status',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.blue[800],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          // Session info
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Session ID:'),
              Flexible(
                child: Text(
                  appState.currentSessionId ?? 'Unknown',
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 8),
          
          // Connection status
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Status:'),
              Consumer<WebRTCService>(
                builder: (context, webrtcService, child) {
                  return Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: webrtcService.isConnected ? Colors.green : Colors.red,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        webrtcService.isConnected ? 'Connected' : 'Disconnected',
                        style: TextStyle(
                          color: webrtcService.isConnected ? Colors.green[700] : Colors.red[700],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
          
          const SizedBox(height: 8),
          
          // Camera resolution
          Consumer<CameraService>(
            builder: (context, cameraService, child) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Resolution:'),
                  Text(
                    cameraService.getCurrentResolution(),
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  /// Build control buttons
  /// 
  /// This method builds the control buttons for the streaming interface.
  Widget _buildControlButtons(BuildContext context, AppStateProvider appState) {
    return Column(
      children: [
        // Stop streaming button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => _stopStreaming(context, appState),
            icon: const Icon(Icons.stop, size: 20),
            label: const Text('Stop Streaming'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red[600],
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        
        const SizedBox(height: 12),
        
        // Capture image button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => _captureAndSendImage(context),
            icon: const Icon(Icons.camera_alt, size: 20),
            label: const Text('Capture & Send Image'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green[600],
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        
        const SizedBox(height: 12),
        
        // Switch camera button
        Consumer<CameraService>(
          builder: (context, cameraService, child) {
            return SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: cameraService.cameras != null && cameraService.cameras!.length > 1
                    ? () => _switchCamera(context, cameraService)
                    : null,
                icon: const Icon(Icons.switch_camera, size: 20),
                label: const Text('Switch Camera'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.blue[600],
                  side: BorderSide(color: Colors.blue[600]!),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  /// Stop streaming
  /// 
  /// This method stops the streaming and returns to the home screen.
  void _stopStreaming(BuildContext context, AppStateProvider appState) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Stop Streaming'),
        content: const Text('Are you sure you want to stop streaming?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              appState.stopStreaming();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red[600],
              foregroundColor: Colors.white,
            ),
            child: const Text('Stop'),
          ),
        ],
      ),
    );
  }

  /// Switch camera
  /// 
  /// This method switches between available cameras.
  Future<void> _switchCamera(BuildContext context, CameraService cameraService) async {
    try {
      await cameraService.switchCamera();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Camera switched successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to switch camera: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Show settings
  /// 
  /// This method shows the settings dialog.
  void _showSettings(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Streaming Settings'),
        content: const Text('Settings options will be available in future updates.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  /// Capture and send image to INKSense server
  /// 
  /// This method captures an image from the camera and sends it to the INKSense server.
  Future<void> _captureAndSendImage(BuildContext context) async {
    try {
      final cameraService = Provider.of<CameraService>(context, listen: false);
      final websocketService = Provider.of<WebSocketService>(context, listen: false);
      final appState = Provider.of<AppStateProvider>(context, listen: false);
      
      // Show loading indicator
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(width: 12),
                Text('Capturing image...'),
              ],
            ),
            duration: Duration(seconds: 2),
          ),
        );
      }
      
      // Capture image
      final base64Image = await cameraService.captureImageAsBase64();
      
      if (base64Image != null && websocketService.isConnected) {
        // Send image to INKSense server
        await websocketService.sendImageData(base64Image);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Image captured and sent to INKSense server'),
              backgroundColor: Colors.green,
            ),
          );
        }
        
        debugPrint('Image sent to INKSense server successfully');
      } else if (base64Image == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to capture image'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Not connected to INKSense server'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('Error capturing and sending image: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    // Clean up resources when the screen is disposed
    super.dispose();
  }
}
