import '../database/hive_service.dart';
import '../models/session_model.dart';
import '../utils/logger.dart';

/// Repository for managing session data persistence
class SessionRepository {
  final HiveService _hiveService = HiveService();

  /// Save a new session
  Future<void> saveSession(SessionData session) async {
    try {
      final box = _hiveService.getSessionBox();
      await box.put(session.id, session);
      AppLogger.info('Session saved: ${session.id}');
    } catch (e) {
      AppLogger.error('Error saving session', e);
      rethrow;
    }
  }

  /// Update an existing session
  Future<void> updateSession(SessionData session) async {
    try {
      final box = _hiveService.getSessionBox();
      if (box.containsKey(session.id)) {
        await box.put(session.id, session);
        AppLogger.info('Session updated: ${session.id}');
      } else {
        throw Exception('Session not found: ${session.id}');
      }
    } catch (e) {
      AppLogger.error('Error updating session', e);
      rethrow;
    }
  }

  /// Get session by ID
  SessionData? getSession(String id) {
    try {
      final box = _hiveService.getSessionBox();
      return box.get(id);
    } catch (e) {
      AppLogger.error('Error getting session', e);
      return null;
    }
  }

  /// Get all sessions for a specific app package
  List<SessionData> getSessionsByPackage(String packageName) {
    try {
      final box = _hiveService.getSessionBox();
      final sessions = box.values
          .where((session) => session.packageName == packageName)
          .toList();

      // Sort by start time descending (most recent first)
      sessions.sort((a, b) => b.startTime.compareTo(a.startTime));

      return sessions;
    } catch (e) {
      AppLogger.error('Error getting sessions by package', e);
      return [];
    }
  }

  /// Get all sessions
  List<SessionData> getAllSessions() {
    try {
      final box = _hiveService.getSessionBox();
      final sessions = box.values.toList();

      // Sort by start time descending (most recent first)
      sessions.sort((a, b) => b.startTime.compareTo(a.startTime));

      return sessions;
    } catch (e) {
      AppLogger.error('Error getting all sessions', e);
      return [];
    }
  }

  /// Get active session (if any)
  SessionData? getActiveSession() {
    try {
      final box = _hiveService.getSessionBox();
      return box.values.firstWhere(
        (session) => session.status == SessionStatus.active,
        orElse: () => throw Exception('No active session'),
      );
    } catch (e) {
      return null;
    }
  }

  /// Get sessions within a date range
  List<SessionData> getSessionsByDateRange(DateTime start, DateTime end) {
    try {
      final box = _hiveService.getSessionBox();
      final sessions = box.values
          .where((session) =>
              session.startTime.isAfter(start) &&
              session.startTime.isBefore(end))
          .toList();

      sessions.sort((a, b) => b.startTime.compareTo(a.startTime));

      return sessions;
    } catch (e) {
      AppLogger.error('Error getting sessions by date range', e);
      return [];
    }
  }

  /// Delete session by ID
  Future<void> deleteSession(String id) async {
    try {
      final box = _hiveService.getSessionBox();
      await box.delete(id);
      AppLogger.info('Session deleted: $id');
    } catch (e) {
      AppLogger.error('Error deleting session', e);
      rethrow;
    }
  }

  /// Delete all sessions
  Future<void> deleteAllSessions() async {
    try {
      final box = _hiveService.getSessionBox();
      await box.clear();
      AppLogger.info('All sessions deleted');
    } catch (e) {
      AppLogger.error('Error deleting all sessions', e);
      rethrow;
    }
  }

  /// Get total usage time for an app
  int getTotalUsageTimeForApp(String packageName) {
    try {
      final sessions = getSessionsByPackage(packageName);
      return sessions.fold<int>(
        0,
        (total, session) => total + session.actualDurationInSeconds,
      );
    } catch (e) {
      AppLogger.error('Error calculating total usage time', e);
      return 0;
    }
  }

  /// Get usage history formatted for LLM
  String getUsageHistoryForLLM(String packageName, {int limit = 10}) {
    try {
      final sessions = getSessionsByPackage(packageName);
      final recentSessions = sessions.take(limit).toList();

      if (recentSessions.isEmpty) {
        return 'No previous usage history for $packageName';
      }

      final buffer = StringBuffer();
      buffer.writeln('Recent usage history for $packageName:');
      buffer.writeln();

      for (var session in recentSessions) {
        buffer.writeln(session.toLLMFormat());
        buffer.writeln('---');
      }

      return buffer.toString();
    } catch (e) {
      AppLogger.error('Error formatting usage history for LLM', e);
      return 'Error retrieving usage history';
    }
  }
}
