# Implementation Tasks

## 1. Project Setup & Architecture
- [ ] 1.1 Install and configure Puro for Flutter version management
- [ ] 1.2 Create Flutter project with latest stable version
- [ ] 1.3 Configure project structure (core, features, shared folders)
- [ ] 1.4 Add all required dependencies to pubspec.yaml
- [ ] 1.5 Configure Android manifest with permissions
- [ ] 1.6 Set up base theme, colors, and constants
- [ ] 1.7 Create logger utility
- [ ] 1.8 Initialize git repository
- [ ] 1.9 Run `flutter analyze` and fix any issues
- [ ] 1.10 Verify project builds successfully

## 2. Permissions & Onboarding Flow
- [ ] 2.1 Create permission models and enums
- [ ] 2.2 Implement PermissionService with platform channels
- [ ] 2.3 Create Android native MainActivity.kt with permission checks
- [ ] 2.4 Implement PermissionProvider for state management
- [ ] 2.5 Build splash screen with onboarding check
- [ ] 2.6 Create welcome screen with feature highlights
- [ ] 2.7 Build permissions screen with permission cards
- [ ] 2.8 Implement permission request flows
- [ ] 2.9 Add lifecycle observer for permission refresh
- [ ] 2.10 Create placeholder home screen
- [ ] 2.11 Test all permission grant flows on device
- [ ] 2.12 Run `flutter analyze` and fix any issues

## 3. App Usage Tracking System
- [ ] 3.1 Create AppUsageData and SessionData models
- [ ] 3.2 Set up Hive database for local storage
- [ ] 3.3 Create usage and session repositories
- [ ] 3.4 Implement Android accessibility service (Kotlin)
- [ ] 3.5 Configure accessibility service in AndroidManifest.xml
- [ ] 3.6 Create AppTrackingService in Flutter
- [ ] 3.7 Implement app launch detection logic
- [ ] 3.8 Add monitored apps filtering
- [ ] 3.9 Implement usage duration tracking
- [ ] 3.10 Test accessibility service on device
- [ ] 3.11 Verify service remains active after reboot
- [ ] 3.12 Run `flutter analyze` and fix any issues

## 4. Intent Interception & Prompt Page
- [ ] 4.1 Request and handle overlay permission
- [ ] 4.2 Create purpose prompt screen UI
- [ ] 4.3 Implement overlay window service
- [ ] 4.4 Connect app launch detection to overlay trigger
- [ ] 4.5 Add text input for user purpose
- [ ] 4.6 Implement loading state while waiting for LLM
- [ ] 4.7 Add cancel/back button handling
- [ ] 4.8 Test prompt appears instantly on app launch
- [ ] 4.9 Verify overlay works across different apps
- [ ] 4.10 Run `flutter analyze` and fix any issues

## 5. LLM Integration & API Communication
- [ ] 5.1 Create API configuration and client
- [ ] 5.2 Define LLMRequest and LLMResponse models
- [ ] 5.3 Implement LLMService with error handling
- [ ] 5.4 Format user input and context for LLM
- [ ] 5.5 Parse and validate LLM responses
- [ ] 5.6 Handle API timeouts and failures gracefully
- [ ] 5.7 Add mock responses for testing (before backend ready)
- [ ] 5.8 Test with various input scenarios
- [ ] 5.9 Verify error handling works correctly
- [ ] 5.10 Run `flutter analyze` and fix any issues

## 6. Session Management & Timer System
- [ ] 6.1 Create SessionManager class
- [ ] 6.2 Implement session start with allocated time
- [ ] 6.3 Build countdown timer logic
- [ ] 6.4 Handle app backgrounding/foregrounding
- [ ] 6.5 Implement time expiry detection
- [ ] 6.6 Create time-up screen/dialog
- [ ] 6.7 Add "Request More Time" flow
- [ ] 6.8 Implement session state persistence
- [ ] 6.9 Handle app/device restarts during session
- [ ] 6.10 Connect session start to app opening
- [ ] 6.11 Test complete session lifecycle
- [ ] 6.12 Run `flutter analyze` and fix any issues

## 7. Persistent Notification System
- [ ] 7.1 Configure notification channels
- [ ] 7.2 Request notification permission (Android 13+)
- [ ] 7.3 Implement NotificationService
- [ ] 7.4 Create persistent notification with timer display
- [ ] 7.5 Update notification every second
- [ ] 7.6 Make notification non-dismissible during session
- [ ] 7.7 Add notification actions (optional)
- [ ] 7.8 Handle notification tap to return to app
- [ ] 7.9 Remove notification when session ends
- [ ] 7.10 Test notification updates and persistence
- [ ] 7.11 Verify battery impact is acceptable
- [ ] 7.12 Run `flutter analyze` and fix any issues

## 8. Integration & Testing
- [ ] 8.1 Test complete end-to-end flow
- [ ] 8.2 Test with multiple social media apps
- [ ] 8.3 Test permission denial scenarios
- [ ] 8.4 Test offline/no network scenarios
- [ ] 8.5 Test app switching during active session
- [ ] 8.6 Test device reboot during session
- [ ] 8.7 Verify accessibility service auto-starts
- [ ] 8.8 Check battery consumption
- [ ] 8.9 Test on Android API 24 (minimum)
- [ ] 8.10 Test on Android API 34 (target)
- [ ] 8.11 Run `flutter analyze` on entire project
- [ ] 8.12 Fix all warnings and errors

## 9. Documentation & Polish
- [ ] 9.1 Update README with setup instructions
- [ ] 9.2 Document API integration requirements
- [ ] 9.3 Add inline code comments
- [ ] 9.4 Create user guide for permissions
- [ ] 9.5 Document known limitations
- [ ] 9.6 Configure release build settings
- [ ] 9.7 Test release build on device
- [ ] 9.8 Prepare app icon and splash screen
- [ ] 9.9 Final code review
- [ ] 9.10 Create final commit
