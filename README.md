# YouTube Automation App 📹🤖

A comprehensive Flutter application for automating YouTube content management, including video uploads, channel management, analytics, scheduling, and notifications.

## ✨ Features

### 🎯 Core Features
- **🔐 Authentication** - Firebase-based user authentication
- **📤 Video Upload** - Upload videos to YouTube with metadata
- **📊 Channel Management** - Manage multiple YouTube channels
- **📈 Analytics Dashboard** - Comprehensive performance analytics
- **⏰ Scheduling System** - Schedule posts for automatic publishing
- **🔔 Notification System** - Real-time notifications and alerts
- **⚙️ Settings** - Complete app configuration

### 🚀 Advanced Features
- **Multi-Channel Support** - Manage multiple YouTube channels
- **Recurring Schedules** - Daily, weekly, monthly recurring posts
- **Real-time Analytics** - Live performance tracking
- **Smart Notifications** - Contextual alerts and reminders
- **Error Recovery** - Automatic retry for failed operations
- **Offline Support** - Works with intermittent connectivity

## 🛠️ Technology Stack

- **Framework:** Flutter 3.0+
- **State Management:** Riverpod
- **Backend:** Firebase (Auth, Firestore)
- **APIs:** YouTube Data API v3
- **Charts:** FL Chart
- **Notifications:** Flutter Local Notifications
- **File Handling:** File Picker
- **Video:** Video Player

## 📋 Prerequisites

- Flutter SDK (3.0.0 or higher)
- Google Cloud Project with YouTube Data API enabled
- Firebase project for authentication
- Android Studio or VS Code with Flutter extensions

## 🚀 Quick Start

### 1. Clone the Repository
```bash
git clone <repository-url>
cd youtube-automation
```

### 2. Install Dependencies
```bash
flutter pub get
```

### 3. Configure API Credentials
Update `lib/src/core/config/api_config.dart`:
```dart
static const String youtubeClientId = 'YOUR_CLIENT_ID_HERE';
static const String youtubeClientSecret = 'YOUR_CLIENT_SECRET_HERE';
```

### 4. Setup Firebase
1. Create Firebase project at https://console.firebase.google.com
2. Add Android/iOS apps to Firebase project
3. Download configuration files:
   - `google-services.json` (Android) → `android/app/`
   - `GoogleService-Info.plist` (iOS) → `ios/Runner/`

### 5. Configure YouTube API
1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create/select project
3. Enable YouTube Data API v3
4. Create OAuth 2.0 credentials
5. Add your app's package name and SHA-1 fingerprint

### 6. Run the App
```bash
# For Android
flutter run

# For iOS (macOS only)
flutter run -d ios

# For web
flutter run -d web
```

## 📱 App Structure

```
lib/
├── main.dart                           # App entry point
├── src/
│   ├── app.dart                       # Routing configuration
│   ├── core/                          # Core functionality
│   │   ├── config/                    # API configurations
│   │   ├── models/                    # Data models
│   │   ├── providers/                 # State management
│   │   ├── services/                  # Business logic
│   │   └── utils/                     # Utilities
│   └── features/                     # Feature modules
│       ├── auth/                      # Authentication
│       ├── dashboard/                 # Main dashboard
│       ├── upload/                    # Video upload
│       ├── channels/                  # Channel management
│       ├── analytics/                 # Analytics dashboard
│       ├── schedule/                  # Scheduling system
│       ├── notifications/             # Notification system
│       └── settings/                  # App settings
```

## 🔧 Configuration

### YouTube API Setup
1. **Google Cloud Console:**
   - Create project or select existing
   - Enable YouTube Data API v3
   - Create OAuth 2.0 Client ID
   - Configure redirect URIs

2. **Required Scopes:**
   ```dart
   [
     'https://www.googleapis.com/auth/youtube.upload',
     'https://www.googleapis.com/auth/youtube.readonly',
     'https://www.googleapis.com/auth/youtube',
   ]
   ```

