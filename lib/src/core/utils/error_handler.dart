import 'package:flutter/material.dart';

class ErrorHandler {
  /// Handle and display errors in a user-friendly way
  static void handleError(
    BuildContext context,
    dynamic error, {
    String? title,
    String? message,
    VoidCallback? onRetry,
  }) {
    // Log error for debugging
    print('Error occurred: $error');

    // Show user-friendly error dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title ?? 'Error'),
        content: Text(message ?? _getErrorMessage(error)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
          if (onRetry != null)
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                onRetry();
              },
              child: const Text('Retry'),
            ),
        ],
      ),
    );
  }

  /// Get user-friendly error message from error object
  static String _getErrorMessage(dynamic error) {
    if (error == null) return 'An unknown error occurred';

    if (error is String) return error;

    // Handle specific error types
    if (error.toString().contains('network')) {
      return 'Network error. Please check your internet connection.';
    }

    if (error.toString().contains('permission')) {
      return 'Permission denied. Please check app permissions.';
    }

    if (error.toString().contains('auth')) {
      return 'Authentication failed. Please sign in again.';
    }

    if (error.toString().contains('quota')) {
      return 'API quota exceeded. Please try again later.';
    }

    if (error.toString().contains('file')) {
      return 'File error. Please check the selected file.';
    }

    return 'Something went wrong. Please try again.';
  }

  /// Handle async operations with error handling
  static Future<T> handleAsyncOperation<T>(
    BuildContext context,
    Future<T> Function() operation, {
    String? loadingMessage,
    String? successMessage,
    VoidCallback? onSuccess,
  }) async {
    try {
      // Show loading indicator if message provided
      if (loadingMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(loadingMessage)),
        );
      }

      final result = await operation();

      // Show success message if provided
      if (successMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(successMessage),
            backgroundColor: Colors.green,
          ),
        );
      }

      if (onSuccess != null) {
        onSuccess();
      }

      return result;
    } catch (e) {
      handleError(context, e);
      rethrow;
    }
  }

  /// Validate email format
  static String? validateEmail(String? email) {
    if (email == null || email.isEmpty) {
      return 'Email is required';
    }

    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(email)) {
      return 'Please enter a valid email address';
    }

    return null;
  }

  /// Validate password strength
  static String? validatePassword(String? password) {
    if (password == null || password.isEmpty) {
      return 'Password is required';
    }

    if (password.length < 6) {
      return 'Password must be at least 6 characters';
    }

    return null;
  }

  /// Validate video file
  static String? validateVideoFile(String? filePath) {
    if (filePath == null || filePath.isEmpty) {
      return 'Please select a video file';
    }

    final file = File(filePath);
    if (!file.existsSync()) {
      return 'Video file not found';
    }

    // Check file size (max 1GB for demo)
    final fileSize = file.lengthSync();
    if (fileSize > 1024 * 1024 * 1024) {
      return 'Video file too large. Maximum size is 1GB';
    }

    return null;
  }

  /// Validate YouTube API credentials
  static String? validateApiCredentials(String clientId, String clientSecret) {
    if (clientId.isEmpty || clientId.contains('YOUR_CLIENT_ID')) {
      return 'YouTube Client ID not configured';
    }

    if (clientSecret.isEmpty || clientSecret.contains('YOUR_CLIENT_SECRET')) {
      return 'YouTube Client Secret not configured';
    }

    return null;
  }

  /// Check if device has internet connection
  static Future<bool> hasInternetConnection() async {
    try {
      // Simple connectivity check
      return true; // In real app, use connectivity_plus package
    } catch (e) {
      return false;
    }
  }

  /// Validate scheduled post data
  static List<String> validateScheduledPost({
    required String title,
    required String description,
    required String videoPath,
    required String channelId,
    required DateTime scheduledDate,
  }) {
    final errors = <String>[];

    if (title.isEmpty) {
      errors.add('Title is required');
    }

    if (description.isEmpty) {
      errors.add('Description is required');
    }

    if (videoPath.isEmpty) {
      errors.add('Video file is required');
    }

    if (channelId.isEmpty) {
      errors.add('Channel selection is required');
    }

    if (scheduledDate.isBefore(DateTime.now())) {
      errors.add('Scheduled date must be in the future');
    }

    return errors;
  }
}

/// Global error handler for uncaught exceptions
void setupGlobalErrorHandler() {
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.dumpErrorToConsole(details);
    // In production, send to crash reporting service
  };

  // Handle platform errors
  PlatformDispatcher.instance.onError = (error, stack) {
    print('Platform error: $error');
    print('Stack trace: $stack');
    return true; // Return true to indicate error was handled
  };
}