import 'package:flutter/material.dart';
import '../models/permission_status_model.dart';
import 'permission_service.dart';
import '../utils/logger.dart';

class PermissionProvider extends ChangeNotifier {
  final PermissionService _permissionService = PermissionService();

  List<PermissionStatusModel> _permissions = [];
  bool _isLoading = false;
  bool _allGranted = false;

  List<PermissionStatusModel> get permissions => _permissions;
  bool get isLoading => _isLoading;
  bool get allGranted => _allGranted;

  /// Load all permission statuses
  Future<void> loadPermissionStatuses() async {
    _isLoading = true;
    notifyListeners();

    try {
      _permissions = await _permissionService.getAllPermissionStatuses();
      _allGranted = _permissions.every((p) => p.isGranted);
      AppLogger.info('Loaded permission statuses: ${_permissions.length}');
    } catch (e) {
      AppLogger.error('Error loading permissions', e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Request specific permission
  Future<void> requestPermission(PermissionType type) async {
    try {
      bool granted = false;

      switch (type) {
        case PermissionType.usageStats:
          granted = await _permissionService.requestUsageStatsPermission();
          break;
        case PermissionType.accessibility:
          await _permissionService.requestAccessibilityPermission();
          // Will need to check manually after user returns
          break;
        case PermissionType.overlay:
          granted = await _permissionService.requestOverlayPermission();
          break;
        case PermissionType.notification:
          granted = await _permissionService.requestNotificationPermission();
          break;
      }

      AppLogger.info('Permission $type requested: $granted');

      // Refresh statuses after request
      await Future.delayed(const Duration(milliseconds: 500));
      await loadPermissionStatuses();
    } catch (e) {
      AppLogger.error('Error requesting permission $type', e);
    }
  }

  /// Refresh permissions (called when app resumes)
  Future<void> refresh() async {
    await loadPermissionStatuses();
  }
}
