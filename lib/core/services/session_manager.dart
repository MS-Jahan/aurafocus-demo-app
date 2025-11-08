import 'dart:async';
import 'package:flutter/material.dart';
import '../models/session_model.dart';
import '../repositories/session_repository.dart';
import 'notification_service.dart';
import '../utils/logger.dart';

/// Manages active session lifecycle, timer, and notifications
class SessionManager extends ChangeNotifier {
  final SessionRepository _sessionRepository = SessionRepository();
  final NotificationService _notificationService = NotificationService();

  Timer? _timer;
  SessionData? _activeSession;
  int _elapsedSeconds = 0;

  SessionData? get activeSession => _activeSession;
  int get remainingSeconds {
    if (_activeSession == null) return 0;
    return _activeSession!.allocatedTimeInSeconds - _elapsedSeconds;
  }

  int get elapsedSeconds => _elapsedSeconds;
  bool get hasActiveSession => _activeSession != null;
  bool get hasExceededTime => remainingSeconds <= 0;

  /// Start a new session with timer and notification
  Future<void> startSession(SessionData session) async {
    try {
      // Check if there's already an active session
      if (_activeSession != null) {
        AppLogger.warning('Attempted to start session while one is active');
        throw Exception('A session is already active');
      }

      AppLogger.info('Starting session: ${session.id}');

      // Save session to database
      await _sessionRepository.saveSession(session);

      // Set as active
      _activeSession = session;
      _elapsedSeconds = 0;

      // Start timer
      _startTimer();

      // Show notification
      await _notificationService.showSessionNotification(
        appName: session.appName,
        remainingSeconds: remainingSeconds,
      );

      notifyListeners();
      AppLogger.info('Session started successfully');
    } catch (e) {
      AppLogger.error('Error starting session', e);
      rethrow;
    }
  }

  /// Start countdown timer
  void _startTimer() {
    _timer?.cancel();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      if (_activeSession == null) {
        timer.cancel();
        return;
      }

      _elapsedSeconds++;

      // Update session duration in database
      _activeSession!.actualDurationInSeconds = _elapsedSeconds;
      await _sessionRepository.updateSession(_activeSession!);

      // Update notification
      await _notificationService.updateSessionNotification(
        appName: _activeSession!.appName,
        remainingSeconds: remainingSeconds,
      );

      // Check if time expired
      if (hasExceededTime && _activeSession!.status == SessionStatus.active) {
        _activeSession!.status = SessionStatus.exceeded;
        await _sessionRepository.updateSession(_activeSession!);
        AppLogger.warning('Session time exceeded');
        // Timer continues for tracking over-time usage
      }

      notifyListeners();
    });

    AppLogger.info('Timer started');
  }

  /// Pause the timer (not ending session)
  void pauseTimer() {
    _timer?.cancel();
    _timer = null;
    AppLogger.info('Timer paused');
    notifyListeners();
  }

  /// Resume the timer
  void resumeTimer() {
    if (_activeSession != null && _timer == null) {
      _startTimer();
      AppLogger.info('Timer resumed');
    }
  }

  /// End active session
  Future<void> endSession({
    required bool wasSuccessful,
    SessionStatus? finalStatus,
  }) async {
    if (_activeSession == null) {
      AppLogger.warning('No active session to end');
      return;
    }

    try {
      AppLogger.info('Ending session: ${_activeSession!.id}');

      // Stop timer
      _timer?.cancel();
      _timer = null;

      // Update session
      _activeSession!.endTime = DateTime.now();
      _activeSession!.actualDurationInSeconds = _elapsedSeconds;
      _activeSession!.wasSuccessful = wasSuccessful;
      _activeSession!.status = finalStatus ??
          (hasExceededTime ? SessionStatus.exceeded : SessionStatus.completed);

      await _sessionRepository.updateSession(_activeSession!);

      // Cancel notification
      await _notificationService.cancelSessionNotification();

      // Clear active session
      _activeSession = null;
      _elapsedSeconds = 0;

      notifyListeners();
      AppLogger.info('Session ended successfully');
    } catch (e) {
      AppLogger.error('Error ending session', e);
      rethrow;
    }
  }

  /// Get formatted remaining time
  String getFormattedRemainingTime() {
    final remaining = remainingSeconds;
    if (remaining <= 0) return '0:00';

    final minutes = remaining ~/ 60;
    final seconds = remaining % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  /// Get formatted elapsed time
  String getFormattedElapsedTime() {
    final minutes = _elapsedSeconds ~/ 60;
    final seconds = _elapsedSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  /// Get percentage of time used
  double getProgressPercentage() {
    if (_activeSession == null) return 0.0;
    final allocated = _activeSession!.allocatedTimeInSeconds;
    if (allocated == 0) return 1.0;
    return (_elapsedSeconds / allocated).clamp(0.0, 1.0);
  }

  /// Restore session from database (after app restart)
  Future<void> restoreSession() async {
    try {
      final session = _sessionRepository.getActiveSession();
      if (session == null) {
        AppLogger.info('No active session to restore');
        return;
      }

      // Calculate elapsed time based on real time
      final now = DateTime.now();
      final elapsed = now.difference(session.startTime).inSeconds;

      // Check if session should still be active
      if (elapsed >= session.allocatedTimeInSeconds + 600) {
        // Session is more than 10 minutes over - mark as expired
        session.status = SessionStatus.exceeded;
        session.endTime = now;
        await _sessionRepository.updateSession(session);
        AppLogger.info('Restored session was expired');
        return;
      }

      // Restore session
      _activeSession = session;
      _elapsedSeconds = elapsed;

      // Restart timer
      _startTimer();

      // Show notification
      await _notificationService.showSessionNotification(
        appName: session.appName,
        remainingSeconds: remainingSeconds,
      );

      notifyListeners();
      AppLogger.info('Session restored: ${session.id}');
    } catch (e) {
      AppLogger.error('Error restoring session', e);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
