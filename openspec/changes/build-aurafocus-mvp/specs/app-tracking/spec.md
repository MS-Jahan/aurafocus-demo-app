# App Usage Tracking Specification

**Previous:** [Permissions & Onboarding](../permissions-onboarding/spec.md)
**Next:** [Intent Interception](../intent-interception/spec.md)

---

## ADDED Requirements

### Requirement: Usage Data Models
The system SHALL define data models for storing app usage information and session data.

#### Scenario: AppUsageData model structure
- **WHEN** app usage is recorded
- **THEN** AppUsageData contains app name, package name, duration, and timestamp
- **AND** data can be serialized for storage
- **AND** data can be formatted for LLM consumption

#### Scenario: SessionData model structure
- **WHEN** usage session is created
- **THEN** SessionData contains app info, start/end time, purpose, and allocated time
- **AND** session includes LLM evaluation results
- **AND** session can be persisted and restored

### Requirement: Local Database Setup
The system SHALL configure Hive database for local storage of usage and session data.

#### Scenario: Hive initialization
- **WHEN** app starts
- **THEN** Hive is initialized with Flutter
- **AND** type adapters are registered for custom models
- **AND** boxes are opened for usage and session data

#### Scenario: Data persistence
- **WHEN** session or usage data is saved
- **THEN** data is stored locally in Hive database
- **AND** data persists across app restarts
- **AND** data can be queried efficiently

### Requirement: Android Accessibility Service
The system SHALL implement accessibility service in Android native code to detect app launches in real-time.

#### Scenario: Accessibility service configuration
- **WHEN** accessibility service is defined
- **THEN** AuraFocusAccessibilityService extends AccessibilityService
- **AND** service configuration XML defines event types (TYPE_WINDOW_STATE_CHANGED)
- **AND** AndroidManifest.xml declares service with proper permissions

#### Scenario: App launch detection
- **WHEN** user opens any app
- **THEN** accessibility service receives window state changed event
- **AND** service extracts package name of launched app
- **AND** service sends package name to Flutter via method channel

#### Scenario: Service lifecycle management
- **WHEN** accessibility service is enabled by user
- **THEN** service starts automatically
- **AND** service continues running in background
- **AND** service restarts after device reboot

### Requirement: App Tracking Service
The system SHALL provide Flutter service to process app launch events and track monitored apps.

#### Scenario: Monitored apps filtering
- **WHEN** app launch is detected
- **THEN** AppTrackingService checks if package is in monitored list
- **AND** only social media apps trigger tracking
- **AND** system apps and non-monitored apps are ignored

#### Scenario: Launch event processing
- **WHEN** monitored app is launched
- **THEN** tracking service records launch timestamp
- **AND** service triggers intent interception flow
- **AND** usage session preparation begins

### Requirement: Usage Duration Tracking
The system SHALL track how long users spend in monitored apps during each session.

#### Scenario: Session duration calculation
- **WHEN** user opens monitored app
- **THEN** start time is recorded
- **AND** duration is calculated when app is closed or time expires
- **AND** total duration is saved to session data

#### Scenario: Historical usage aggregation
- **WHEN** historical usage is queried
- **THEN** all past sessions for an app are retrieved
- **AND** total usage time is calculated
- **AND** data is formatted for LLM context

### Requirement: Repository Pattern Implementation
The system SHALL implement repository classes to abstract data access for usage and session data.

#### Scenario: Save session data
- **WHEN** repository.saveSession() is called
- **THEN** session data is validated
- **AND** data is stored in Hive database
- **AND** success confirmation is returned

#### Scenario: Retrieve usage history
- **WHEN** repository.getUsageHistory() is called with app package
- **THEN** all sessions for that app are retrieved from database
- **AND** sessions are sorted by timestamp
- **AND** data is returned as list of SessionData objects

### Requirement: Foreground Service Configuration
The system SHALL configure foreground service to keep tracking active continuously.

#### Scenario: Foreground service setup
- **WHEN** tracking needs to run continuously
- **THEN** foreground service is configured in AndroidManifest
- **AND** service type is set to "specialUse" for app usage tracking
- **AND** service can run in background without being killed

#### Scenario: Service notification
- **WHEN** foreground service is active
- **THEN** persistent notification indicates tracking is active
- **AND** notification cannot be dismissed by user
- **AND** notification is removed when tracking stops
