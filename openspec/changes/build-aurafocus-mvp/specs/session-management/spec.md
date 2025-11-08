# Session Management & Timer System Specification

**Previous:** [LLM Integration](../llm-integration/spec.md)
**Next:** [Notification System](../notification-system/spec.md)

---

## ADDED Requirements

### Requirement: Session Manager Class
The system SHALL implement SessionManager to handle session lifecycle including creation, timing, and expiry.

#### Scenario: Create new session
- **WHEN** LLM approves user's purpose with time allocation
- **THEN** SessionManager creates new session with allocated seconds
- **AND** session includes app info, purpose, and LLM response
- **AND** session is saved to local database

#### Scenario: Multiple session prevention
- **WHEN** active session already exists
- **THEN** new session request is queued or rejected
- **AND** user is notified of existing session
- **AND** only one session can be active at a time

### Requirement: Countdown Timer Implementation
The system SHALL implement countdown timer that decrements remaining time every second during active session.

#### Scenario: Start countdown timer
- **WHEN** session begins
- **THEN** timer starts with allocated time in seconds
- **AND** timer decrements by 1 every second
- **AND** remaining time is broadcast to listeners

#### Scenario: Timer accuracy
- **WHEN** timer is running
- **THEN** time decreases accurately without drift
- **AND** timer continues even if app is backgrounded
- **AND** timer syncs correctly when app returns to foreground

### Requirement: App Opening After Approval
The system SHALL open the target app and start session immediately after LLM approval.

#### Scenario: Dismiss prompt and open app
- **WHEN** LLM approves and user taps "Start"
- **THEN** prompt overlay is dismissed
- **AND** target app intent is triggered
- **AND** target app opens in foreground
- **AND** session timer starts

#### Scenario: Target app launch confirmation
- **WHEN** target app is opened
- **THEN** app successfully launches and becomes visible
- **AND** session tracking begins
- **AND** user can interact with target app normally

### Requirement: Background/Foreground Handling
The system SHALL handle app lifecy cle changes while session is active, maintaining timer accuracy.

#### Scenario: App backgrounding during session
- **WHEN** AuraFocus app goes to background during active session
- **THEN** timer continues running
- **AND** session state is preserved
- **AND** notification continues updating

#### Scenario: App foregrounding during session
- **WHEN** AuraFocus app returns to foreground
- **THEN** current session state is restored
- **AND** remaining time is recalculated correctly
- **AND** UI updates with current time

#### Scenario: Target app switching during session
- **WHEN** user switches away from target app during session
- **THEN** timer may pause or continue based on policy
- **AND** session is not terminated prematurely
- **AND** user can return to target app

### Requirement: Time Expiry Detection
The system SHALL detect when allocated time reaches zero and notify user immediately.

#### Scenario: Countdown reaches zero
- **WHEN** remaining time reaches 0 seconds
- **THEN** timer stops
- **AND** time-up event is triggered
- **AND** time-up screen/dialog is displayed

#### Scenario: Time-up occurs in background
- **WHEN** time expires while AuraFocus is in background
- **THEN** notification indicates time is up
- **AND** user is prompted to return to AuraFocus
- **AND** target app may be closed or overlaid

### Requirement: Time-Up Screen UI
The system SHALL display time-up screen showing usage summary and options to request more time or exit.

#### Scenario: Time-up screen display
- **WHEN** allocated time expires
- **THEN** time-up screen appears as overlay or full screen
- **AND** screen shows total usage duration
- **AND** screen shows purpose that was stated
- **AND** summary of session is displayed

#### Scenario: Time-up screen options
- **WHEN** time-up screen is shown
- **THEN** "Request More Time" button is displayed
- **AND** "Exit App" or "Done" button is displayed
- **AND** user must choose one option to proceed

### Requirement: Request More Time Flow
The system SHALL allow users to request additional time by providing new purpose after time expires.

#### Scenario: Request more time trigger
- **WHEN** user taps "Request More Time" on time-up screen
- **THEN** purpose prompt reappears
- **AND** user can enter new reason
- **AND** previous purpose is cleared or shown for reference

#### Scenario: Re-evaluation by LLM
- **WHEN** user submits new purpose after time-up
- **THEN** new LLM request is sent with updated context
- **AND** historical data includes just-completed session
- **AND** LLM provides new time allocation

#### Scenario: Approval for additional time
- **WHEN** LLM approves additional time request
- **THEN** new session is created with new allocated time
- **AND** user returns to target app
- **AND** timer starts with new allocation

#### Scenario: Denial of additional time
- **WHEN** LLM denies additional time request
- **THEN** user is notified of denial with reason
- **AND** session ends
- **AND** user exits target app

### Requirement: Session State Persistence
The system SHALL save session state to handle app crashes or device restarts gracefully.

#### Scenario: Save session state periodically
- **WHEN** session is active
- **THEN** session state is saved every 5-10 seconds
- **AND** remaining time is persisted
- **AND** session metadata is saved

#### Scenario: Restore session after crash
- **WHEN** app restarts after crash during active session
- **THEN** saved session state is loaded
- **AND** remaining time is recalculated based on elapsed real time
- **AND** session continues or is marked expired

#### Scenario: Handle device reboot during session
- **WHEN** device reboots while session is active
- **THEN** session is marked as expired or terminated
- **AND** user is notified on next app open
- **AND** data is preserved for usage history

### Requirement: Session Lifecycle Events
The system SHALL emit events for session start, time update, and session end for listeners (UI, notifications).

#### Scenario: Session start event
- **WHEN** session begins
- **THEN** onSessionStart event is emitted
- **AND** listeners can initialize UI or services
- **AND** notification service starts

#### Scenario: Timer tick event
- **WHEN** timer decrements each second
- **THEN** onTimerTick event is emitted with remaining time
- **AND** notification updates with new time
- **AND** UI updates if visible

#### Scenario: Session end event
- **WHEN** session completes or is cancelled
- **THEN** onSessionEnd event is emitted with summary
- **AND** notification is removed
- **AND** cleanup occurs

### Requirement: Exit App Option
The system SHALL allow users to exit target app and end session voluntarily before time expires.

#### Scenario: Voluntary session end
- **WHEN** user chooses to exit app early
- **THEN** session is ended gracefully
- **AND** actual usage duration is recorded
- **AND** user returns to previous screen or home

#### Scenario: Recording partial usage
- **WHEN** session ends before allocated time
- **THEN** actual time used is saved to history
- **AND** unused time is not counted
- **AND** session is marked as user-terminated
