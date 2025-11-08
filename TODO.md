# AuraFocus - Comprehensive To-Do List

## Overview
This document outlines all tasks required to build the minimal version of AuraFocus, a mindful app usage tracker that uses LLM to evaluate user intentions and allocate appropriate time limits for app usage.

---

## Phase 1: Project Setup & Architecture

### 1.1 Flutter Project Initialization
- [ ] Set up Puro for Flutter version management
- [ ] Create new Flutter project with latest stable version
- [ ] Configure project structure (features, core, shared folders)
- [ ] Set up pubspec.yaml with initial dependencies
- [ ] Configure Android-specific settings (minimum SDK, permissions)
- [ ] Set up git repository and .gitignore

### 1.2 Dependencies & Packages
- [ ] Add `flutter_accessibility_service` or equivalent for app usage tracking
- [ ] Add `app_usage` package for monitoring app usage
- [ ] Add `permission_handler` for managing permissions
- [ ] Add `http` or `dio` for API communication
- [ ] Add `shared_preferences` or `hive` for local data storage
- [ ] Add `provider` or `riverpod` for state management
- [ ] Add `flutter_local_notifications` for persistent notifications
- [ ] Add `android_intent_plus` or equivalent for intent handling

### 1.3 Project Structure
- [ ] Create feature folders: onboarding, permissions, tracking, prompt, session, notifications
- [ ] Create core folders: api, models, services, utils
- [ ] Create shared folders: widgets, constants, themes
- [ ] Set up routing/navigation structure

---

## Phase 2: Permissions & Onboarding Flow

### 2.1 Permission Models & Services
- [ ] Create PermissionStatus model
- [ ] Create PermissionService class to handle all permission requests
- [ ] Implement accessibility service permission check
- [ ] Implement usage stats permission check
- [ ] Implement notification permission check
- [ ] Implement overlay permission check (for prompt page)
- [ ] Create method to check if all required permissions are granted

### 2.2 Onboarding UI
- [ ] Design welcome/splash screen
- [ ] Create permissions explanation screen
- [ ] Create homepage with prominent permission grant buttons
- [ ] Implement individual permission request flows
- [ ] Add visual indicators for granted/pending permissions
- [ ] Create navigation to main app after all permissions granted

### 2.3 Accessibility Service Setup
- [ ] Create AccessibilityService implementation (Android native)
- [ ] Configure AndroidManifest.xml for accessibility service
- [ ] Implement service connection detection
- [ ] Create UI to guide user to enable accessibility service in settings

---

## Phase 3: App Usage Tracking System

### 3.1 Usage Tracking Models
- [ ] Create AppUsageData model (app name, package name, duration, timestamp)
- [ ] Create SessionData model (app, start time, end time, purpose, allocated time)
- [ ] Create UsageStats model for aggregated data

### 3.2 Tracking Service Implementation
- [ ] Create AppTrackingService class
- [ ] Implement method to get currently running foreground app
- [ ] Implement method to track app launch events
- [ ] Implement method to record app usage duration
- [ ] Create list of monitored apps (social media apps)
- [ ] Implement filtering logic to only track specific apps

### 3.3 Data Storage
- [ ] Set up local database (Hive or SQLite)
- [ ] Create repository for storing usage data
- [ ] Implement methods to save session data
- [ ] Implement methods to retrieve historical usage data
- [ ] Format usage data for LLM consumption

---

## Phase 4: Intent Interception & Prompt Page

### 4.1 App Launch Detection
- [ ] Implement listener for app launch events via accessibility service
- [ ] Create logic to detect when monitored app is launched
- [ ] Implement debouncing to prevent multiple triggers

### 4.2 Prompt Page UI
- [ ] Design full-screen prompt page overlay
- [ ] Create text input field for user to enter purpose
- [ ] Add "Submit" or "Continue" button
- [ ] Add loading indicator while waiting for LLM response
- [ ] Add error handling UI for API failures
- [ ] Implement "Cancel" option to exit without opening app

### 4.3 Overlay Implementation
- [ ] Request SYSTEM_ALERT_WINDOW permission
- [ ] Create overlay window service
- [ ] Implement method to show prompt page as overlay
- [ ] Handle back button press on prompt page
- [ ] Ensure overlay appears immediately on app launch

---

## Phase 5: LLM Integration & API Communication

### 5.1 API Client Setup
- [ ] Create API configuration class (base URL, endpoints)
- [ ] Implement API client with error handling
- [ ] Create request/response models
- [ ] Implement authentication if required

### 5.2 LLM Request Handler
- [ ] Create LLMService class
- [ ] Implement method to format user input + context for LLM
- [ ] Include historical usage data in LLM prompt
- [ ] Send request to backend API
- [ ] Parse LLM response (approval, time allocation, importance score)
- [ ] Handle API errors and timeouts

