#!/usr/bin/env dart
// Setup Verification Script for YouTube Automation App

import 'dart:io';

class SetupVerifier {
  static Future<void> runAllChecks() async {
    print('🚀 YouTube Automation App - Setup Verification');
    print('=' * 50);

    final checks = [
      _checkFlutterInstallation,
      _checkDependencies,
      _checkConfiguration,
      _checkPermissions,
      _checkApiSetup,
    ];

    var allPassed = true;

    for (final check in checks) {
      try {
        await check();
        print('✅ ${check.toString().split('\'')[1]} - PASSED');
      } catch (e) {
        print('❌ ${check.toString().split('\'')[1]} - FAILED: $e');
        allPassed = false;
      }
    }

    print('=' * 50);
    if (allPassed) {
      print('🎉 All checks passed! Your app is ready to run.');
      print('Run: flutter run');
    } else {
      print('⚠️  Some checks failed. Please fix the issues above.');
      print('Check TESTING_GUIDE.md for detailed troubleshooting.');
    }
  }

  static Future<void> _checkFlutterInstallation() async {
    final result = await _runCommand('flutter', ['--version']);
    if (!result.stdout.contains('Flutter')) {
      throw Exception('Flutter SDK not found or not properly installed');
    }
  }

  static Future<void> _checkDependencies() async {
    // Check if pubspec.yaml exists
    if (!File('pubspec.yaml').existsSync()) {
      throw Exception('pubspec.yaml not found');
    }

    // Check if dependencies are installed
    final pubspecLock = File('pubspec.lock');
    if (!pubspecLock.existsSync()) {
      throw Exception('Dependencies not installed. Run: flutter pub get');
    }
  }

  static Future<void> _checkConfiguration() async {
    // Check if API config exists
    if (!File('lib/src/core/config/api_config.dart').existsSync()) {
      throw Exception('API configuration not found');
    }

    // Check if Firebase config exists (Android)
    if (!File('android/app/google-services.json').existsSync()) {
      print('⚠️  Firebase configuration not found for Android');
    }
  }

  static Future<void> _checkPermissions() async {
    // Check Android manifest for required permissions
    final manifest = File('android/app/src/main/AndroidManifest.xml');
    if (manifest.existsSync()) {
      final content = await manifest.readAsString();
      final requiredPermissions = [
        'android.permission.INTERNET',
        'android.permission.READ_EXTERNAL_STORAGE',
      ];

      for (final permission in requiredPermissions) {
        if (!content.contains(permission)) {
          print('⚠️  Missing permission: $permission');
        }
      }
    }
  }

  static Future<void> _checkApiSetup() async {
    // Check if YouTube API credentials are configured
    final apiConfig = File('lib/src/core/config/api_config.dart');
    if (apiConfig.existsSync()) {
      final content = await apiConfig.readAsString();
      if (content.contains('YOUR_CLIENT_ID_HERE')) {
        throw Exception('YouTube API credentials not configured');
      }
    }
  }

  static Future<_CommandResult> _runCommand(String command, List<String> args) async {
    final process = await Process.start(command, args);
    final stdout = await process.stdout.transform(utf8.decoder).join();
    final stderr = await process.stderr.transform(utf8.decoder).join();
    final exitCode = await process.exitCode;

    return _CommandResult(stdout, stderr, exitCode);
  }
}

class _CommandResult {
  final String stdout;
  final String stderr;
  final int exitCode;

  const _CommandResult(this.stdout, this.stderr, this.exitCode);
}

void main() async {
  await SetupVerifier.runAllChecks();
}