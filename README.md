# InkSense Mobile - Live Evaluation Capture

A Flutter mobile app for real-time camera-based evaluation system. This app acts as a live scanner and video sender that connects to a web app for evaluation purposes.

## Features

- 📱 **Live Camera Preview**: Real-time camera feed using the device's rear camera
- 🔍 **QR Code Scanning**: Scan QR codes to connect to evaluation sessions
- 📡 **WebRTC Streaming**: Stream camera feed to backend using WebRTC
- 🌐 **WebSocket Signaling**: Real-time communication with the backend server
- 🎨 **Modern UI**: Clean Material Design interface with intuitive controls
- 🔄 **State Management**: Proper state management using Provider pattern

## Prerequisites

- Flutter SDK (3.0.0 or higher)
- Dart SDK (3.0.0 or higher)
- Android Studio / VS Code with Flutter extensions
- Android device/emulator or iOS device/simulator
- Camera permissions enabled

## Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd inksense_mobile
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure permissions**
   - Android: Permissions are already configured in `android/app/src/main/AndroidManifest.xml`
   - iOS: Permissions are already configured in `ios/Runner/Info.plist`

4. **Run the app**
   ```bash
   flutter run
   ```

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── providers/
│   └── app_state_provider.dart    # Main app state management
├── services/
│   ├── camera_service.dart        # Camera functionality
│   ├── qr_scanner_service.dart    # QR code scanning
│   ├── webrtc_service.dart        # WebRTC streaming
│   └── websocket_service.dart     # WebSocket signaling
└── screens/
    ├── home_screen.dart           # Main home screen
    ├── camera_screen.dart         # Camera streaming screen
    └── qr_scanner_screen.dart     # QR code scanning screen
```

## Usage

### 1. Start the App
- Launch the app on your mobile device
- Grant camera permissions when prompted

### 2. Scan QR Code
- Tap "Scan QR Code" on the home screen
- Point the camera at the QR code displayed on the web app
- The QR code should contain session information

### 3. Start Streaming
- After successful QR scan, tap "Start Streaming"
- The app will initialize the camera and WebRTC connection
- Your camera feed will be streamed to the evaluation session

### 4. Control Streaming
- Use the controls on the streaming screen to:
  - Stop streaming
  - Switch between cameras (if available)
  - View connection status

## QR Code Format

The app supports multiple QR code formats:

### Direct Session ID
```
session_abc123
```

### URL Format
```
https://example.com/session/abc123
```

### JSON Format
```json
{
  "session_id": "abc123",
  "server_url": "wss://example.com"
}
```

## Dependencies

- **camera**: ^0.10.5+5 - Camera functionality
- **qr_code_scanner**: ^1.0.1 - QR code scanning
- **flutter_webrtc**: ^0.9.48 - WebRTC streaming
- **web_socket_channel**: ^2.4.0 - WebSocket communication
- **provider**: ^6.1.1 - State management
- **dio**: ^5.4.0 - HTTP requests
- **flutter_spinkit**: ^5.2.0 - Loading animations
- **permission_handler**: ^11.2.0 - Permission management

## Architecture

### State Management
The app uses Provider pattern for state management:
- `AppStateProvider`: Manages overall app state and navigation
- Service providers: Handle specific functionality (camera, WebRTC, etc.)

### Services
- **CameraService**: Handles camera initialization, preview, and streaming
- **QRScannerService**: Manages QR code scanning and validation
- **WebRTCService**: Handles WebRTC peer connection and media streaming
- **WebSocketService**: Manages WebSocket communication with backend

### Screens
- **HomeScreen**: Main entry point with QR scanning option
- **QRScannerScreen**: Camera view for QR code scanning
- **CameraScreen**: Live camera preview with streaming controls

## Configuration

### Backend Integration
To integrate with a backend server:

1. **WebSocket Server**: Set up a WebSocket server for signaling
2. **WebRTC Server**: Configure WebRTC server for media relay
3. **Session Management**: Implement session creation and management

### Example Backend Integration
```dart
// In WebSocketService
await websocketService.connect('wss://your-server.com', sessionId);

// In WebRTCService
await webrtcService.connectToSession(sessionId);
```

## Troubleshooting

### Common Issues

1. **Camera Permission Denied**
   - Check device settings for camera permissions
   - Restart the app after granting permissions

2. **QR Code Not Scanning**
   - Ensure good lighting conditions
   - Hold the device steady
   - Check QR code format compatibility

3. **WebRTC Connection Failed**
   - Check internet connectivity
   - Verify server configuration
   - Check firewall settings

4. **App Crashes on Startup**
   - Check Flutter and Dart versions
   - Run `flutter clean` and `flutter pub get`
   - Check device compatibility

### Debug Mode
Run the app in debug mode for detailed logging:
```bash
flutter run --debug
```

## Future Enhancements

- [ ] Audio streaming support
- [ ] Multiple camera support
- [ ] Recording functionality
- [ ] Advanced camera controls
- [ ] Offline mode support
- [ ] Push notifications
- [ ] Analytics integration

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For support and questions:
- Create an issue in the repository
- Contact the development team
- Check the documentation

---

**Note**: This app is designed to work with a corresponding web application that displays the QR codes and receives the camera feed. Make sure to have the web app running and accessible before testing the mobile app.