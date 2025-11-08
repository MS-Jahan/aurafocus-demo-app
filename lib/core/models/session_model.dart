import 'package:hive/hive.dart';

part 'session_model.g.dart';

/// Session status enum
@HiveType(typeId: 2)
enum SessionStatus {
  @HiveField(0)
  active,

  @HiveField(1)
  completed,

  @HiveField(2)
  exceeded,

  @HiveField(3)
  cancelled,
}

/// Model for storing usage session data
@HiveType(typeId: 1)
class SessionData extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String appName;

  @HiveField(2)
  final String packageName;

  @HiveField(3)
  final DateTime startTime;

  @HiveField(4)
  DateTime? endTime;

  @HiveField(5)
  final String userPurpose;

  @HiveField(6)
  final int allocatedTimeInSeconds;

  @HiveField(7)
  int actualDurationInSeconds;

  @HiveField(8)
  SessionStatus status;

  @HiveField(9)
  String? llmEvaluation;

  @HiveField(10)
  bool wasSuccessful;

  @HiveField(11)
  String? llmSuggestedTime;

  SessionData({
    required this.id,
    required this.appName,
    required this.packageName,
    required this.startTime,
    this.endTime,
    required this.userPurpose,
    required this.allocatedTimeInSeconds,
    this.actualDurationInSeconds = 0,
    this.status = SessionStatus.active,
    this.llmEvaluation,
    this.wasSuccessful = false,
    this.llmSuggestedTime,
  });

  /// Calculate if session exceeded allocated time
  bool get hasExceeded => actualDurationInSeconds > allocatedTimeInSeconds;

  /// Get remaining time in seconds
  int get remainingTimeInSeconds =>
      allocatedTimeInSeconds - actualDurationInSeconds;

  /// Get percentage of time used
  double get percentageUsed =>
      (actualDurationInSeconds / allocatedTimeInSeconds) * 100;

  /// Format for LLM consumption
  String toLLMFormat() {
    final duration = _formatDuration(actualDurationInSeconds);
    final allocated = _formatDuration(allocatedTimeInSeconds);
    final statusStr = status.name;

    return '''
Session for $appName ($packageName)
Purpose: $userPurpose
Allocated Time: $allocated
Actual Duration: $duration
Status: $statusStr
Started: ${startTime.toString().split('.')[0]}
${endTime != null ? 'Ended: ${endTime.toString().split('.')[0]}' : 'Ongoing'}
${llmEvaluation != null ? 'Evaluation: $llmEvaluation' : ''}
''';
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'appName': appName,
      'packageName': packageName,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'userPurpose': userPurpose,
      'allocatedTimeInSeconds': allocatedTimeInSeconds,
      'actualDurationInSeconds': actualDurationInSeconds,
      'status': status.name,
      'llmEvaluation': llmEvaluation,
      'wasSuccessful': wasSuccessful,
      'llmSuggestedTime': llmSuggestedTime,
    };
  }

  /// Create from JSON
  factory SessionData.fromJson(Map<String, dynamic> json) {
    return SessionData(
      id: json['id'] as String,
      appName: json['appName'] as String,
      packageName: json['packageName'] as String,
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: json['endTime'] != null
          ? DateTime.parse(json['endTime'] as String)
          : null,
      userPurpose: json['userPurpose'] as String,
      allocatedTimeInSeconds: json['allocatedTimeInSeconds'] as int,
      actualDurationInSeconds: json['actualDurationInSeconds'] as int,
      status: SessionStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => SessionStatus.active,
      ),
      llmEvaluation: json['llmEvaluation'] as String?,
      wasSuccessful: json['wasSuccessful'] as bool? ?? false,
      llmSuggestedTime: json['llmSuggestedTime'] as String?,
    );
  }

  String _formatDuration(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final secs = seconds % 60;

    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else if (minutes > 0) {
      return '${minutes}m';
    } else {
      return '${secs}s';
    }
  }

  @override
  String toString() {
    return 'SessionData(id: $id, app: $appName, purpose: $userPurpose, allocated: ${_formatDuration(allocatedTimeInSeconds)}, actual: ${_formatDuration(actualDurationInSeconds)}, status: ${status.name})';
  }
}
