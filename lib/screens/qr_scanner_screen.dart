import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../providers/app_state_provider.dart';
import '../services/qr_scanner_service.dart';

/// QR Scanner Screen
/// 
/// This screen handles QR code scanning functionality.
/// It provides a camera view with QR code detection and scanning capabilities.
class QRScannerScreen extends StatefulWidget {
  const QRScannerScreen({super.key});

  @override
  State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen> {
  @override
  void initState() {
    super.initState();
    // Initialize QR scanner when the screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeQRScanner();
    });
  }

  /// Initialize QR scanner
  /// 
  /// This method initializes the QR scanner and sets up the controller.
  void _initializeQRScanner() {
    final qrScannerService = Provider.of<QRScannerService>(context, listen: false);
    qrScannerService.initialize();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan QR Code'),
        centerTitle: true,
        backgroundColor: Colors.blue[600],
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => _goBack(context),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            flex: 4,
            child: _buildQRView(),
          ),
          Expanded(
            flex: 1,
            child: _buildControls(),
          ),
        ],
      ),
    );
  }

  /// Build QR view
  /// 
  /// This method builds the QR code scanner view with camera preview.
  Widget _buildQRView() {
    return Consumer<QRScannerService>(
      builder: (context, qrService, child) {
        if (qrService.controller == null) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        return MobileScanner(
          controller: qrService.controller!,
          onDetect: qrService.onQRCodeScanned,
        );
      },
    );
  }

  /// Build controls section
  /// 
  /// This method builds the controls section below the QR scanner.
  Widget _buildControls() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Instructions
            Text(
              'Point your camera at the QR code',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.grey[700],
              ),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: 16),
            
            // Status and actions
            Consumer<QRScannerService>(
              builder: (context, qrService, child) {
                if (qrService.error != null) {
                  return _buildErrorState(qrService);
                }
                
                if (qrService.lastScannedCode != null) {
                  return _buildSuccessState();
                }
                
                return _buildScanningState();
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Build scanning state
  /// 
  /// This method builds the UI when actively scanning for QR codes.
  Widget _buildScanningState() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(Colors.blue[600]!),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          'Scanning...',
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 16,
          ),
        ),
      ],
    );
  }

  /// Build success state
  /// 
  /// This method builds the UI when a QR code has been successfully scanned.
  Widget _buildSuccessState() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.check_circle,
              color: Colors.green[600],
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              'QR Code Scanned!',
              style: TextStyle(
                color: Colors.green[600],
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 16),
        
        ElevatedButton(
          onPressed: () => _processScannedCode(),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green[600],
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: const Text('Continue'),
        ),
      ],
    );
  }

  /// Build error state
  /// 
  /// This method builds the UI when there's an error with QR scanning.
  Widget _buildErrorState(QRScannerService qrService) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              color: Colors.red[600],
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              'Scan Error',
              style: TextStyle(
                color: Colors.red[600],
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 8),
        
        Text(
          qrService.error!,
          style: TextStyle(
            color: Colors.red[600],
            fontSize: 14,
          ),
          textAlign: TextAlign.center,
        ),
        
        const SizedBox(height: 16),
        
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            OutlinedButton(
              onPressed: () => _retryScanning(),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.blue[600],
                side: BorderSide(color: Colors.blue[600]!),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Retry'),
            ),
            
            const SizedBox(width: 12),
            
            ElevatedButton(
              onPressed: () => _goBack(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey[600],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ],
    );
  }

  /// Process scanned QR code
  /// 
  /// This method processes the scanned QR code and updates the app state.
  void _processScannedCode() {
    final qrService = Provider.of<QRScannerService>(context, listen: false);
    final appState = Provider.of<AppStateProvider>(context, listen: false);
    
    final sessionInfo = qrService.getSessionInfo();
    
    if (sessionInfo != null && sessionInfo['session_id'] != null) {
      appState.onQRScanSuccess(sessionInfo['session_id']!);
    } else {
      appState.handleError('Invalid QR code format');
    }
  }

  /// Retry scanning
  /// 
  /// This method retries the QR scanning process.
  void _retryScanning() {
    final qrService = Provider.of<QRScannerService>(context, listen: false);
    qrService.reset();
  }

  /// Go back to previous screen
  /// 
  /// This method navigates back to the previous screen.
  void _goBack(BuildContext context) {
    final appState = Provider.of<AppStateProvider>(context, listen: false);
    appState.reset();
  }

  @override
  void dispose() {
    super.dispose();
  }
}