### 5.3 Response Processing
- [ ] Create LLMResponse model (isApproved, allocatedTime, reason, importance)
- [ ] Implement validation of LLM response
- [ ] Handle edge cases (rejection, zero time allocation)
- [ ] Store LLM decision with session data

---

## Phase 6: Session Management & Timer System

### 6.1 Session Controller
- [ ] Create SessionManager class
- [ ] Implement method to start new session with allocated time
- [ ] Implement countdown timer
- [ ] Track remaining time in real-time
- [ ] Handle app backgrounding/foregrounding during session

### 6.2 App Opening Logic
- [ ] Dismiss prompt page after LLM approval
- [ ] Open target app using intent
- [ ] Start session timer
- [ ] Begin monitoring app usage
- [ ] Update notification with remaining time

### 6.3 Time Expiry Handling
- [ ] Detect when allocated time reaches zero
- [ ] Show time-up prompt/dialog
- [ ] Display total usage duration
- [ ] Provide "Request More Time" option
- [ ] Provide "Exit App" option
- [ ] If more time requested, show prompt page again

### 6.4 Session Persistence
- [ ] Save session state to handle app crashes
- [ ] Restore active session on app restart
- [ ] Handle device reboots during active session

---

## Phase 7: Persistent Notification System

### 7.1 Notification Setup
- [ ] Configure notification channel for persistent notifications
- [ ] Create notification builder with custom layout
- [ ] Request notification permission (Android 13+)

### 7.2 Timer Notification
- [ ] Display persistent notification when session starts
- [ ] Show remaining time in notification (MM:SS format)
- [ ] Update notification every second
- [ ] Add app icon and relevant information
- [ ] Make notification non-dismissible during session
- [ ] Remove notification when session ends

### 7.3 Notification Actions
- [ ] Add "End Session" action button (optional)
- [ ] Handle notification tap to return to app
- [ ] Update notification priority and importance

---

## Phase 8: Testing & Quality Assurance

### 8.1 Code Analysis
- [ ] Run `flutter analyze` to check for errors
- [ ] Fix all linting warnings and errors
- [ ] Ensure code follows Flutter best practices

### 8.2 Unit Testing
- [ ] Write tests for PermissionService
- [ ] Write tests for AppTrackingService
- [ ] Write tests for LLMService
- [ ] Write tests for SessionManager
- [ ] Test data models serialization

### 8.3 Integration Testing
- [ ] Test complete flow: app launch → prompt → LLM → timer → notification
- [ ] Test permission granting flow
- [ ] Test time expiry and re-prompting
- [ ] Test app switching during active session
- [ ] Test notification updates

### 8.4 Manual Testing
- [ ] Test on real Android device
- [ ] Verify all permissions work correctly
- [ ] Test with various social media apps
- [ ] Test edge cases (no internet, API failures)
- [ ] Test battery consumption
- [ ] Verify accessibility service remains active

---

## Phase 9: Documentation & Deployment

### 9.1 Documentation
- [ ] Document API integration requirements
- [ ] Create user guide for granting permissions
- [ ] Document known limitations
- [ ] Add inline code comments

### 9.2 Build Configuration
- [ ] Configure release build settings
- [ ] Set up proper app signing
- [ ] Optimize build size
- [ ] Test release build

### 9.3 Deployment Preparation
- [ ] Create app icon and splash screen
- [ ] Prepare privacy policy
- [ ] Test on multiple Android versions
- [ ] Prepare for Play Store submission (future)

---

## Future Enhancements (Not in Minimal Version)
- [ ] iOS support
- [ ] Advanced analytics dashboard
- [ ] Customizable app lists
- [ ] Parent/guardian controls
- [ ] Gamification features
- [ ] Focus mode scheduling
- [ ] Integration with calendar
- [ ] Offline mode with cached LLM responses

---

## Technical Notes

### Required Permissions
- `PACKAGE_USAGE_STATS` - Monitor app usage
- `BIND_ACCESSIBILITY_SERVICE` - Detect app launches
- `SYSTEM_ALERT_WINDOW` - Show overlay prompt
- `POST_NOTIFICATIONS` - Display persistent notification (Android 13+)
- `INTERNET` - API communication
- `FOREGROUND_SERVICE` - Keep tracking service alive

### Target Platform
- Android (minimum SDK 24+, target SDK 34)
- Flutter latest stable (managed via Puro)

### Architecture Pattern
- Feature-first architecture
- Provider/Riverpod for state management
- Repository pattern for data access
- Service layer for business logic

---

## Priority Order for Implementation
1. Project Setup (Phase 1)
2. Permissions Flow (Phase 2)
3. Basic Tracking (Phase 3)
4. Prompt UI (Phase 4)
5. LLM Integration (Phase 5)
6. Session Management (Phase 6)
7. Notifications (Phase 7)
8. Testing (Phase 8)
