import 'package:hive/hive.dart';

part 'app_usage_model.g.dart';

/// Model for storing app usage information
@HiveType(typeId: 0)
class AppUsageData extends HiveObject {
  @HiveField(0)
  final String appName;

  @HiveField(1)
  final String packageName;

  @HiveField(2)
  final int durationInSeconds;

  @HiveField(3)
  final DateTime timestamp;

  @HiveField(4)
  final String? appIcon; // Base64 encoded icon or null

  AppUsageData({
    required this.appName,
    required this.packageName,
    required this.durationInSeconds,
    required this.timestamp,
    this.appIcon,
  });

  /// Format for LLM consumption
  String toLLMFormat() {
    final duration = _formatDuration(durationInSeconds);
    final date = timestamp.toString().split('.')[0];
    return 'App: $appName ($packageName), Duration: $duration, Time: $date';
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'appName': appName,
      'packageName': packageName,
      'durationInSeconds': durationInSeconds,
      'timestamp': timestamp.toIso8601String(),
      'appIcon': appIcon,
    };
  }

  /// Create from JSON
  factory AppUsageData.fromJson(Map<String, dynamic> json) {
    return AppUsageData(
      appName: json['appName'] as String,
      packageName: json['packageName'] as String,
      durationInSeconds: json['durationInSeconds'] as int,
      timestamp: DateTime.parse(json['timestamp'] as String),
      appIcon: json['appIcon'] as String?,
    );
  }

  String _formatDuration(int seconds) {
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
  String toString() {
    return 'AppUsageData(appName: $appName, package: $packageName, duration: ${_formatDuration(durationInSeconds)}, time: $timestamp)';
  }
}
