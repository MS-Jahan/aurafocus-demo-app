import 'package:flutter/services.dart';
import '../utils/constants.dart';
import '../utils/logger.dart';

/// Service for tracking app launches and usage via accessibility service
class AppTrackingService {
  static const platform = MethodChannel('com.aurafocus.app/app_tracking');
  static final AppTrackingService _instance = AppTrackingService._internal();

  factory AppTrackingService() => _instance;

  AppTrackingService._internal() {
    _setupMethodCallHandler();
  }

  // Callback for app launch events
  Function(String packageName, String className, int timestamp)? onAppLaunched;

  /// Set up method call handler to receive events from native code
  void _setupMethodCallHandler() {
    platform.setMethodCallHandler((call) async {
      try {
        if (call.method == 'onAppLaunched') {
          final String packageName = call.arguments['packageName'];
          final String className = call.arguments['className'] ?? '';
          final int timestamp = call.arguments['timestamp'];

          AppLogger.info(
              'App launched detected: $packageName at $timestamp');

          // Check if this is a monitored app
          if (isMonitoredApp(packageName)) {
            AppLogger.info('Monitored app detected: $packageName');
            onAppLaunched?.call(packageName, className, timestamp);
          } else {
            AppLogger.debug(
                'Non-monitored app ignored: $packageName');
          }
        }
      } catch (e) {
        AppLogger.error('Error handling method call: ${call.method}', e);
      }
    });
  }

  /// Check if package is in the monitored apps list
  bool isMonitoredApp(String packageName) {
    return AppConstants.monitoredPackages.contains(packageName);
  }

  /// Get list of monitored packages
  List<String> getMonitoredPackages() {
    return AppConstants.monitoredPackages;
  }

  /// Initialize the tracking service
  Future<void> initialize() async {
    try {
      AppLogger.info('Initializing app tracking service');
      // Any additional initialization can be done here
    } catch (e) {
      AppLogger.error('Error initializing app tracking service', e);
    }
  }

  /// Dispose of resources
  void dispose() {
    onAppLaunched = null;
  }
}
