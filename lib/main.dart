import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'services/camera_service.dart';
import 'services/qr_scanner_service.dart';
import 'services/webrtc_service.dart';
import 'services/websocket_service.dart';
import 'providers/app_state_provider.dart';
import 'screens/home_screen.dart';
import 'screens/camera_screen.dart';
import 'screens/qr_scanner_screen.dart';

/// InkSense Mobile - Live Evaluation Capture App
/// 
/// This app provides real-time camera streaming for answer sheet evaluation.
/// Key features:
/// - Live camera preview
/// - QR code scanning for session connection
/// - WebRTC streaming to backend
/// - WebSocket signaling for connection management
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Request camera permission on app startup
  await _requestPermissions();
  
  // Initialize camera service
  final cameraService = CameraService();
  await cameraService.initialize();
  
  runApp(InkSenseApp(cameraService: cameraService));
}

/// Request necessary permissions for camera and network access
Future<void> _requestPermissions() async {
  // Permissions will be requested when needed by the camera service
  debugPrint('Permissions will be requested when needed');
}

class InkSenseApp extends StatelessWidget {
  final CameraService cameraService;
  
  const InkSenseApp({
    Key? key,
    required this.cameraService,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppStateProvider()),
        ChangeNotifierProvider<CameraService>(create: (_) => cameraService),
        ChangeNotifierProvider<QRScannerService>(create: (_) => QRScannerService()),
        ChangeNotifierProvider<WebRTCService>(create: (_) => WebRTCService()),
        ChangeNotifierProvider<WebSocketService>(create: (_) => WebSocketService()),
      ],
      child: MaterialApp(
        title: 'InkSense Mobile',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          visualDensity: VisualDensity.adaptivePlatformDensity,
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            elevation: 2,
          ),
        ),
        home: const HomeScreen(),
        routes: {
          '/camera': (context) => const CameraScreen(),
          '/qr-scanner': (context) => const QRScannerScreen(),
        },
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}