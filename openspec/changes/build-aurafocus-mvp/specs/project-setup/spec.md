# Project Setup Specification

**Previous:** None (first spec)
**Next:** [Permissions & Onboarding](../permissions-onboarding/spec.md)

---

## ADDED Requirements

### Requirement: Flutter Project Initialization
The system SHALL initialize a new Flutter project using Puro for version management with the latest stable Flutter version.

#### Scenario: Create new project with Puro
- **WHEN** developer runs `puro create` and `flutter create` commands
- **THEN** a new Flutter project is created with Android support
- **AND** project uses latest stable Flutter version managed by Puro
- **AND** project structure follows feature-first architecture

#### Scenario: Project structure creation
- **WHEN** project is initialized
- **THEN** directories are created for `core/`, `features/`, and `shared/` modules
- **AND** subdirectories include `api/`, `models/`, `services/`, `utils/`, and `repositories/`

### Requirement: Dependency Configuration
The system SHALL configure all required dependencies in pubspec.yaml for state management, API communication, local storage, permissions, and notifications.

#### Scenario: Install core dependencies
- **WHEN** `flutter pub get` is executed
- **THEN** provider, dio, hive, shared_preferences are installed
- **AND** permission_handler, app_usage, flutter_local_notifications are installed
- **AND** all dependencies are compatible with latest Flutter version

#### Scenario: Dev dependencies configuration
- **WHEN** development dependencies are configured
- **THEN** flutter_lints, hive_generator, and build_runner are included
- **AND** code analysis tools are available

### Requirement: Android Configuration
The system SHALL configure Android-specific settings including minimum SDK, target SDK, and required permissions in AndroidManifest.xml.

#### Scenario: Android SDK configuration
- **WHEN** android/app/build.gradle is configured
- **THEN** minSdk is set to 24 (Android 7.0)
- **AND** targetSdk is set to 34
- **AND** compileSdk is set to 34

#### Scenario: Permission declarations
- **WHEN** AndroidManifest.xml is configured
- **THEN** INTERNET permission is declared
- **AND** PACKAGE_USAGE_STATS permission is declared
- **AND** BIND_ACCESSIBILITY_SERVICE permission is declared
- **AND** SYSTEM_ALERT_WINDOW permission is declared
- **AND** POST_NOTIFICATIONS permission is declared
- **AND** FOREGROUND_SERVICE permissions are declared

### Requirement: Base Code Setup
The system SHALL provide base application code including theme configuration, constants, logger utility, and entry point.

#### Scenario: Theme and styling setup
- **WHEN** theme files are created
- **THEN** AppTheme provides both light and dark themes
- **AND** AppColors defines primary brand colors and status colors
- **AND** Material 3 design system is used

#### Scenario: Constants and utilities
- **WHEN** utility files are created
- **THEN** AppConstants defines API config, monitored apps list, and time limits
- **AND** AppLogger provides debug, info, warning, and error logging
- **AND** helper functions for time formatting are available

#### Scenario: Application entry point
- **WHEN** main.dart is executed
- **THEN** Flutter binding is initialized
- **AND** preferred orientations are set to portrait
- **AND** AuraFocusApp widget is launched with MaterialApp

### Requirement: Version Control Setup
The system SHALL initialize git repository with appropriate .gitignore and initial commit.

#### Scenario: Git initialization
- **WHEN** git repository is initialized
- **THEN** .gitignore includes Flutter defaults, environment files, and Puro directories
- **AND** initial commit includes all base code with proper commit message format

#### Scenario: Commit message format
- **WHEN** commits are made
- **THEN** messages follow format: `<type>: <subject>` with body
- **AND** commits include Claude Code and Happy co-authorship attribution

### Requirement: Code Quality Verification
The system SHALL pass Flutter static analysis without errors or warnings.

#### Scenario: Flutter analyze execution
- **WHEN** `flutter analyze` is run
- **THEN** analysis completes with zero errors
- **AND** analysis completes with zero warnings
- **AND** code follows Dart style guide

#### Scenario: Build verification
- **WHEN** `flutter build apk --debug` is executed
- **THEN** debug APK builds successfully
- **AND** APK can be installed on Android device
- **AND** app launches without crashes
