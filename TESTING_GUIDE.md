# YouTube Automation App - Testing & Debugging Guide

## 🚀 Quick Start Setup

### Prerequisites
1. **Flutter SDK** (3.0.0 or higher)
2. **Android Studio** or **VS Code** with Flutter extensions
3. **Google Cloud Project** with YouTube Data API enabled
4. **OAuth 2.0 credentials** from Google Cloud Console

### Step 1: Install Dependencies
```bash
flutter pub get
```

### Step 2: Configure API Credentials
Update `lib/src/core/config/api_config.dart` with your actual credentials:
```dart
static const String youtubeClientId = 'YOUR_CLIENT_ID_HERE';
static const String youtubeClientSecret = 'YOUR_CLIENT_SECRET_HERE';
```

### Step 3: Run the App
```bash
# For Android
flutter run

# For iOS (if on macOS)
flutter run -d ios

# For web (if needed)
flutter run -d web
```

## 🔧 Setup Verification

### Check Flutter Installation
```bash
flutter doctor
```

Expected output should show:
- ✅ Flutter SDK installed
- ✅ Android toolchain configured
- ✅ Connected devices

### Verify Dependencies
```bash
flutter pub outdated
```

All dependencies should be up to date and compatible.

## 🧪 Testing Checklist

### 1. Authentication Testing
- [ ] App launches without errors
- [ ] Login page displays correctly
- [ ] Firebase authentication works
- [ ] Error handling for invalid credentials
- [ ] Successful login redirects to dashboard

### 2. YouTube API Integration Testing
- [ ] Settings page shows YouTube API configuration
- [ ] OAuth2 authentication flow works
- [ ] Connected account shows in settings
- [ ] API credentials are stored securely
- [ ] Token refresh works automatically

### 3. Channel Management Testing
- [ ] Channels tab loads connected channels
- [ ] Channel statistics display correctly
- [ ] Channel selection works for uploads
- [ ] Channel thumbnails load properly
- [ ] Multiple channel support works

### 4. Video Upload Testing
- [ ] Upload tab allows video selection
- [ ] Video preview works correctly
- [ ] Upload form validation works
- [ ] Channel selection in upload works
- [ ] Upload progress shows correctly
- [ ] Upload completion notification appears

### 5. Analytics Dashboard Testing
- [ ] Analytics tab loads without errors
- [ ] Overview cards show data
- [ ] Charts render correctly
- [ ] Channel performance displays
- [ ] Video analytics show top videos
- [ ] Time range filtering works

### 6. Scheduling System Testing
- [ ] Schedule tab displays correctly
- [ ] Calendar view shows scheduled posts
- [ ] List view shows all posts
- [ ] Schedule creation works
- [ ] Post editing works
- [ ] Post cancellation works

### 7. Notification System Testing
- [ ] In-app notifications display
- [ ] Notification badge shows unread count
- [ ] Push notifications work (if enabled)
- [ ] Notification filtering works
- [ ] Mark as read functionality works

## 🐛 Common Issues & Solutions

### Issue 1: Flutter Not Found
**Error:** `'flutter' is not recognized as an internal or external command`

**Solution:**
1. Install Flutter SDK from https://flutter.dev
2. Add Flutter to PATH environment variable
3. Restart terminal/command prompt
4. Run `flutter doctor` to verify installation

### Issue 2: Dependency Errors
**Error:** `Target of URI doesn't exist: 'package:flutter/material.dart'`

**Solution:**
1. Run `flutter pub get` to install dependencies
2. Clean Flutter cache: `flutter clean`
3. Get dependencies again: `flutter pub get`
4. Run `flutter doctor` to check for issues

### Issue 3: YouTube API Authentication Failed
**Error:** `YouTube authentication failed`

**Solution:**
1. Verify YouTube Data API v3 is enabled in Google Cloud Console
2. Check OAuth 2.0 credentials are correct
3. Ensure redirect URIs are properly configured
4. Verify client ID and secret in `api_config.dart`

### Issue 4: Firebase Authentication Issues
**Error:** `Firebase configuration missing`

**Solution:**
1. Create Firebase project at https://console.firebase.google.com
2. Add Android/iOS apps to Firebase project
3. Download `google-services.json` (Android) or `GoogleService-Info.plist` (iOS)
4. Place files in appropriate directories

### Issue 5: File Upload Issues
**Error:** `File picker not working`

**Solution:**
1. Add file picker permissions to Android manifest
2. Configure iOS permissions for file access
3. Check device storage permissions
4. Verify file paths are accessible

### Issue 6: Notification Issues
**Error:** `Notifications not showing`

**Solution:**
1. Enable notification permissions in device settings
2. Check notification service initialization in `main.dart`
3. Verify notification channels are created (Android)
4. Test with simple notification: `NotificationService.showNotification(...)`

## 🔍 Debugging Tools

### 1. Flutter DevTools
```bash
# Launch DevTools
flutter pub global activate devtools
flutter pub global run devtools

# Run with debugging
flutter run --debug
```

### 2. Logging Utilities
Add this to any file for debugging:
```dart
import 'dart:developer';

void debugLog(String message) {
  log('DEBUG: $message');
}

// Usage
debugLog('User logged in successfully');
```