### Firebase Setup
1. **Authentication:** Enable Email/Password provider
2. **Firestore:** Create database for user data
3. **Storage:** Configure for video thumbnails (optional)

## 🧪 Testing

### Automated Testing
```bash
# Run all tests
flutter test

# Run with coverage
flutter test --coverage

# Run specific test file
flutter test test/unit_tests.dart
```

### Manual Testing Checklist
- [ ] App launches without errors
- [ ] Authentication flow works
- [ ] YouTube API connection successful
- [ ] Video upload functionality works
- [ ] Channel management displays correctly
- [ ] Analytics dashboard loads data
- [ ] Scheduling system creates posts
- [ ] Notifications appear correctly

## 🐛 Debugging

### Common Issues & Solutions

#### Flutter Not Found
```bash
# Install Flutter SDK
# Add to PATH
export PATH="$PATH:`pwd`/flutter/bin"
```

#### Dependency Errors
```bash
# Clean and reinstall
flutter clean
flutter pub get
```

#### YouTube API Issues
```bash
# Check API credentials
# Verify OAuth scopes
# Check quota limits
```

### Debug Mode
Enable debug logging in `lib/src/core/utils/debug_utils.dart`:
```dart
static const bool _isDebugMode = true;
```

### Performance Monitoring
Use Flutter DevTools:
```bash
flutter pub global activate devtools
flutter pub global run devtools
```

## 📊 Analytics & Monitoring

### Firebase Analytics
```yaml
# Add to pubspec.yaml
firebase_analytics: ^10.4.4
```

### Crash Reporting
```yaml
# Add to pubspec.yaml
firebase_crashlytics: ^3.3.4
```

## 🚀 Deployment

### Android
1. **Build APK:**
   ```bash
   flutter build apk --release
   ```

2. **Build App Bundle:**
   ```bash
   flutter build appbundle --release
   ```

### iOS
1. **Build IPA:**
   ```bash
   flutter build ios --release
   ```

2. **Archive:**
   ```bash
   flutter build ipa --release
   ```

## 🔒 Security

### API Key Security
- Store credentials in secure config files
- Use environment variables for sensitive data
- Implement token refresh logic
- Enable HTTPS for all API calls

### Data Protection
- Encrypt sensitive user data
- Implement secure storage
- Use Firebase App Check
- Regular security audits

## 📈 Performance Optimization

### Memory Management
- Dispose of video controllers properly
- Use `ListView.builder` for large lists
- Implement image caching
- Monitor memory usage with DevTools

### Network Optimization
- Implement request caching
- Use pagination for large datasets
- Compress images and videos
- Handle offline scenarios

## 🤝 Contributing

1. Fork the repository
2. Create feature branch: `git checkout -b feature/amazing-feature`
3. Commit changes: `git commit -m 'Add amazing feature'`
4. Push branch: `git push origin feature/amazing-feature`
5. Open Pull Request

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- YouTube Data API v3 Documentation
- Flutter Documentation
- Firebase Documentation
- Riverpod State Management
- FL Chart Library

## 📞 Support

### Getting Help
- Check [TESTING_GUIDE.md](TESTING_GUIDE.md) for troubleshooting
- Review [scripts/setup_verification.dart](scripts/setup_verification.dart) for setup issues
- Use [lib/src/core/utils/debug_utils.dart](lib/src/core/utils/debug_utils.dart) for debugging

### Reporting Issues
1. Check existing issues in the repository
2. Create detailed issue with:
   - Steps to reproduce
   - Expected vs actual behavior
   - Flutter version
   - Device/platform information
   - Error logs

### Feature Requests
1. Create issue with "Feature Request" label
2. Describe the feature and use case
3. Provide mockups if applicable

---

**Made with ❤️ for YouTube Creators**

*Automate your YouTube workflow and focus on creating amazing content!*