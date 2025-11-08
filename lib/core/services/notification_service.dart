import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../utils/constants.dart';
import '../utils/logger.dart';

/// Service for managing session timer notifications
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static const int _sessionNotificationId = 1;
  bool _isInitialized = false;

  factory NotificationService() => _instance;

  NotificationService._internal();

  /// Initialize notification service and channels
  Future<void> initialize() async {
    if (_isInitialized) {
      AppLogger.info('Notification service already initialized');
      return;
    }

    try {
      // Android initialization settings
      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');

      // iOS initialization settings (if needed later)
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );

      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      // Initialize plugin
      await _notifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );

      // Create notification channel for Android
      await _createNotificationChannel();

      _isInitialized = true;
      AppLogger.info('Notification service initialized');
    } catch (e) {
      AppLogger.error('Failed to initialize notification service', e);
      rethrow;
    }
  }

  /// Create Android notification channel
  Future<void> _createNotificationChannel() async {
    const channel = AndroidNotificationChannel(
      AppConstants.notificationChannelId,
      AppConstants.notificationChannelName,
      description: AppConstants.notificationChannelDescription,
      importance: Importance.high,
      playSound: false,
      enableVibration: false,
      showBadge: true,
    );

    await _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    AppLogger.info('Notification channel created');
  }

  /// Show persistent session notification
  Future<void> showSessionNotification({
    required String appName,
    required int remainingSeconds,
  }) async {
    if (!_isInitialized) {
      AppLogger.warning('Notification service not initialized');
      return;
    }

    try {
      final timeString = _formatTime(remainingSeconds);

      const androidDetails = AndroidNotificationDetails(
        AppConstants.notificationChannelId,
        AppConstants.notificationChannelName,
        channelDescription: AppConstants.notificationChannelDescription,
        importance: Importance.high,
        priority: Priority.high,
        ongoing: true, // Makes notification persistent
        autoCancel: false,
        playSound: false,
        enableVibration: false,
        showWhen: false,
        usesChronometer: false,
      );

      const notificationDetails = NotificationDetails(
        android: androidDetails,
      );

      await _notifications.show(
        _sessionNotificationId,
        'AuraFocus Session Active',
        '$appName - $timeString remaining',
        notificationDetails,
      );
    } catch (e) {
      AppLogger.error('Error showing session notification', e);
    }
  }

  /// Update notification with new remaining time
  Future<void> updateSessionNotification({
    required String appName,
    required int remainingSeconds,
  }) async {
    // Just call show again - it will update the existing notification
    await showSessionNotification(
      appName: appName,
      remainingSeconds: remainingSeconds,
    );
  }

  /// Cancel session notification
  Future<void> cancelSessionNotification() async {
    try {
      await _notifications.cancel(_sessionNotificationId);
      AppLogger.info('Session notification cancelled');
    } catch (e) {
      AppLogger.error('Error cancelling notification', e);
    }
  }

  /// Cancel all notifications
  Future<void> cancelAllNotifications() async {
    try {
      await _notifications.cancelAll();
      AppLogger.info('All notifications cancelled');
    } catch (e) {
      AppLogger.error('Error cancelling all notifications', e);
    }
  }

  /// Handle notification tap
  void _onNotificationTapped(NotificationResponse response) {
    AppLogger.info('Notification tapped: ${response.id}');
    // TODO: Navigate to session screen when implemented
  }

  /// Format time in MM:SS or H:MM:SS format
  String _formatTime(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final secs = seconds % 60;

    if (hours > 0) {
      return '${hours}h ${minutes}m ${secs}s';
    } else {
      return '${minutes}m ${secs}s';
    }
  }

  /// Check if initialized
  bool get isInitialized => _isInitialized;
}
