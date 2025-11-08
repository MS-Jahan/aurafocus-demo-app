import 'package:dio/dio.dart';
import '../utils/constants.dart';
import '../utils/logger.dart';

/// Response from LLM evaluation
class LLMEvaluationResponse {
  final bool approved;
  final int suggestedTimeInSeconds;
  final String? message;
  final String? reasoning;

  LLMEvaluationResponse({
    required this.approved,
    required this.suggestedTimeInSeconds,
    this.message,
    this.reasoning,
  });
}

/// Service for LLM API communication
/// Full implementation will be in OpenSpec 05
class LLMService {
  final Dio _dio = Dio();
  static final LLMService _instance = LLMService._internal();

  factory LLMService() => _instance;

  LLMService._internal() {
    _dio.options.baseUrl = AppConstants.llmApiUrl;
    _dio.options.connectTimeout = const Duration(seconds: 30);
    _dio.options.receiveTimeout = const Duration(seconds: 30);
  }

  /// Evaluate user purpose and suggest time allocation
  /// This is a placeholder implementation
  Future<LLMEvaluationResponse> evaluatePurpose({
    required String appName,
    required String packageName,
    required String userPurpose,
    required String usageHistory,
  }) async {
    try {
      AppLogger.info('Evaluating purpose for $appName: $userPurpose');

      // TODO: Implement actual LLM API call in OpenSpec 05
      // For now, return a default approval with suggested time

      // Simulate API delay
      await Future.delayed(const Duration(seconds: 1));

      // Default: approve with 15 minutes
      final suggestedTime = _calculateDefaultTime(userPurpose);

      AppLogger.info('Purpose approved with ${suggestedTime}s');

      return LLMEvaluationResponse(
        approved: true,
        suggestedTimeInSeconds: suggestedTime,
        message: 'Approved for mindful usage',
        reasoning: 'Based on your stated purpose, this seems reasonable',
      );
    } catch (e) {
      AppLogger.error('Error evaluating purpose with LLM', e);

      // Fallback: approve with default time on error
      return LLMEvaluationResponse(
        approved: true,
        suggestedTimeInSeconds: 900, // 15 minutes default
        message: 'Approved (fallback)',
        reasoning: 'LLM service unavailable, using default time',
      );
    }
  }

  /// Calculate default time based on purpose length (simple heuristic)
  int _calculateDefaultTime(String purpose) {
    final wordCount = purpose.split(' ').length;

    if (wordCount <= 3) {
      return 300; // 5 minutes for very short purposes
    } else if (wordCount <= 10) {
      return 900; // 15 minutes for short purposes
    } else if (wordCount <= 20) {
      return 1800; // 30 minutes for detailed purposes
    } else {
      return 3600; // 1 hour for very detailed purposes
    }
  }

  /// Format usage history for LLM context
  String formatUsageHistoryForLLM(List<Map<String, dynamic>> sessions) {
    if (sessions.isEmpty) {
      return 'No previous usage history available.';
    }

    final buffer = StringBuffer();
    buffer.writeln('Previous usage sessions:');

    for (var session in sessions.take(5)) {
      buffer.writeln('- Purpose: ${session['purpose']}');
      buffer.writeln('  Duration: ${session['duration']}');
      buffer.writeln('  Outcome: ${session['outcome']}');
    }

    return buffer.toString();
  }
}
