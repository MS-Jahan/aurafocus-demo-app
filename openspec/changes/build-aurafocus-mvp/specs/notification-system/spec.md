# Persistent Notification System Specification

**Previous:** [Session Management](../session-management/spec.md)
**Next:** None (last spec)

---

## ADDED Requirements

### Requirement: Notification Channel Configuration
The system SHALL configure notification channel for persistent session timer notifications.

#### Scenario: Create notification channel
- **WHEN** app initializes on Android 8.0+
- **THEN** notification channel is created with unique ID
- **AND** channel name is "Session Timer"
- **AND** channel importance is set to HIGH for visibility
- **AND** channel description explains purpose

#### Scenario: Channel persistence
- **WHEN** notification channel is created
- **THEN** channel persists until app is uninstalled
- **AND** user can modify channel settings in system
- **AND** app respects user's channel preferences

### Requirement: Notification Permission Request
The system SHALL request notification permission on Android 13+ during onboarding.

#### Scenario: Request permission on Android 13+
- **WHEN** app runs on Android 13 or higher
- **THEN** POST_NOTIFICATIONS permission is requested
- **AND** permission is included in onboarding flow
- **AND** user must grant for notifications to work

#### Scenario: Graceful degradation on older Android
- **WHEN** app runs on Android 12 or lower
- **THEN** notification permission is not required
- **AND** notifications work without explicit permission
- **AND** no permission request is shown

### Requirement: Notification Service Implementation
The system SHALL provide NotificationService to create, update, and manage notifications.

#### Scenario: Service initialization
- **WHEN** NotificationService is created
- **THEN** notification manager is initialized
- **AND** notification channel is configured
- **AND** service is ready to display notifications

#### Scenario: Multiple notification prevention
- **WHEN** notification service is called multiple times
- **THEN** only one persistent notification is shown
- **AND** notification is updated rather than duplicated
- **AND** notification ID is consistent

### Requirement: Persistent Notification Display
The system SHALL display persistent, non-dismissible notification when session starts.

#### Scenario: Show notification on session start
- **WHEN** user session begins
- **THEN** persistent notification appears in status bar
- **AND** notification shows app icon and AuraFocus branding
- **AND** notification displays initial allocated time

#### Scenario: Non-dismissible configuration
- **WHEN** notification is displayed
- **THEN** notification is marked as ongoing
- **AND** user cannot swipe to dismiss
- **AND** notification remains visible throughout session

### Requirement: Timer Display in Notification
The system SHALL show remaining time in notification updated every second.

#### Scenario: Display remaining time
- **WHEN** notification is visible
- **THEN** remaining time is shown in MM:SS format
- **AND** format switches to H:MM:SS if over 1 hour
- **AND** time is clearly visible in notification

#### Scenario: Real-time updates
- **WHEN** timer is running
- **THEN** notification updates every second
- **AND** displayed time matches session timer
- **AND** updates occur even when app is backgrounded

#### Scenario: Update frequency optimization
- **WHEN** notification updates occur
- **THEN** updates are batched to minimize battery impact
- **AND** visual updates remain smooth and consistent
- **AND** performance is acceptable

### Requirement: Notification Content and Layout
The system SHALL design notification with clear information and branding.

#### Scenario: Notification title and text
- **WHEN** notification is displayed
- **THEN** title shows "AuraFocus Session Active"
- **AND** content text shows time remaining
- **AND** subtext may show target app name

#### Scenario: Notification icon
- **WHEN** notification appears
- **THEN** app icon is displayed in status bar
- **AND** large icon shows AuraFocus branding
- **AND** icons are clear at all sizes

#### Scenario: Notification style
- **WHEN** notification is shown
- **THEN** style uses BigTextStyle or custom layout
- **AND** countdown timer is prominently displayed
- **AND** notification is visually appealing

### Requirement: Notification Actions
The system SHALL provide optional action buttons in notification for quick access.

#### Scenario: End session action
- **WHEN** notification includes actions
- **THEN** "End Session" button may be provided
- **AND** tapping button ends session immediately
- **AND** user is prompted for confirmation

#### Scenario: Tap to open app
- **WHEN** user taps notification body
- **THEN** AuraFocus app opens to session screen
- **AND** current session details are displayed
- **AND** user can see full timer interface

### Requirement: Notification Priority and Importance
The system SHALL configure notification priority to ensure visibility without being disruptive.

#### Scenario: High priority for visibility
- **WHEN** notification is created
- **THEN** priority is set to HIGH or DEFAULT
- **AND** notification appears in status bar immediately
- **AND** notification is not hidden by system

#### Scenario: No sound or vibration
- **WHEN** notification is shown or updated
- **THEN** no sound is played for updates
- **AND** no vibration occurs for updates
- **AND** notification remains silent during countdown

### Requirement: Notification Removal on Session End
The system SHALL remove notification immediately when session ends.

#### Scenario: Remove on successful completion
- **WHEN** session time reaches zero
- **THEN** notification is cancelled and removed
- **AND** notification disappears from status bar
- **AND** cleanup is immediate

#### Scenario: Remove on user cancellation
- **WHEN** user manually ends session early
- **THEN** notification is removed
- **AND** no residual notifications remain

#### Scenario: Remove on app crash recovery
- **WHEN** app recovers from crash with no active session
- **THEN** stale notifications are cleaned up
- **AND** notification state is consistent with session state

### Requirement: Foreground Service Integration
The system SHALL integrate notification with foreground service for continuous tracking.

#### Scenario: Foreground service notification
- **WHEN** tracking service runs as foreground service
- **THEN** notification may serve as foreground service notification
- **AND** service remains active while notification is visible
- **AND** Android does not kill service

#### Scenario: Service lifecycle binding
- **WHEN** session starts
- **THEN** foreground service starts with notification
- **AND** service and notification lifecycles are synchronized
- **AND** both stop together when session ends

### Requirement: Battery Impact Optimization
The system SHALL minimize battery consumption from frequent notification updates.

#### Scenario: Efficient update mechanism
- **WHEN** notification updates every second
- **THEN** updates use minimal CPU and battery
- **AND** notification builder is reused
- **AND** unnecessary wake locks are avoided

#### Scenario: Background optimization
- **WHEN** device is in doze mode
- **THEN** notification updates respect doze restrictions
- **AND** service uses appropriate wake strategies
- **AND** battery drain is acceptable for use case

### Requirement: Notification Tap Handling
The system SHALL handle user taps on notification to open app to relevant screen.

#### Scenario: Tap notification during session
- **WHEN** user taps persistent notification
- **THEN** AuraFocus app opens or comes to foreground
- **AND** session details screen is displayed
- **AND** user sees remaining time and session info

#### Scenario: Pending intent configuration
- **WHEN** notification is created
- **THEN** PendingIntent is configured to open app
- **AND** intent includes session ID or relevant data
- **AND** navigation goes to correct screen
