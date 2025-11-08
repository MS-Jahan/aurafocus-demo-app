# Permissions & Onboarding Specification

**Previous:** [Project Setup](../project-setup/spec.md)
**Next:** [App Usage Tracking](../app-tracking/spec.md)

---

## ADDED Requirements

### Requirement: Permission Status Management
The system SHALL track and manage the status of all required permissions including Usage Stats, Accessibility Service, Overlay, and Notifications.

####  Scenario: Check all permissions
- **WHEN** app checks permission statuses
- **THEN** Usage Stats permission status is retrieved
- **AND** Accessibility Service enabled status is checked
- **AND** Overlay permission status is retrieved
- **AND** Notification permission status is retrieved

#### Scenario: All permissions granted
- **WHEN** all four required permissions are granted
- **THEN** system returns true for `areAllPermissionsGranted()`
- **AND** user can proceed to main app

### Requirement: Platform Channel Permission Integration
The system SHALL implement Android native methods via platform channels for checking and requesting Usage Stats and Accessibility permissions.

#### Scenario: Check Usage Stats permission via platform channel
- **WHEN** Flutter calls `checkUsageStatsPermission` method
- **THEN** native Android code checks AppOpsManager permission
- **AND** returns boolean result to Flutter

#### Scenario: Request Usage Stats permission
- **WHEN** user taps "Grant Permission" for Usage Stats
- **THEN** native Android code opens Settings.ACTION_USAGE_ACCESS_SETTINGS
- **AND** user is directed to system settings

#### Scenario: Check Accessibility Service status
- **WHEN** Flutter calls `checkAccessibilityService` method
- **THEN** native code checks if service is enabled in accessibility settings
- **AND** verifies AuraFocusAccessibilityService is in enabled services list

#### Scenario: Request Accessibility permission
- **WHEN** user taps "Grant Permission" for Accessibility
- **THEN** native code opens Settings.ACTION_ACCESSIBILITY_SETTINGS
- **AND** user is directed to accessibility settings

### Requirement: Permission State Management
The system SHALL provide reactive state management for permission statuses using Provider pattern.

#### Scenario: Load permission statuses
- **WHEN** PermissionProvider.loadPermissionStatuses() is called
- **THEN** all four permission statuses are fetched
- **AND** allGranted flag is updated based on results
- **AND** UI is notified of state changes

#### Scenario: Refresh permissions on app resume
- **WHEN** app returns to foreground after visiting settings
- **THEN** permission statuses are automatically refreshed
- **AND** UI updates to reflect current state

### Requirement: Onboarding Flow
The system SHALL guide first-time users through a welcome screen and permissions screen before accessing the main app.

#### Scenario: First launch shows welcome
- **WHEN** user launches app for the first time
- **THEN** splash screen appears for 2 seconds
- **AND** welcome screen is displayed with feature highlights
- **AND** "Get Started" button navigates to permissions screen

#### Scenario: Return user skips onboarding
- **WHEN** user has completed onboarding previously
- **THEN** splash screen appears briefly
- **AND** user is navigated directly to home screen
- **AND** onboarding screens are skipped

### Requirement: Welcome Screen Content
The system SHALL display a welcome screen explaining AuraFocus features and value proposition.

#### Scenario: Welcome screen display
- **WHEN** welcome screen is shown
- **THEN** app icon and branding are displayed
- **AND** three feature highlights are shown (Intentional Usage, AI Guidance, Stay Aware)
- **AND** "Get Started" button is prominently displayed

### Requirement: Permissions Screen Interface
The system SHALL display all required permissions with explanations, grant buttons, and instructions.

#### Scenario: Permissions screen layout
- **WHEN** permissions screen is displayed
- **THEN** all four permission cards are shown
- **AND** each card displays title, description, and grant status
- **AND** ungr anted permissions show "Grant Permission" button
- **AND** granted permissions show checkmark icon

#### Scenario: Permission card interaction
- **WHEN** user taps "Grant Permission" button
- **THEN** corresponding permission request flow is triggered
- **AND** user is taken to appropriate system settings
- **AND** card updates when user returns

#### Scenario: Permission instructions expansion
- **WHEN** user expands "How to grant" section
- **THEN** step-by-step instructions are displayed
- **AND** instructions include exact settings path

### Requirement: Onboarding Completion
The system SHALL mark onboarding as complete and navigate to home screen once all permissions are granted.

#### Scenario: All permissions granted enables continue
- **WHEN** all four permissions are granted
- **THEN** "Continue to App" button becomes enabled
- **AND** button text changes from disabled state message

#### Scenario: Complete onboarding navigation
- **WHEN** user taps "Continue to App" with all permissions granted
- **THEN** onboarding completion flag is saved to SharedPreferences
- **AND** user is navigated to home screen
- **AND** future app launches skip onboarding

### Requirement: Permission Card Widget
The system SHALL provide reusable permission card UI component with status indication and action buttons.

#### Scenario: Granted permission card appearance
- **WHEN** permission is granted
- **THEN** green checkmark icon is displayed
- **AND** grant button is hidden
- **AND** instructions section is collapsed

#### Scenario: Pending permission card appearance
- **WHEN** permission is not granted
- **THEN** outline circle icon is displayed in primary color
- **AND** "Grant Permission" button is visible
- **AND** expandable instructions section is available