### 3. Error Boundary Widget
```dart
class ErrorBoundary extends StatelessWidget {
  final Widget child;

  const ErrorBoundary({required this.child});

  @override
  Widget build(BuildContext context) {
    return child;
  }
}
```

## 📱 Platform-Specific Setup

### Android Setup
1. **File Permissions:** Add to `AndroidManifest.xml`
```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />
```

2. **Network Security:** Create `android/app/src/main/res/xml/network_security_config.xml`
```xml
<?xml version="1.0" encoding="utf-8"?>
<network-security-config>
    <domain-config cleartextTrafficPermitted="true">
        <domain includeSubdomains="true">your-api-domain.com</domain>
    </domain-config>
</network-security-config>
```

### iOS Setup
1. **Permissions:** Add to `ios/Runner/Info.plist`
```xml
<key>NSPhotoLibraryUsageDescription</key>
<string>Need access to select videos for upload</string>
<key>NSCameraUsageDescription</key>
<string>Need camera access for video recording</string>
```

## 🧪 Automated Testing

### Unit Tests Setup
```bash
# Create test files
mkdir test
touch test/widget_test.dart
touch test/unit_tests.dart
```

### Example Unit Test
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:youtube_automation/services/auth_service.dart';

void main() {
  group('AuthService Tests', () {
    test('should authenticate user with valid credentials', () async {
      final authService = AuthService();
      // Test authentication logic
    });
  });
}
```

### Widget Tests
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:youtube_automation/features/auth/login_page.dart';

void main() {
  testWidgets('Login page renders correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));
    expect(find.text('YouTube Automation'), findsOneWidget);
  });
}
```

## 🚨 Error Monitoring

### 1. Firebase Crashlytics Setup
Add to `pubspec.yaml`:
```yaml
firebase_crashlytics: ^3.3.4
```

Initialize in `main.dart`:
```dart
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // Enable crash reporting
  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterError;

  runApp(const YouTubeAutomationApp());
}
```

### 2. Error Reporting Service
```dart
class ErrorReportingService {
  static void reportError(dynamic error, StackTrace stackTrace) {
    FirebaseCrashlytics.instance.recordError(error, stackTrace);
  }

  static void logMessage(String message) {
    FirebaseCrashlytics.instance.log(message);
  }
}
```

## 📊 Performance Testing

### 1. Memory Leak Detection
```bash
# Run with memory profiling
flutter run --profile

# Use Flutter DevTools Memory tab
# Look for objects that should be garbage collected
```

### 2. Performance Profiling
```bash
# Run with performance profiling
flutter run --profile

# Use Flutter DevTools Performance tab
# Monitor frame rendering times
```

## 🔒 Security Testing

### 1. API Key Security
- [ ] API keys not hardcoded in source code
- [ ] Credentials stored securely
- [ ] Token encryption implemented
- [ ] Secure storage used for sensitive data

### 2. Network Security
- [ ] HTTPS used for all API calls
- [ ] Certificate pinning implemented
- [ ] Network security config properly set

## 🎯 User Experience Testing

### 1. Usability Testing
- [ ] App responds to user interactions within 100ms
- [ ] Loading states shown for operations > 500ms
- [ ] Error messages are clear and actionable
- [ ] Navigation is intuitive

### 2. Accessibility Testing
- [ ] Screen reader compatibility
- [ ] High contrast mode support
- [ ] Large text support
- [ ] Touch target sizes meet guidelines

## 📋 Final Testing Checklist

### Pre-Release Testing
- [ ] All dependencies compatible
- [ ] No compilation errors
- [ ] No runtime errors in debug mode
- [ ] All features work as expected
- [ ] Performance meets requirements
- [ ] Security requirements met

### Beta Testing
- [ ] Test on multiple devices
- [ ] Test on different Android/iOS versions
- [ ] Test with different screen sizes
- [ ] Test with slow network conditions
- [ ] Test with large video files

### Production Release
- [ ] All debug prints removed
- [ ] Analytics tracking implemented
- [ ] Crash reporting enabled
- [ ] Performance monitoring in place
- [ ] User feedback collection ready

## 🆘 Getting Help

### 1. Check Logs
```bash
# View device logs
flutter logs

# View specific app logs
adb logcat | grep youtube_automation
```

### 2. Common Debug Commands
```bash
# Clean and rebuild
flutter clean
flutter pub get
flutter run

# Check for issues
flutter analyze
flutter doctor

# Test on specific device
flutter run -d <device_id>
```

### 3. Community Resources
- Flutter Documentation: https://docs.flutter.dev
- YouTube API Documentation: https://developers.google.com/youtube/v3
- Firebase Documentation: https://firebase.google.com/docs
- Stack Overflow: Tag with `flutter` and `youtube-api`

## ✅ Success Indicators

### App is Ready When:
- ✅ No compilation errors
- ✅ All tests pass
- ✅ YouTube API integration works
- ✅ All features function correctly
- ✅ Performance meets requirements
- ✅ User experience is smooth
- ✅ Error handling is comprehensive

---

**Happy Testing! 🚀**

If you encounter any issues not covered in this guide, please check the Flutter documentation or create an issue in your project repository.