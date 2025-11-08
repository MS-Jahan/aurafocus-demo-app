# Project Context

## Purpose
AuraFocus is a mindful app usage tracker that helps users reduce doom scrolling and improve digital wellbeing. The app uses LLM-powered AI to evaluate user intentions before opening social media apps, allocating appropriate time limits based on stated purposes. It provides real-time tracking, persistent notifications, and prompts users when time expires.

### Project Goals
- Help users become more intentional about social media usage
- Reduce unproductive screen time and doom scrolling
- Provide AI-powered time management guidance
- Create awareness through real-time usage tracking
- Enable users to build healthier digital habits

## Tech Stack
- **Flutter** (latest stable via Puro) - Cross-platform mobile framework
- **Dart** 3.5+ - Programming language
- **Android Native (Kotlin)** - For accessibility service and platform-specific features
- **Provider/Riverpod** - State management
- **Dio** - HTTP client for API communication
- **Hive** - Local database for session and usage data
- **SharedPreferences** - Simple key-value storage
- **permission_handler** - Permission management
- **flutter_local_notifications** - Persistent notifications
- **app_usage / usage_stats** - App usage tracking

### Minimum Requirements
- Android API 24+ (Android 7.0)
- Target SDK 34
- iOS support deferred to future versions

## Project Conventions

### Code Style
- Follow official Dart style guide and Flutter conventions
- Use `flutter analyze` before committing
- Run `dart analyze` or `flutter analyze` after implementing features
- Use meaningful variable and function names
- Prefer explicit types over `var` for public APIs
- Always use `const` constructors where possible
- Maximum line length: 120 characters
- Use trailing commas for better formatting

### Naming Conventions
- Files: snake_case (e.g., `permission_service.dart`)
- Classes: PascalCase (e.g., `PermissionService`)
- Variables/Functions: camelCase (e.g., `checkUsageStats`)
- Constants: camelCase with `k` prefix or UPPER_SNAKE_CASE for compile-time constants
- Private members: prefix with underscore (e.g., `_isLoading`)

### Architecture Patterns
- **Feature-first architecture**: Organize code by features, not layers
- **Repository pattern**: Separate data access from business logic
- **Service layer**: Business logic encapsulated in services
- **Provider for state management**: Simple, effective, and maintainable
- **Platform channels**: For Android-specific functionality
- **Single Responsibility Principle**: Each class has one clear purpose

### Directory Structure
```
lib/
├── core/           # Shared business logic
├── features/       # Feature modules
├── shared/         # Shared UI components
└── main.dart      # Entry point
```

### Testing Strategy
- Run `flutter analyze` after every feature implementation
- Manual testing on real Android devices (minimum API 24)
- Test all permission flows thoroughly
- Test app lifecycle and state restoration
- Verify accessibility service remains active
- Test with various social media apps
- Unit tests for services and business logic
- Integration tests for critical flows

### Git Workflow
- Commit messages format:
  ```
  <type>: <subject>

  <body>

  ```
- Commit types: feat, fix, refactor, docs, test, chore
- Commit frequently with meaningful messages
- Keep commits atomic and focused

## Domain Context

### Mindful App Usage
AuraFocus operates on the principle of **intentional usage** - making users pause and reflect before opening potentially addictive apps. The core flow is:

1. User attempts to open a social media app
2. App intercepts the launch and shows a prompt
3. User states their purpose for opening the app
4. LLM evaluates the purpose and allocates appropriate time
5. User proceeds with allocated time
6. Persistent notification shows remaining time
7. When time expires, user is prompted to reflect or request more time

### Key Concepts
- **Monitored Apps**: Social media apps that trigger the prompt (Instagram, Facebook, TikTok, etc.)
- **Purpose Prompt**: Full-screen overlay asking user to state their intention
- **Session**: A single instance of using a monitored app with allocated time
- **LLM Evaluation**: AI assessment of purpose legitimacy and importance
- **Time Allocation**: Duration granted based on stated purpose
- **Persistent Notification**: Non-dismissible notification showing countdown

### User Journey
1. **Onboarding**: Grant permissions (Usage Stats, Accessibility, Overlay, Notifications)
2. **First Launch**: App begins monitoring in background
3. **App Launch**: Opening monitored app triggers prompt
4. **Purpose Entry**: User types reason for using app
5. **LLM Response**: AI provides time allocation and approval
6. **Active Session**: Timer starts, notification appears
7. **Time Expiry**: Prompt shows usage duration, offers to request more time
8. **Re-prompting**: User can provide new reason for additional time

## Important Constraints

### Technical Constraints
- **Android-only** for minimal version (iOS deferred)
- **Minimum SDK 24** (Android 7.0) - cannot go lower due to accessibility APIs
- **Requires accessibility service** - critical for detecting app launches
- **Cannot programmatically enable accessibility** - user must manually enable in settings
- **Overlay permission required** - for showing prompt over apps
- **Foreground service** - needed to keep tracking active

### Privacy Constraints
- All usage data stored locally (GDPR compliant)
- No data sent to backend except purpose text to LLM
- Usage history only for user's own analysis
- No third-party analytics or tracking

### Performance Constraints
- Accessibility service must be lightweight (battery impact)
- Prompt must appear instantly (<500ms) when app launches
- Notification updates should not drain battery
- Local database queries must be fast

### UX Constraints
- Prompt must be non-dismissible (but user can cancel and not open app)
- Notification must be persistent during session
- Cannot block system apps or emergency services
- User must have clear way to disable tracking if needed

## External Dependencies

### Backend API (To Be Provided)
- **Purpose**: LLM proxy service for evaluating user intentions
- **Endpoint**: TBD (will be provided by backend team)
- **Authentication**: TBD
- **Request Format**: JSON with user purpose text, historical usage data, app context
- **Response Format**: JSON with approval status, allocated time (seconds), reason, importance score
- **Timeout**: 30 seconds maximum
- **Error Handling**: Graceful fallback if API unavailable

### Android System Services
- **UsageStatsManager**: For tracking app usage time
- **AccessibilityService**: For detecting app launches
- **NotificationManager**: For persistent notifications
- **WindowManager**: For overlay display

### Third-Party Packages
- All dependencies managed via pubspec.yaml
- Use latest stable versions compatible with Flutter
- Avoid packages with known security issues
- Prefer well-maintained packages with good documentation

## Development Workflow

### Using Puro
- Puro manages Flutter versions per-project
- Always use Puro commands instead of global Flutter
- Commands: `puro use`, `puro flutter`, `puro dart`

### Iterative Development
1. Follow OpenSpecs sequentially (01 → 02 → 03 → ...)
2. Complete one spec before moving to next
3. Run `flutter analyze` after each implementation
4. Test on real device frequently
5. Commit after each completed spec

### Quality Checks
- Code must pass `flutter analyze` with zero issues
- Manual testing required for each feature
- Verify permissions work correctly
- Test edge cases and error scenarios
- Ensure accessibility service remains active after reboot
