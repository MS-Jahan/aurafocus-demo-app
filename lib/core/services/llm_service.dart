import 'package:dio/dio.dart';
import '../utils/constants.dart';
import '../utils/logger.dart';

/// Request model for LLM evaluation
class LLMRequest {
  final String userPurpose;
  final String appName;
  final String packageName;
  final String usageHistory;
  final DateTime timestamp;

  LLMRequest({
    required this.userPurpose,
    required this.appName,
    required this.packageName,
    required this.usageHistory,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'userPurpose': userPurpose.trim(),
      'appName': appName,
      'packageName': packageName,
      'usageHistory': usageHistory,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  /// Generate system prompt for LLM
  String generatePrompt() {
    return '''You are an AI assistant helping users practice mindful app usage.
The user wants to open $appName and has stated their purpose.

User's Purpose: "$userPurpose"

$usageHistory

Evaluate if this purpose is valid and genuine. Then suggest an appropriate time allocation in minutes.
Consider:
1. Is the purpose specific and actionable?
2. Does it align with productive or meaningful use?
3. Based on the purpose complexity, how much time is realistically needed?
4. Previous usage patterns from history

Respond in JSON format:
{
  "approved": true/false,
  "allocatedTimeMinutes": number (5-60 minutes typical range),
  "reasoning": "Brief explanation of your decision",
  "importanceScore": number (1-10, where 10 is most important)
}''';
  }
}

/// Response model from LLM evaluation
class LLMResponse {
  final bool approved;
  final int allocatedTimeInSeconds;
  final String reasoning;
  final int importanceScore;
  final String? message;

  LLMResponse({
    required this.approved,
    required this.allocatedTimeInSeconds,
    required this.reasoning,
    required this.importanceScore,
    this.message,
  });

  factory LLMResponse.fromJson(Map<String, dynamic> json) {
    // Handle both minutes and seconds in response
    int timeInSeconds;
    if (json.containsKey('allocatedTimeMinutes')) {
      timeInSeconds = (json['allocatedTimeMinutes'] as int) * 60;
    } else if (json.containsKey('allocatedTimeInSeconds')) {
      timeInSeconds = json['allocatedTimeInSeconds'] as int;
    } else {
      throw FormatException('Missing time allocation in LLM response');
    }

    return LLMResponse(
      approved: json['approved'] as bool,
      allocatedTimeInSeconds: timeInSeconds,
      reasoning: json['reasoning'] as String,
      importanceScore: json['importanceScore'] as int? ?? 5,
      message: json['message'] as String?,
    );
  }

  /// Validate response data
  bool isValid() {
    return allocatedTimeInSeconds > 0 &&
        allocatedTimeInSeconds <= 7200 && // Max 2 hours
        importanceScore >= 1 &&
        importanceScore <= 10 &&
        reasoning.isNotEmpty;
  }
}

/// Service for LLM API communication
class LLMService {
  final Dio _dio;
  static final LLMService _instance = LLMService._internal();

  // Mock mode flag - set to false to use real API
  static const bool _useMockResponses = true;

  factory LLMService() => _instance;

  LLMService._internal() : _dio = Dio() {
    _dio.options.baseUrl = AppConstants.llmApiUrl;
    _dio.options.connectTimeout = const Duration(seconds: 30);
    _dio.options.receiveTimeout = const Duration(seconds: 30);
    _dio.options.headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    // Add logging interceptor
    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      error: true,
      logPrint: (obj) => AppLogger.debug('Dio: $obj'),
    ));
  }

  /// Evaluate user purpose and suggest time allocation
  Future<LLMResponse> evaluatePurpose({
    required String appName,
    required String packageName,
    required String userPurpose,
    required String usageHistory,
  }) async {
    try {
      AppLogger.info('Evaluating purpose for $appName: $userPurpose');

      // Create request
      final request = LLMRequest(
        userPurpose: userPurpose,
        appName: appName,
        packageName: packageName,
        usageHistory: usageHistory,
      );

      LLMResponse response;

      if (_useMockResponses) {
        // Use mock response for development
        response = await _getMockResponse(request);
      } else {
        // Make actual API call
        response = await _callLLMAPI(request);
      }

      // Validate response
      if (!response.isValid()) {
        throw FormatException('Invalid LLM response: ${response.reasoning}');
      }

      AppLogger.info(
        'LLM response: ${response.approved ? "Approved" : "Denied"}, '
        'Time: ${response.allocatedTimeInSeconds}s, '
        'Score: ${response.importanceScore}',
      );

      return response;
    } on DioException catch (e) {
      return _handleDioError(e);
    } catch (e) {
      AppLogger.error('Error evaluating purpose with LLM', e);
      return _getFallbackResponse(userPurpose);
    }
  }

