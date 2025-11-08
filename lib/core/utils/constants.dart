class AppConstants {
  // API Configuration (placeholder - will be updated when backend is ready)
  static const String apiBaseUrl = 'https://api.aurafocus.com'; // TODO: Update
  static const String apiVersion = 'v1';
  static const int apiTimeout = 30000; // 30 seconds

  // LLM API Configuration (placeholder - will be configured in OpenSpec 05)
  static const String llmApiUrl = 'https://api.openai.com/v1'; // TODO: Update

  // App Settings
  static const String appName = 'AuraFocus';
  static const int minimumTimerSeconds = 60; // Minimum 1 minute
  static const int defaultTimerSeconds = 300; // Default 5 minutes

  // Monitored Apps (Social Media - will be configurable later)
  static const List<String> monitoredPackages = [
    'com.instagram.android',
    'com.facebook.katana',
    'com.twitter.android',
    'com.zhiliaoapp.musically', // TikTok
    'com.snapchat.android',
    'com.reddit.frontpage',
    'com.pinterest',
    'com.linkedin.android',
  ];

  // Notification
  static const String notificationChannelId = 'aurafocus_timer';
  static const String notificationChannelName = 'Session Timer';
  static const String notificationChannelDescription =
      'Shows remaining time for app usage session';

  // Storage Keys
  static const String keyOnboardingComplete = 'onboarding_complete';
  static const String keyPermissionsGranted = 'permissions_granted';
  static const String keyActiveSession = 'active_session';

  // Time Formatting
  static String formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '$hours:${twoDigits(minutes)}:${twoDigits(seconds)}';
    } else {
      return '$minutes:${twoDigits(seconds)}';
    }
  }
}
