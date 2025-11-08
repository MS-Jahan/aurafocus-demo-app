# AuraFocus - Mindful App Usage Tracker

<div align="center">

![Flutter](https://img.shields.io/badge/Flutter-3.24.5-blue.svg)
![Dart](https://img.shields.io/badge/Dart-3.5.4-blue.svg)
![License](https://img.shields.io/badge/License-MIT-green.svg)

**Track your digital wellbeing with AI-powered mindfulness**

[Features](#features) • [Architecture](#architecture) • [Setup](#setup) • [Usage](#usage) • [Development](#development)

</div>

---

## 📱 Overview

AuraFocus is a mindful app usage tracker for Android that helps users develop healthier digital habits by requiring them to state their purpose before opening monitored apps. Using AI evaluation, it suggests appropriate time allocations and tracks usage patterns.

### Key Features

✨ **Purpose-Driven Usage**
- Intercepts app launches for monitored social media apps
- Requires users to state their intention before proceeding
- AI evaluation of stated purposes

⏱️ **Smart Time Management**
- LLM-powered time allocation based on purpose complexity
- Real-time countdown timer with notifications
- Session tracking with overtime monitoring

📊 **Usage Analytics**
- Comprehensive session history
- Daily usage statistics
- Success rate tracking

🔔 **Persistent Notifications**
- Non-dismissible timer notifications
- Real-time remaining time updates
- Quick access to session controls

---

## 🏗️ Architecture

AuraFocus follows Clean Architecture principles with a modular feature-based structure:

```
lib/
├── core/                      # Core business logic
│   ├── models/               # Domain models (SessionData)
│   ├── repositories/         # Data layer (Hive)
│   ├── services/             # Core services
│   │   ├── session_manager.dart    # Session lifecycle
│   │   ├── notification_service.dart
│   │   ├── llm_service.dart        # AI integration
│   │   └── app_tracking_service.dart
│   ├── database/             # Hive database
│   └── utils/                # Constants, logger
│
├── features/                  # Feature modules
│   ├── onboarding/           # Splash, welcome, permissions
│   ├── intent/               # Intent interception & prompts
│   ├── session/              # Session screens (time-up)
│   ├── tracking/             # Usage statistics
│   └── home/                 # Main dashboard
│
└── shared/                    # Shared UI components
    ├── themes/               # Material 3 theming
    └── widgets/              # Reusable widgets
```

### Tech Stack

- **Framework**: Flutter 3.24.5 / Dart 3.5.4
- **Database**: Hive (local NoSQL)
- **State Management**: Provider
- **Notifications**: flutter_local_notifications
- **HTTP Client**: Dio
- **UI**: Material 3

---

## 🚀 Setup

### Prerequisites

- Flutter SDK 3.24.5 or higher
- Dart SDK 3.5.4 or higher
- Android Studio / VS Code
- Android device or emulator (API level 26+)

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd aurafocus_demo_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure monitored apps** (optional)

   Edit `lib/core/utils/constants.dart` to customize monitored packages:
   ```dart
   static const List<String> monitoredPackages = [
     'com.instagram.android',
     'com.facebook.katana',
     // Add more package names...
   ];
   ```

4. **Configure LLM API** (for production)

   Update `lib/core/services/llm_service.dart`:
   ```dart
   static const bool _useMockResponses = false; // Use real API
   ```

   Update `lib/core/utils/constants.dart`:
   ```dart
   static const String llmApiUrl = 'https://your-llm-api.com';
   ```

5. **Build and run**
   ```bash
   flutter run
   ```

### Android Permissions

The app requires the following permissions (automatically requested on first launch):

- `PACKAGE_USAGE_STATS` - Track app usage
- `POST_NOTIFICATIONS` - Show session timer notifications
- `QUERY_ALL_PACKAGES` - Detect installed apps

---

## 📖 Usage

### First Time Setup

1. **Welcome Screen**: Introduction to AuraFocus
2. **Permissions**: Grant required Android permissions
3. **Home Dashboard**: View your usage statistics

### Starting a Session

1. **Launch a monitored app** (e.g., Instagram, Twitter)
2. **State your purpose**: Enter why you want to use the app
   - Be specific (e.g., "Check messages from my team")
   - Vague purposes may be rejected
3. **AI Evaluation**: The system analyzes your purpose and allocates time
4. **Session starts**: Timer begins, notification appears

### During a Session

- **Persistent notification** shows remaining time
- **Progress updates** every second
- **Home screen** displays active session banner
- **Timer continues** even if time expires (overtime tracking)

### When Time Expires

- **Time-up screen** automatically appears
- Three options:
  - **I'm Done**: Mark session as successful
  - **Request More Time**: Ask for additional minutes
  - **Continue Anyway**: Keep using (not recommended)

### Viewing History

- Navigate to **History** tab on home screen
- View all past sessions with:
  - App name and purpose
  - Allocated vs actual time
  - Success status
  - LLM evaluation notes

---

## 🔧 Development

### Project Structure

All features follow the OpenSpec format (see `openspec/` directory):

1. **OpenSpec 01**: Project Setup
2. **OpenSpec 02**: Permissions & Onboarding
3. **OpenSpec 03**: App Usage Tracking
4. **OpenSpec 04**: Intent Interception
5. **OpenSpec 05**: LLM Integration
6. **OpenSpec 06**: Session Management
7. **OpenSpec 07**: Notification System

### Key Components

#### SessionManager
Manages active session lifecycle:
```dart
final sessionManager = context.read<SessionManager>();

// Start a session
await sessionManager.startSession(session);

// Get remaining time
final remaining = sessionManager.remainingSeconds;

// End session
await sessionManager.endSession(wasSuccessful: true);
```

#### NotificationService
Handles persistent notifications:
```dart
final notificationService = NotificationService();

// Initialize (in main.dart)
await notificationService.initialize();

// Show notification
await notificationService.showSessionNotification(
  appName: 'Instagram',
  remainingSeconds: 600,
);
```

#### LLMService
Evaluates user purposes:
```dart
final llmService = LLMService();

final response = await llmService.evaluatePurpose(
  appName: 'Instagram',
  packageName: 'com.instagram.android',
  userPurpose: 'Check messages from my team',
  usageHistory: historyString,
);

if (response.approved) {
  print('Allocated time: ${response.allocatedTimeInSeconds}s');
}
```

### Running Tests

```bash
# Run all tests
flutter test

# Run with coverage
flutter test --coverage
```

### Code Quality

```bash
# Analyze code
flutter analyze

# Format code
flutter format lib/

# Check for unused dependencies
flutter pub deps
```

---

## 🎨 Customization

### Theming

Material 3 themes are defined in `lib/shared/themes/app_theme.dart`:

```dart
class AppTheme {
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.deepPurple,
      brightness: Brightness.light,
    ),
  );
}
```

### Monitored Apps

Add or remove apps in `lib/core/utils/constants.dart`:

```dart
static const List<String> monitoredPackages = [
  'com.instagram.android',      // Instagram
  'com.facebook.katana',         // Facebook
  'com.twitter.android',         // Twitter
  'com.zhiliaoapp.musically',   // TikTok
  'com.snapchat.android',       // Snapchat
  'com.reddit.frontpage',       // Reddit
];
```

### Time Limits

Adjust default time limits in `lib/core/utils/constants.dart`:

```dart
static const int minimumTimerSeconds = 60;  // 1 minute
static const int defaultTimerSeconds = 300; // 5 minutes
```

---

## 🐛 Troubleshooting

### Permissions Not Working

1. Go to Android Settings → Apps → AuraFocus
2. Grant "Usage Access" permission manually
3. Restart the app

### Notifications Not Showing

1. Check notification permissions in Android settings
2. Ensure NotificationService is initialized in main.dart
3. Verify notification channel is created

### Session Not Restoring

1. Check Hive database initialization
2. Verify SessionManager.restoreSession() is called in HomeScreen
3. Check logs for errors: `flutter logs`

---

## 📝 Known Limitations

- **Android only** (iOS support planned)
- **Mock LLM responses** (production API integration required)
- **Basic intent interception** (no foreground service yet)
- **Limited to pre-configured apps** (custom app selection coming)

---

## 🛣️ Roadmap

- [ ] iOS support
- [ ] Real LLM API integration
- [ ] Foreground service for robust intent interception
- [ ] Custom app monitoring configuration
- [ ] Weekly/monthly insights with AI analysis
- [ ] Usage goal setting and achievements
- [ ] Data export and backup

---

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

---

## 🙏 Acknowledgments

- Built with Flutter and Material 3
- Uses Hive for local storage
- LLM integration ready (OpenAI compatible)

---

## 📞 Support

For issues, questions, or contributions:

1. Check existing issues
2. Create a new issue with detailed description
3. Include logs and screenshots if applicable

---

<div align="center">

**Made with ❤️ for digital wellbeing**

Generated with [Claude Code](https://claude.ai/code) via [Happy](https://happy.engineering)

</div>
