# Intent Interception & Prompt Page Specification

**Previous:** [App Usage Tracking](../app-tracking/spec.md)
**Next:** [LLM Integration](../llm-integration/spec.md)

---

## ADDED Requirements

### Requirement: Overlay Permission Handling
The system SHALL request and manage overlay permission required to display prompts over other apps.

#### Scenario: Check overlay permission
- **WHEN** app checks if overlay permission is granted
- **THEN** system queries Permission.systemAlertWindow status
- **AND** returns boolean indicating if granted

#### Scenario: Request overlay permission
- **WHEN** user grants overlay permission
- **THEN** system requests Permission.systemAlertWindow
- **AND** user is directed to system settings
- **AND** permission status is refreshed when user returns

### Requirement: Purpose Prompt Screen UI
The system SHALL display full-screen overlay prompt when monitored app is launched, requesting user to state their purpose.

#### Scenario: Prompt screen appearance
- **WHEN** monitored app launch is detected
- **THEN** full-screen prompt overlay appears within 500ms
- **AND** prompt displays app name/icon being opened
- **AND** text input field is focused and ready for input
- **AND** underlying app is blocked from opening

#### Scenario: Prompt screen layout
- **WHEN** prompt is displayed
- **THEN** screen shows app branding at top
- **AND** message asks "Why do you want to open [AppName]?"
- **AND** multiline text input field is provided
- **AND** "Submit" button is prominently displayed
- **AND** "Cancel" option is available

### Requirement: User Purpose Input
The system SHALL collect user's stated purpose for opening the app with validation.

#### Scenario: Text input validation
- **WHEN** user types in purpose field
- **THEN** input is captured in real-time
- **AND** character count may be displayed
- **AND** submit button is enabled once text is entered

#### Scenario: Empty input handling
- **WHEN** user attempts to submit without entering text
- **THEN** submit button is disabled or shows validation message
- **AND** user cannot proceed without providing purpose

### Requirement: Loading State During LLM Processing
The system SHALL display loading indicator while waiting for LLM response.

#### Scenario: Loading state activation
- **WHEN** user submits purpose and LLM request is sent
- **THEN** loading indicator overlays the prompt screen
- **AND** submit button is disabled
- **AND** text input is disabled
- **AND** user cannot dismiss screen

#### Scenario: Loading timeout handling
- **WHEN** LLM request exceeds timeout (30 seconds)
- **THEN** error message is displayed
- **AND** user can retry or cancel
- **AND** default fallback time may be offered

### Requirement: Overlay Window Service
The system SHALL implement service to create and manage overlay window for prompt display.

#### Scenario: Show overlay window
- **WHEN** app launch is detected and overlay should be shown
- **THEN** overlay service creates window with TYPE_APPLICATION_OVERLAY
- **AND** window appears on top of all other apps
- **AND** window fills entire screen
- **AND** back button is intercepted

#### Scenario: Dismiss overlay window
- **WHEN** LLM approves and user should proceed
- **THEN** overlay window is removed
- **AND** target app is allowed to open
- **AND** session tracking begins

### Requirement: Cancel and Back Button Handling
The system SHALL allow users to cancel app opening and return to previous screen.

#### Scenario: Cancel button interaction
- **WHEN** user taps "Cancel" button on prompt
- **THEN** overlay is dismissed
- **AND** target app does NOT open
- **AND** user returns to their previous activity

#### Scenario: Back button press handling
- **WHEN** user presses device back button on prompt
- **THEN** same behavior as Cancel button occurs
- **AND** app opening is aborted
- **AND** user returns to previous screen

### Requirement: Instant Prompt Trigger
The system SHALL trigger prompt immediately when monitored app is launched with minimal delay.

#### Scenario: Launch detection to prompt timing
- **WHEN** user taps monitored app icon
- **THEN** app launch is detected within 100ms
- **AND** prompt overlay appears within 500ms total
- **AND** target app is blocked from opening fully

#### Scenario: Multiple rapid launches handling
- **WHEN** user rapidly taps multiple apps
- **THEN** only one prompt is shown at a time
- **AND** subsequent launches are queued or ignored
- **AND** debouncing prevents duplicate prompts

### Requirement: Cross-App Overlay Functionality
The system SHALL ensure prompt overlay works consistently across all monitored social media apps.

#### Scenario: Prompt for Instagram
- **WHEN** user opens Instagram
- **THEN** prompt appears with "Instagram" in message
- **AND** Instagram icon is displayed
- **AND** prompt functions identically to other apps

#### Scenario: Prompt for TikTok
- **WHEN** user opens TikTok
- **THEN** prompt appears with "TikTok" in message
- **AND** TikTok icon is displayed
- **AND** prompt functions identically to other apps

#### Scenario: Prompt for other monitored apps
- **WHEN** user opens any monitored app from constants list
- **THEN** prompt appears with correct app name and icon
- **AND** functionality is consistent across all apps
