# Running InkSense Mobile - Example

This document provides step-by-step instructions for running the InkSense Mobile app.

## Prerequisites

1. **Flutter SDK**: Make sure you have Flutter 3.0.0 or higher installed
2. **Device/Emulator**: Have an Android device/emulator or iOS device/simulator ready
3. **Camera**: Ensure the device has a working camera

## Step 1: Setup

```bash
# Navigate to the project directory
cd inksense_mobile

# Install dependencies
flutter pub get

# Check Flutter installation
flutter doctor
```

## Step 2: Run the App

### For Android:
```bash
# List available devices
flutter devices

# Run on Android device/emulator
flutter run
```

### For iOS:
```bash
# Run on iOS device/simulator
flutter run -d ios
```

## Step 3: Test the App

### 1. Initial Setup
- Launch the app
- Grant camera permissions when prompted
- You should see the home screen with "InkSense Mobile" title

### 2. Test QR Scanning
- Tap "Scan QR Code" button
- The camera should open with a QR scanner overlay
- For testing, you can use any QR code or create a test one

### 3. Test Session Connection
- After scanning a QR code, you should see a success message
- The app should show the session ID
- Tap "Start Streaming" to begin camera streaming

### 4. Test Streaming
- The camera preview should appear
- You should see connection status information
- Test the "Stop Streaming" and "Switch Camera" buttons

## Test QR Codes

For testing purposes, you can use these sample QR codes:

### Simple Session ID
```
session_test_123
```

### URL Format
```
https://example.com/session/test_123
```

### JSON Format
```
{"session_id": "test_123", "server_url": "wss://localhost:8080"}
```

## Troubleshooting

### Common Issues:

1. **Camera Permission Denied**
   - Go to device settings
   - Find the app in the list
   - Enable camera permissions
   - Restart the app

2. **App Crashes on Startup**
   - Check Flutter version: `flutter --version`
   - Clean and rebuild: `flutter clean && flutter pub get`
   - Check device compatibility

3. **QR Code Not Scanning**
   - Ensure good lighting
   - Hold device steady
   - Try different QR code formats

4. **WebRTC Connection Issues**
   - Check internet connectivity
   - Verify the backend server is running
   - Check firewall settings

## Development Mode

For development and debugging:

```bash
# Run in debug mode with verbose logging
flutter run --debug

# Run with specific device
flutter run -d <device-id>

# Hot reload during development
# Press 'r' in the terminal while the app is running
```

## Building for Production

### Android APK:
```bash
flutter build apk --release
```

### iOS IPA:
```bash
flutter build ios --release
```

## Next Steps

1. **Backend Integration**: Connect to a real WebSocket server
2. **WebRTC Server**: Set up a WebRTC signaling server
3. **Session Management**: Implement proper session handling
4. **Error Handling**: Add more robust error handling
5. **Testing**: Add comprehensive unit and integration tests

## Support

If you encounter any issues:
1. Check the Flutter documentation
2. Review the app logs in the terminal
3. Check device permissions
4. Verify Flutter and Dart versions
5. Create an issue in the repository

---

**Note**: This app is designed to work with a corresponding web application. Make sure to have the web app running and accessible before testing the full functionality.
