import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:inksense_mobile/main.dart';
import 'package:inksense_mobile/providers/app_state_provider.dart';
import 'package:inksense_mobile/services/camera_service.dart';
import 'package:inksense_mobile/services/qr_scanner_service.dart';
import 'package:inksense_mobile/services/webrtc_service.dart';
import 'package:inksense_mobile/services/websocket_service.dart';

void main() {
  group('InkSense Mobile App Tests', () {
    testWidgets('App starts and shows home screen', (WidgetTester tester) async {
      // Create a mock camera service
      final cameraService = CameraService();
      
      // Build the app
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => AppStateProvider()),
            Provider<CameraService>(create: (_) => cameraService),
            Provider<QRScannerService>(create: (_) => QRScannerService()),
            Provider<WebRTCService>(create: (_) => WebRTCService()),
            Provider<WebSocketService>(create: (_) => WebSocketService()),
          ],
          child: MaterialApp(
            home: InkSenseApp(cameraService: cameraService),
          ),
        ),
      );

      // Wait for the app to settle
      await tester.pumpAndSettle();

      // Verify that the app shows the home screen
      expect(find.text('InkSense Mobile'), findsOneWidget);
      expect(find.text('Scan QR Code'), findsOneWidget);
    });

    testWidgets('App state provider works correctly', (WidgetTester tester) async {
      final appState = AppStateProvider();
      
      // Test initial state
      expect(appState.currentState, AppState.initial);
      expect(appState.currentSessionId, isNull);
      expect(appState.error, isNull);
      expect(appState.isLoading, false);
      
      // Test state transitions
      appState.startQRScanning();
      expect(appState.currentState, AppState.scanningQR);
      
      appState.onQRScanSuccess('test_session_123');
      expect(appState.currentState, AppState.qrScanned);
      expect(appState.currentSessionId, 'test_session_123');
      
      appState.startCameraStreaming();
      expect(appState.currentState, AppState.streaming);
      
      appState.stopStreaming();
      expect(appState.currentState, AppState.initial);
      expect(appState.currentSessionId, isNull);
    });

    testWidgets('Error handling works correctly', (WidgetTester tester) async {
      final appState = AppStateProvider();
      
      // Test error handling
      appState.handleError('Test error message');
      expect(appState.currentState, AppState.error);
      expect(appState.error, 'Test error message');
      
      // Test error clearing
      appState.clearError();
      expect(appState.error, isNull);
    });
  });
}