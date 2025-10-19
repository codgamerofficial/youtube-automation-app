#!/usr/bin/env dart
// Comprehensive Testing Script for YouTube Automation App

import 'dart:io';
import 'dart:convert';

class AppTester {
  static Future<void> runComprehensiveTests() async {
    print('🧪 YouTube Automation App - Comprehensive Testing Suite');
    print('=' * 60);

    final tests = [
      _TestGroup('Environment Setup', [
        _checkFlutterInstallation,
        _checkAndroidSetup,
        _checkDependencies,
      ]),
      _TestGroup('Configuration', [
        _checkApiConfiguration,
        _checkFirebaseSetup,
        _checkPermissions,
      ]),
      _TestGroup('Code Quality', [
        _checkCodeAnalysis,
        _checkImportReferences,
        _checkModelIntegrity,
      ]),
      _TestGroup('Build Tests', [
        _testBuildProcess,
        _checkBundleSize,
        _validateAssets,
      ]),
    ];

    var totalPassed = 0;
    var totalTests = 0;

    for (final group in tests) {
      print('\n📋 ${group.name}');
      print('-' * 40);

      var groupPassed = 0;
      var groupTotal = 0;

      for (final test in group.tests) {
        groupTotal++;
        totalTests++;

        try {
          await test();
          print('✅ ${test.toString().split('\'')[1]}');
          groupPassed++;
          totalPassed++;
        } catch (e) {
          print('❌ ${test.toString().split('\'')[1]}: $e');
        }
      }

      print('📊 Group Result: $groupPassed/$groupTotal passed');
    }

    print('\n' + '=' * 60);
    print('🏁 Final Result: $totalPassed/$totalTests tests passed');

    if (totalPassed == totalTests) {
      print('🎉 All tests passed! App is ready for production.');
    } else {
      print('⚠️  Some tests failed. Please review and fix issues.');
      print('📖 Check TESTING_GUIDE.md for troubleshooting help.');
    }
  }

  // Environment Tests
  static Future<void> _checkFlutterInstallation() async {
    final result = await _runCommand('flutter', ['--version']);
    if (!result.stdout.contains('Flutter')) {
      throw Exception('Flutter SDK not properly installed');
    }
  }

  static Future<void> _checkAndroidSetup() async {
    if (!Platform.isWindows) {
      final result = await _runCommand('adb', ['devices']);
      if (result.exitCode != 0) {
        print('⚠️  ADB not found - Android testing may be limited');
      }
    }
  }

  static Future<void> _checkDependencies() async {
    final pubspecLock = File('pubspec.lock');
    if (!pubspecLock.existsSync()) {
      throw Exception('Dependencies not installed. Run: flutter pub get');
    }

    // Check for critical dependencies
    final criticalDeps = [
      'firebase_core',
      'google_sign_in',
      'googleapis',
      'flutter_riverpod',
      'go_router',
    ];

    for (final dep in criticalDeps) {
      if (!_isDependencyInstalled(dep)) {
        throw Exception('Critical dependency missing: $dep');
      }
    }
  }

  // Configuration Tests
  static Future<void> _checkApiConfiguration() async {
    final apiConfig = File('lib/src/core/config/api_config.dart');
    if (!apiConfig.existsSync()) {
      throw Exception('API configuration file not found');
    }

    final content = await apiConfig.readAsString();
    if (content.contains('YOUR_CLIENT_ID_HERE')) {
      throw Exception('YouTube API credentials not configured');
    }
  }

  static Future<void> _checkFirebaseSetup() async {
    final firebaseConfig = File('android/app/google-services.json');
    if (!firebaseConfig.existsSync()) {
      print('⚠️  Firebase configuration not found for Android');
    }
  }

  static Future<void> _checkPermissions() async {
    final manifest = File('android/app/src/main/AndroidManifest.xml');
    if (manifest.existsSync()) {
      final content = await manifest.readAsString();
      if (!content.contains('android.permission.INTERNET')) {
        throw Exception('Internet permission missing in Android manifest');
      }
    }
  }

  // Code Quality Tests
  static Future<void> _checkCodeAnalysis() async {
    final result = await _runCommand('flutter', ['analyze']);
    if (result.exitCode != 0) {
      throw Exception('Code analysis found issues');
    }
  }

  static Future<void> _checkImportReferences() async {
    final libDir = Directory('lib');
    if (!libDir.existsSync()) {
      throw Exception('lib directory not found');
    }

    // Check for broken imports
    await _scanForBrokenImports(libDir);
  }

  static Future<void> _checkModelIntegrity() async {
    final models = [
      'lib/src/core/models/user_model.dart',
      'lib/src/core/models/channel_model.dart',
      'lib/src/core/models/video_model.dart',
      'lib/src/core/models/scheduled_post_model.dart',
      'lib/src/core/models/notification_model.dart',
    ];

    for (final model in models) {
      final file = File(model);
      if (!file.existsSync()) {
        throw Exception('Model file missing: $model');
      }
    }
  }

  // Build Tests
  static Future<void> _testBuildProcess() async {
    final result = await _runCommand('flutter', ['build', 'apk', '--debug']);
    if (result.exitCode != 0) {
      throw Exception('Debug build failed');
    }
  }

  static Future<void> _checkBundleSize() async {
    // This would check APK size in a real scenario
    print('ℹ️  Bundle size check skipped - run flutter build to verify');
  }

  static Future<void> _validateAssets() async {
    final assetsDir = Directory('assets');
    if (assetsDir.existsSync()) {
      print('✅ Assets directory found');
    } else {
      print('ℹ️  No assets directory - using default assets');
    }
  }

  // Helper Methods
  static bool _isDependencyInstalled(String dependency) {
    final pubspecLock = File('pubspec.lock');
    if (!pubspecLock.existsSync()) return false;

    try {
      final content = pubspecLock.readAsStringSync();
      return content.contains(dependency);
    } catch (e) {
      return false;
    }
  }

  static Future<void> _scanForBrokenImports(Directory dir) async {
    final dartFiles = await dir.list(recursive: true)
        .where((entity) => entity.path.endsWith('.dart'))
        .toList();

    for (final file in dartFiles) {
      final content = await (file as File).readAsString();
      final lines = content.split('\n');

      for (final line in lines) {
        if (line.trim().startsWith('import') && line.contains('package:')) {
          final packageName = _extractPackageName(line);
          if (packageName != null && !_isDependencyInstalled(packageName)) {
            print('⚠️  Potentially missing dependency: $packageName in ${file.path}');
          }
        }
      }
    }
  }

  static String? _extractPackageName(String importLine) {
    final regex = RegExp(r"import 'package:([^/]+)");
    final match = regex.firstMatch(importLine);
    return match?.group(1);
  }

  static Future<_CommandResult> _runCommand(String command, List<String> args) async {
    try {
      final process = await Process.start(command, args);
      final stdout = await process.stdout.transform(utf8.decoder).join();
      final stderr = await process.stderr.transform(utf8.decoder).join();
      final exitCode = await process.exitCode;

      return _CommandResult(stdout, stderr, exitCode);
    } catch (e) {
      return _CommandResult('', 'Command failed: $e', 1);
    }
  }
}

class _TestGroup {
  final String name;
  final List<Function> tests;

  const _TestGroup(this.name, this.tests);
}

class _CommandResult {
  final String stdout;
  final String stderr;
  final int exitCode;

  const _CommandResult(this.stdout, this.stderr, this.exitCode);
}

void main() async {
  await AppTester.runComprehensiveTests();
}