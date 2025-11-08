import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/permission_status_model.dart';
import '../utils/logger.dart';

class PermissionService {
  static const _platform = MethodChannel('com.aurafocus.app/permissions');

  /// Check if usage stats permission is granted
  Future<bool> checkUsageStatsPermission() async {
    try {
      final bool result =
          await _platform.invokeMethod('checkUsageStatsPermission');
      AppLogger.info('Usage stats permission: $result');
      return result;
    } catch (e) {
      AppLogger.error('Error checking usage stats permission', e);
      return false;
    }
  }

  /// Request usage stats permission
  Future<bool> requestUsageStatsPermission() async {
    try {
      final bool result =
          await _platform.invokeMethod('requestUsageStatsPermission');
      AppLogger.info('Usage stats permission requested: $result');
      return result;
    } catch (e) {
      AppLogger.error('Error requesting usage stats permission', e);
      return false;
    }
  }

  /// Check if accessibility service is enabled
  Future<bool> checkAccessibilityPermission() async {
    try {
      final bool result =
          await _platform.invokeMethod('checkAccessibilityService');
      AppLogger.info('Accessibility service enabled: $result');
      return result;
    } catch (e) {
      AppLogger.error('Error checking accessibility service', e);
      return false;
    }
  }

  /// Open accessibility settings
  Future<void> requestAccessibilityPermission() async {
    try {
      await _platform.invokeMethod('openAccessibilitySettings');
      AppLogger.info('Opened accessibility settings');
    } catch (e) {
      AppLogger.error('Error opening accessibility settings', e);
    }
  }

  /// Check overlay permission
  Future<bool> checkOverlayPermission() async {
    if (await Permission.systemAlertWindow.isGranted) {
      return true;
    }
    return false;
  }

  /// Request overlay permission
  Future<bool> requestOverlayPermission() async {
    final status = await Permission.systemAlertWindow.request();
    return status.isGranted;
  }

  /// Check notification permission
  Future<bool> checkNotificationPermission() async {
    if (await Permission.notification.isGranted) {
      return true;
    }
    return false;
  }

  /// Request notification permission
  Future<bool> requestNotificationPermission() async {
    final status = await Permission.notification.request();
    return status.isGranted;
  }

  /// Get all permission statuses
  Future<List<PermissionStatusModel>> getAllPermissionStatuses() async {
    final usageStats = await checkUsageStatsPermission();
    final accessibility = await checkAccessibilityPermission();
    final overlay = await checkOverlayPermission();
    final notification = await checkNotificationPermission();

    return [
      PermissionStatusModel.usageStats(usageStats),
      PermissionStatusModel.accessibility(accessibility),
      PermissionStatusModel.overlay(overlay),
      PermissionStatusModel.notification(notification),
    ];
  }

  /// Check if all permissions are granted
  Future<bool> areAllPermissionsGranted() async {
    final statuses = await getAllPermissionStatuses();
    return statuses.every((status) => status.isGranted);
  }
}
