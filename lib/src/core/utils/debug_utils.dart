import 'dart:developer' as developer;

class DebugUtils {
  static const bool _isDebugMode = true; // Set to false for production

  /// Log debug messages only in debug mode
  static void log(String message, {String tag = 'DEBUG'}) {
    if (_isDebugMode) {
      developer.log('[$tag] $message');
    }
  }

  /// Log errors with stack trace
  static void logError(String message, {dynamic error, StackTrace? stackTrace}) {
    developer.log('ERROR: $message', error: error, stackTrace: stackTrace);
  }

  /// Log warnings
  static void logWarning(String message) {
    if (_isDebugMode) {
      developer.log('WARNING: $message');
    }
  }

  /// Log info messages
  static void logInfo(String message) {
    if (_isDebugMode) {
      developer.log('INFO: $message');
    }
  }

  /// Print current app state for debugging
  static void printAppState(dynamic state) {
    if (_isDebugMode) {
      log('App State: ${state.toString()}');
    }
  }

  /// Measure execution time of a function
  static Future<T> measureExecutionTime<T>(
    String label,
    Future<T> Function() function,
  ) async {
    if (!_isDebugMode) return function();

    final stopwatch = Stopwatch()..start();
    try {
      final result = await function();
      stopwatch.stop();
      log('$label completed in ${stopwatch.elapsedMilliseconds}ms');
      return result;
    } catch (e) {
      stopwatch.stop();
      log('$label failed after ${stopwatch.elapsedMilliseconds}ms: $e');
      rethrow;
    }
  }

  /// Synchronous execution time measurement
  static T measureSyncTime<T>(
    String label,
    T Function() function,
  ) {
    if (!_isDebugMode) return function();

    final stopwatch = Stopwatch()..start();
    try {
      final result = function();
      stopwatch.stop();
      log('$label completed in ${stopwatch.elapsedMilliseconds}ms');
      return result;
    } catch (e) {
      stopwatch.stop();
      log('$label failed after ${stopwatch.elapsedMilliseconds}ms: $e');
      rethrow;
    }
  }
}

/// Development-only widget for debugging UI
class DebugInfoWidget extends StatelessWidget {
  final Widget child;

  const DebugInfoWidget({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    if (!DebugUtils._isDebugMode) return child;

    return Stack(
      children: [
        child,
        Positioned(
          bottom: 8,
          right: 8,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'Screen: ${ModalRoute.of(context)?.settings.name ?? 'Unknown'}',
                  style: const TextStyle(color: Colors.white, fontSize: 10),
                ),
                Text(
                  'Size: ${MediaQuery.of(context).size.width.toInt()}x${MediaQuery.of(context).size.height.toInt()}',
                  style: const TextStyle(color: Colors.white, fontSize: 10),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Error boundary for catching and displaying errors in debug mode
class ErrorBoundary extends StatelessWidget {
  final Widget child;

  const ErrorBoundary({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    if (!DebugUtils._isDebugMode) return child;

    return child; // In debug mode, let errors bubble up for debugging
  }
}

/// Performance monitor widget
class PerformanceMonitor extends StatefulWidget {
  final Widget child;

  const PerformanceMonitor({
    super.key,
    required this.child,
  });

  @override
  State<PerformanceMonitor> createState() => _PerformanceMonitorState();
}

class _PerformanceMonitorState extends State<PerformanceMonitor> {
  int _frameCount = 0;
  DateTime _lastFrameTime = DateTime.now();

  @override
  void initState() {
    super.initState();
    if (DebugUtils._isDebugMode) {
      WidgetsBinding.instance.addPostFrameCallback(_onFrame);
    }
  }

  void _onFrame(Duration duration) {
    _frameCount++;
    final now = DateTime.now();
    final elapsed = now.difference(_lastFrameTime);

    if (elapsed.inSeconds >= 1) {
      final fps = (_frameCount / elapsed.inSeconds).round();
      DebugUtils.log('FPS: $fps', tag: 'PERF');

      _frameCount = 0;
      _lastFrameTime = now;
    }

    WidgetsBinding.instance.addPostFrameCallback(_onFrame);
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}