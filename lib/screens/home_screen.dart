import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

import '../providers/app_state_provider.dart';
import '../services/webrtc_service.dart';
import 'camera_screen.dart';
import 'qr_scanner_screen.dart';

/// Home Screen
/// 
/// The main screen of the InkSense Mobile app.
/// This screen provides the entry point and main navigation for the app.
class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Initialize services when the screen loads
    _initializeServices();
  }

  /// Initialize all services
  /// 
  /// This method initializes the WebRTC and WebSocket services.
  Future<void> _initializeServices() async {
    try {
      // Delay initialization to avoid build-time issues
      await Future.delayed(const Duration(milliseconds: 100));
      
      final webrtcService = Provider.of<WebRTCService>(context, listen: false);
      
      await webrtcService.initialize();
      
      debugPrint('Services initialized successfully');
    } catch (e) {
      debugPrint('Service initialization error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('InkSense Mobile'),
        centerTitle: true,
        backgroundColor: Colors.blue[600],
        elevation: 2,
      ),
      body: Consumer<AppStateProvider>(
        builder: (context, appState, child) {
          return _buildBody(context, appState);
        },
      ),
    );
  }

  /// Build the main body based on app state
  /// 
  /// This method builds the appropriate UI based on the current app state.
  Widget _buildBody(BuildContext context, AppStateProvider appState) {
    if (appState.isLoading) {
      return _buildLoadingState();
    }

    switch (appState.currentState) {
      case AppState.initial:
        return _buildInitialState(context, appState);
      case AppState.scanningQR:
        return _buildScanningState(context, appState);
      case AppState.qrScanned:
        return _buildQRScannedState(context, appState);
      case AppState.streaming:
        return _buildStreamingState(context, appState);
      case AppState.error:
        return _buildErrorState(context, appState);
    }
  }

  /// Build loading state UI
  /// 
  /// This method builds the loading state UI with a spinner.
  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SpinKitFadingCircle(
            color: Colors.blue[600],
            size: 50.0,
          ),
          const SizedBox(height: 20),
          const Text(
            'Initializing...',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  /// Build initial state UI
  /// 
  /// This method builds the initial state UI with the main action button.
  Widget _buildInitialState(BuildContext context, AppStateProvider appState) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // App logo/icon
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(60),
              border: Border.all(color: Colors.blue[200]!, width: 2),
            ),
            child: Icon(
              Icons.camera_alt,
              size: 60,
              color: Colors.blue[600],
            ),
          ),
          
          const SizedBox(height: 32),
          
          // App title
          Text(
            'InkSense Mobile',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.blue[800],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // App description
          Text(
            'Live Evaluation Capture',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.grey[600],
            ),
          ),
          
          const SizedBox(height: 8),
          
          Text(
            'Scan a QR code to start streaming your camera feed for real-time evaluation.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey[600],
            ),
          ),
          
          const SizedBox(height: 48),
          
          // Main action button
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton.icon(
              onPressed: () => _startQRScanning(context, appState),
              icon: const Icon(Icons.qr_code_scanner, size: 24),
              label: const Text(
                'Scan QR Code',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue[600],
                foregroundColor: Colors.white,
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Instructions
          Container(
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
                    Icon(Icons.info_outline, color: Colors.blue[600], size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'How to use:',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.blue[800],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  '1. Tap "Scan QR Code" to open the camera\n'
                  '2. Point the camera at the QR code on the web app\n'
                  '3. Once scanned, tap "Start Streaming"\n'
                  '4. Your camera feed will be sent to the evaluator',
                  style: TextStyle(fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Build scanning state UI
  /// 
  /// This method builds the scanning state UI.
  Widget _buildScanningState(BuildContext context, AppStateProvider appState) {
    return const QRScannerScreen();
  }

  /// Build QR scanned state UI
  /// 
  /// This method builds the UI after a QR code has been successfully scanned.
  Widget _buildQRScannedState(BuildContext context, AppStateProvider appState) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Success icon
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(50),
                border: Border.all(color: Colors.green[200]!, width: 2),
              ),
              child: Icon(
                Icons.check_circle,
                size: 50,
                color: Colors.green[600],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Success message
            Text(
              'QR Code Scanned Successfully!',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.green[800],
              ),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: 16),
            
            // Session info
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text(
                    'Session ID:',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    appState.currentSessionId ?? 'Unknown',
                    style: const TextStyle(
                      fontSize: 16,
                      fontFamily: 'monospace',
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 32),
            
            // Action buttons
            Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _startStreaming(context, appState),
                    icon: const Icon(Icons.videocam, size: 20),
                    label: const Text('Start Streaming'),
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
                
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _scanAnotherQR(context, appState),
                    icon: const Icon(Icons.qr_code_scanner, size: 20),
                    label: const Text('Scan Another'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.blue[600],
                      side: BorderSide(color: Colors.blue[600]!),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Build streaming state UI
  /// 
  /// This method builds the UI when the app is currently streaming.
  Widget _buildStreamingState(BuildContext context, AppStateProvider appState) {
    return const CameraScreen();
  }

  /// Build error state UI
  /// 
  /// This method builds the error state UI with error information and retry options.
  Widget _buildErrorState(BuildContext context, AppStateProvider appState) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Error icon
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: Colors.red[50],
              borderRadius: BorderRadius.circular(50),
              border: Border.all(color: Colors.red[200]!, width: 2),
            ),
            child: Icon(
              Icons.error_outline,
              size: 50,
              color: Colors.red[600],
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Error message
          Text(
            'Something went wrong',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.red[800],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Error details
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.red[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.red[200]!),
            ),
            child: Text(
              appState.error ?? 'Unknown error occurred',
              style: TextStyle(
                color: Colors.red[700],
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          
          const SizedBox(height: 32),
          
          // Retry button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _retry(context, appState),
              icon: const Icon(Icons.refresh, size: 20),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue[600],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Start QR scanning
  /// 
  /// This method starts the QR scanning process.
  void _startQRScanning(BuildContext context, AppStateProvider appState) {
    appState.startQRScanning();
  }

  /// Start streaming
  /// 
  /// This method starts the camera streaming process.
  void _startStreaming(BuildContext context, AppStateProvider appState) {
    appState.startCameraStreaming();
  }

  /// Scan another QR code
  /// 
  /// This method resets the app state to scan another QR code.
  void _scanAnotherQR(BuildContext context, AppStateProvider appState) {
    appState.reset();
  }

  /// Retry after error
  /// 
  /// This method retries the operation after an error.
  void _retry(BuildContext context, AppStateProvider appState) {
    appState.reset();
  }
}



