  /// Make actual API call to LLM backend
  Future<LLMResponse> _callLLMAPI(LLMRequest request) async {
    try {
      final response = await _dio.post(
        '/evaluate',
        data: {
          'prompt': request.generatePrompt(),
          'context': request.toJson(),
        },
      );

      if (response.statusCode == 200) {
        return LLMResponse.fromJson(response.data);
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          message: 'API returned status ${response.statusCode}',
        );
      }
    } catch (e) {
      AppLogger.error('API call failed', e);
      rethrow;
    }
  }

  /// Get mock response for development/testing
  Future<LLMResponse> _getMockResponse(LLMRequest request) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 800));

    final wordCount = request.userPurpose.split(' ').length;
    final hasSpecificPurpose = wordCount >= 3;

    // Mock decision logic
    if (!hasSpecificPurpose) {
      return LLMResponse(
        approved: false,
        allocatedTimeInSeconds: 0,
        reasoning:
            'Purpose is too vague. Please be more specific about what you want to accomplish.',
        importanceScore: 1,
        message: 'Please provide a more detailed purpose',
      );
    }

    // Calculate time based on purpose complexity
    int timeInMinutes;
    int importance;

    if (request.userPurpose.toLowerCase().contains('urgent') ||
        request.userPurpose.toLowerCase().contains('important')) {
      timeInMinutes = 30;
      importance = 8;
    } else if (wordCount > 15) {
      timeInMinutes = 45;
      importance = 7;
    } else if (wordCount > 8) {
      timeInMinutes = 20;
      importance = 6;
    } else {
      timeInMinutes = 10;
      importance = 5;
    }

    return LLMResponse(
      approved: true,
      allocatedTimeInSeconds: timeInMinutes * 60,
      reasoning:
          'Your purpose is clear and seems reasonable. I\'ve allocated $timeInMinutes minutes based on the complexity of your stated goal.',
      importanceScore: importance,
      message: 'Approved for mindful usage',
    );
  }

  /// Handle Dio errors with user-friendly messages
  LLMResponse _handleDioError(DioException error) {
    String message;
    String reasoning;

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        message = 'Request timed out';
        reasoning = 'The AI service took too long to respond. Using default time allocation.';
        break;

      case DioExceptionType.connectionError:
        message = 'No internet connection';
        reasoning = 'Unable to reach the AI service. Please check your internet connection.';
        break;

      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode ?? 0;
        message = 'Server error ($statusCode)';
        reasoning = 'The AI service encountered an error. Using default time allocation.';
        break;

      default:
        message = 'Network error';
        reasoning = 'Unable to connect to AI service. Using default time allocation.';
    }

    AppLogger.warning('LLM API error: $message - ${error.message}');

    // Return fallback approval
    return LLMResponse(
      approved: true,
      allocatedTimeInSeconds: 900, // 15 minutes default
      reasoning: reasoning,
      importanceScore: 5,
      message: message,
    );
  }

  /// Get fallback response when all else fails
  LLMResponse _getFallbackResponse(String purpose) {
    final wordCount = purpose.split(' ').length;
    final time = _calculateDefaultTime(wordCount);

    return LLMResponse(
      approved: true,
      allocatedTimeInSeconds: time,
      reasoning: 'AI evaluation unavailable. Allocated time based on purpose length.',
      importanceScore: 5,
      message: 'Using fallback time allocation',
    );
  }

  /// Calculate default time based on purpose complexity
  int _calculateDefaultTime(int wordCount) {
    if (wordCount <= 3) {
      return 300; // 5 minutes
    } else if (wordCount <= 10) {
      return 900; // 15 minutes
    } else if (wordCount <= 20) {
      return 1800; // 30 minutes
    } else {
      return 2700; // 45 minutes
    }
  }
}
