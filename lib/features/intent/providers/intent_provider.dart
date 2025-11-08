import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../../core/models/session_model.dart';
import '../../../core/repositories/session_repository.dart';
import '../../../core/services/llm_service.dart';
import '../../../core/utils/logger.dart';

/// Provider for managing intent interception and session creation
class IntentProvider extends ChangeNotifier {
  final LLMService _llmService = LLMService();
  final SessionRepository _sessionRepository = SessionRepository();
  final Uuid _uuid = const Uuid();

  bool _isProcessing = false;
  String? _error;

  bool get isProcessing => _isProcessing;
  String? get error => _error;

  /// Process user intent and create session
  Future<SessionData?> processIntent({
    required String appName,
    required String packageName,
    required String userPurpose,
  }) async {
    _isProcessing = true;
    _error = null;
    notifyListeners();

    try {
      AppLogger.info('Processing intent for $appName: $userPurpose');

      // Get usage history for context
      final historyForLLM = _sessionRepository.getUsageHistoryForLLM(packageName, limit: 5);

      // Call LLM to evaluate purpose and get suggested time
      final llmResponse = await _llmService.evaluatePurpose(
        appName: appName,
        packageName: packageName,
        userPurpose: userPurpose,
        usageHistory: historyForLLM,
      );

      if (!llmResponse.approved) {
        _error = llmResponse.message ?? 'Purpose not approved';
        _isProcessing = false;
        notifyListeners();
        return null;
      }

      // Create new session
      final session = SessionData(
        id: _uuid.v4(),
        appName: appName,
        packageName: packageName,
        startTime: DateTime.now(),
        userPurpose: userPurpose,
        allocatedTimeInSeconds: llmResponse.allocatedTimeInSeconds,
        status: SessionStatus.active,
        llmEvaluation: llmResponse.reasoning,
        llmSuggestedTime: _formatDuration(llmResponse.allocatedTimeInSeconds),
      );

      // Save session
      await _sessionRepository.saveSession(session);
      AppLogger.info('Session created: ${session.id}');

      _isProcessing = false;
      notifyListeners();

      return session;
    } catch (e) {
      _error = 'Failed to process intent: $e';
      AppLogger.error('Error processing intent', e);
      _isProcessing = false;
      notifyListeners();
      return null;
    }
  }

  /// Update session duration (called periodically during usage)
  Future<void> updateSessionDuration(
    String sessionId,
    int durationInSeconds,
  ) async {
    try {
      final session = _sessionRepository.getSession(sessionId);
      if (session == null) {
        AppLogger.warning('Session not found: $sessionId');
        return;
      }

      session.actualDurationInSeconds = durationInSeconds;

      // Check if exceeded
      if (session.hasExceeded && session.status == SessionStatus.active) {
        session.status = SessionStatus.exceeded;
        AppLogger.warning('Session exceeded allocated time: $sessionId');
      }

      await _sessionRepository.updateSession(session);
    } catch (e) {
      AppLogger.error('Error updating session duration', e);
    }
  }

  /// End active session
  Future<void> endSession({
    required String sessionId,
    required bool wasSuccessful,
  }) async {
    try {
      final session = _sessionRepository.getSession(sessionId);
      if (session == null) {
        AppLogger.warning('Session not found: $sessionId');
        return;
      }

      session.endTime = DateTime.now();
      session.wasSuccessful = wasSuccessful;

      if (session.status == SessionStatus.active) {
        session.status = SessionStatus.completed;
      }

      await _sessionRepository.updateSession(session);
      AppLogger.info('Session ended: $sessionId (successful: $wasSuccessful)');

      notifyListeners();
    } catch (e) {
      AppLogger.error('Error ending session', e);
    }
  }

  String _formatDuration(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;

    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else {
      return '${minutes}m';
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
