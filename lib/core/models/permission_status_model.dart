enum PermissionType {
  usageStats,
  accessibility,
  overlay,
  notification,
}

class PermissionStatusModel {
  final PermissionType type;
  final bool isGranted;
  final String title;
  final String description;
  final String settingsInstructions;

  const PermissionStatusModel({
    required this.type,
    required this.isGranted,
    required this.title,
    required this.description,
    required this.settingsInstructions,
  });

  PermissionStatusModel copyWith({bool? isGranted}) {
    return PermissionStatusModel(
      type: type,
      isGranted: isGranted ?? this.isGranted,
      title: title,
      description: description,
      settingsInstructions: settingsInstructions,
    );
  }

  static PermissionStatusModel usageStats(bool granted) {
    return PermissionStatusModel(
      type: PermissionType.usageStats,
      isGranted: granted,
      title: 'Usage Stats Access',
      description: 'Required to track which apps you use and for how long',
      settingsInstructions:
          'Settings > Apps > Special app access > Usage access > AuraFocus',
    );
  }

  static PermissionStatusModel accessibility(bool granted) {
    return PermissionStatusModel(
      type: PermissionType.accessibility,
      isGranted: granted,
      title: 'Accessibility Service',
      description: 'Required to detect when you open social media apps',
      settingsInstructions:
          'Settings > Accessibility > Downloaded apps > AuraFocus',
    );
  }

  static PermissionStatusModel overlay(bool granted) {
    return PermissionStatusModel(
      type: PermissionType.overlay,
      isGranted: granted,
      title: 'Display Over Other Apps',
      description: 'Required to show the purpose prompt when opening apps',
      settingsInstructions:
          'Settings > Apps > Special app access > Display over other apps > AuraFocus',
    );
  }

  static PermissionStatusModel notification(bool granted) {
    return PermissionStatusModel(
      type: PermissionType.notification,
      isGranted: granted,
      title: 'Notifications',
      description: 'Required to show timer countdown notifications',
      settingsInstructions: 'Settings > Apps > AuraFocus > Notifications',
    );
  }
}
