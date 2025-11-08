# Change Proposal: Build AuraFocus MVP

## Why

Users struggle with unproductive social media usage and doom scrolling, leading to wasted time and decreased productivity. There's a need for a mindful app usage tracker that helps users become intentional about their screen time by requiring them to state their purpose before opening social media apps, with AI-powered time allocation based on legitimacy of the stated purpose.

## What Changes

This change introduces the complete minimal viable product (MVP) for AuraFocus, a Flutter-based Android app that:

- **Project Setup**: Initialize Flutter project with Puro, configure dependencies, set up architecture
- **Permission Management**: Implement onboarding flow with Usage Stats, Accessibility Service, Overlay, and Notification permissions
- **App Usage Tracking**: Create accessibility service to detect app launches and track usage duration
- **Intent Interception**: Show full-screen prompt overlay when monitored social media apps are opened
- **LLM Integration**: Connect to backend API for evaluating user intentions and allocating time
- **Session Management**: Track active sessions with countdown timers and handle time expiry
- **Persistent Notifications**: Display non-dismissible notifications showing remaining time

All components will be built from scratch as this is a greenfield project.

## Impact

### Affected Specs
This change creates the following new capabilities:
- `project-setup` - Flutter project initialization and architecture
- `permissions-onboarding` - Permission management and onboarding flow
- `app-tracking` - App usage tracking with accessibility service
- `intent-interception` - Overlay prompts for app launches
- `llm-integration` - Backend API communication for AI evaluation
- `session-management` - Timer and session lifecycle management
- `notification-system` - Persistent notification system

### Affected Code
This is a new project, creating:
- Complete Flutter application structure under `lib/`
- Android native code for accessibility service and permissions
- Platform channel integration for Flutter-Android communication
- Local database schema for usage tracking and session data
- UI components for onboarding, prompts, and home screens

### User Impact
- Users will be able to track their social media usage
- Users must grant 4 critical permissions during onboarding
- Users will be prompted to state purpose before opening monitored apps
- Users will receive AI-determined time allocations
- Users will see persistent notifications during active sessions
- Users can request more time when allocated time expires

### Technical Impact
- Requires Android API 24+ (Android 7.0)
- Uses accessibility service (battery consideration)
- Requires backend API endpoint (to be provided later)
- Data stored locally for privacy
- Foreground service runs continuously when monitoring
