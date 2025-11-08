import 'package:flutter/material.dart';
import '../../../core/models/session_model.dart';
import '../../../core/repositories/session_repository.dart';
import '../../../core/services/app_tracking_service.dart';
import '../../../core/utils/logger.dart';

/// Provider for managing usage statistics and tracking state
class UsageStatsProvider extends ChangeNotifier {
  final SessionRepository _sessionRepository = SessionRepository();
  final AppTrackingService _appTrackingService = AppTrackingService();

  List<SessionData> _allSessions = [];
  SessionData? _activeSession;
  bool _isLoading = false;
  String? _error;

  List<SessionData> get allSessions => _allSessions;
  SessionData? get activeSession => _activeSession;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasActiveSession => _activeSession != null;

  UsageStatsProvider() {
    _initialize();
  }

  /// Initialize the provider
  void _initialize() {
    // Set up app launch listener
    _appTrackingService.onAppLaunched = _handleAppLaunched;
    loadSessions();
  }

  /// Handle app launch event from tracking service
  void _handleAppLaunched(String packageName, String className, int timestamp) {
    AppLogger.info('UsageStatsProvider: App launched - $packageName');
    // This will be used in OpenSpec 04 to trigger intent interception
    notifyListeners();
  }

  /// Load all sessions from database
  Future<void> loadSessions() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _allSessions = _sessionRepository.getAllSessions();
      _activeSession = _sessionRepository.getActiveSession();
      AppLogger.info('Loaded ${_allSessions.length} sessions');
    } catch (e) {
      _error = 'Failed to load sessions: $e';
      AppLogger.error('Error loading sessions', e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Get sessions for a specific app
  List<SessionData> getSessionsForApp(String packageName) {
    return _sessionRepository.getSessionsByPackage(packageName);
  }

  /// Get sessions within a date range
  List<SessionData> getSessionsByDateRange(DateTime start, DateTime end) {
    return _sessionRepository.getSessionsByDateRange(start, end);
  }

  /// Get today's sessions
  List<SessionData> getTodaySessions() {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    return getSessionsByDateRange(startOfDay, endOfDay);
  }

  /// Get total usage time for an app (all time)
  int getTotalUsageTimeForApp(String packageName) {
    return _sessionRepository.getTotalUsageTimeForApp(packageName);
  }

  /// Get total usage time for today
  int getTodaysTotalUsageTime() {
    final todaySessions = getTodaySessions();
    return todaySessions.fold<int>(
      0,
      (total, session) => total + session.actualDurationInSeconds,
    );
  }

  /// Get usage statistics summary
  Map<String, dynamic> getUsageStatistics() {
    final todaySessions = getTodaySessions();
    final totalTimeToday = getTodaysTotalUsageTime();

    // Group by package
    final Map<String, int> appUsageMap = {};
    final Map<String, int> appSessionCount = {};

    for (var session in todaySessions) {
      appUsageMap[session.packageName] =
          (appUsageMap[session.packageName] ?? 0) +
              session.actualDurationInSeconds;
      appSessionCount[session.packageName] =
          (appSessionCount[session.packageName] ?? 0) + 1;
    }

    // Find most used app
    String? mostUsedApp;
    int maxTime = 0;
    appUsageMap.forEach((package, time) {
      if (time > maxTime) {
        maxTime = time;
        mostUsedApp = package;
      }
    });

    return {
      'totalTimeToday': totalTimeToday,
      'sessionsToday': todaySessions.length,
      'appsUsedToday': appUsageMap.length,
      'mostUsedApp': mostUsedApp,
      'mostUsedAppTime': maxTime,
      'appUsageMap': appUsageMap,
      'appSessionCount': appSessionCount,
    };
  }

  /// Start a new session
  Future<void> startSession(SessionData session) async {
    try {
      await _sessionRepository.saveSession(session);
      _activeSession = session;
      AppLogger.info('Session started: ${session.id}');
      await loadSessions();
    } catch (e) {
      _error = 'Failed to start session: $e';
      AppLogger.error('Error starting session', e);
      notifyListeners();
    }
  }

  /// Update active session
  Future<void> updateActiveSession(SessionData session) async {
    try {
      await _sessionRepository.updateSession(session);
      _activeSession = session;
      AppLogger.info('Session updated: ${session.id}');
      await loadSessions();
    } catch (e) {
      _error = 'Failed to update session: $e';
      AppLogger.error('Error updating session', e);
      notifyListeners();
    }
  }

  /// End active session
  Future<void> endActiveSession({required SessionStatus status}) async {
    if (_activeSession == null) {
      AppLogger.warning('No active session to end');
      return;
    }

    try {
      _activeSession!.endTime = DateTime.now();
      _activeSession!.status = status;

      await _sessionRepository.updateSession(_activeSession!);
      AppLogger.info('Session ended: ${_activeSession!.id}');

      _activeSession = null;
      await loadSessions();
    } catch (e) {
      _error = 'Failed to end session: $e';
      AppLogger.error('Error ending session', e);
      notifyListeners();
    }
  }

  /// Delete a session
  Future<void> deleteSession(String sessionId) async {
    try {
      await _sessionRepository.deleteSession(sessionId);
      AppLogger.info('Session deleted: $sessionId');
      await loadSessions();
    } catch (e) {
      _error = 'Failed to delete session: $e';
      AppLogger.error('Error deleting session', e);
      notifyListeners();
    }
  }

  /// Clear all sessions
  Future<void> clearAllSessions() async {
    try {
      await _sessionRepository.deleteAllSessions();
      AppLogger.info('All sessions cleared');
      await loadSessions();
    } catch (e) {
      _error = 'Failed to clear sessions: $e';
      AppLogger.error('Error clearing sessions', e);
      notifyListeners();
    }
  }

  /// Format duration for display
  String formatDuration(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final secs = seconds % 60;

    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else if (minutes > 0) {
      return '${minutes}m ${secs}s';
    } else {
      return '${secs}s';
    }
  }

  @override
  void dispose() {
    _appTrackingService.dispose();
    super.dispose();
  }
}
