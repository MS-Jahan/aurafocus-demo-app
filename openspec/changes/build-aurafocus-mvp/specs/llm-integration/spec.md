# LLM Integration & API Communication Specification

**Previous:** [Intent Interception](../intent-interception/spec.md)
**Next:** [Session Management](../session-management/spec.md)

---

## ADDED Requirements

### Requirement: API Configuration
The system SHALL configure backend API endpoint, timeout, and authentication settings.

#### Scenario: API client initialization
- **WHEN** LLMService is created
- **THEN** API base URL is loaded from AppConstants
- **AND** Dio client is configured with 30-second timeout
- **AND** authentication headers are set if required

#### Scenario: Configuration updates
- **WHEN** backend API URL becomes available
- **THEN** API base URL constant can be updated
- **AND** app can be rebuilt with new endpoint
- **AND** no code changes required beyond constant update

### Requirement: LLM Request Model
The system SHALL define request model containing user purpose, app context, and historical usage data.

#### Scenario: LLMRequest structure
- **WHEN** request to LLM is prepared
- **THEN** LLMRequest includes user's stated purpose text
- **AND** includes target app package name and friendly name
- **AND** includes historical usage data for context
- **AND** includes timestamp of request

#### Scenario: Historical context formatting
- **WHEN** historical data is included in request
- **THEN** past sessions for target app are retrieved
- **AND** usage patterns are summarized (total time, frequency)
- **AND** data is formatted in LLM-friendly text format

### Requirement: LLM Response Model
The system SHALL define response model containing approval status, allocated time, reasoning, and importance score.

#### Scenario: LLMResponse structure
- **WHEN** response from LLM is received
- **THEN** LLMResponse includes isApproved boolean
- **AND** includes allocatedTime in seconds
- **AND** includes reasoning string explaining decision
- **AND** includes importance score or category

#### Scenario: Response validation
- **WHEN** LLM response is parsed
- **THEN** required fields are validated for presence
- **AND** allocatedTime is validated as positive integer
- **AND** malformed responses throw clear error

### Requirement: LLM Service Implementation
The system SHALL implement service class to handle all LLM API communication with error handling.

#### Scenario: Send purpose for evaluation
- **WHEN** LLMService.evaluatePurpose() is called with user input
- **THEN** request is formatted with all required context
- **AND** HTTP POST request is sent to backend endpoint
- **AND** response is awaited with timeout handling

#### Scenario: Successful LLM response
- **WHEN** LLM responds within timeout
- **THEN** JSON response is parsed into LLMResponse model
- **AND** response is validated
- **AND** response is returned to caller

### Requirement: API Error Handling
The system SHALL handle network errors, timeouts, and API failures gracefully with user-friendly messages.

#### Scenario: Network timeout handling
- **WHEN** API request exceeds 30-second timeout
- **THEN** request is cancelled
- **AND** user-friendly timeout error is returned
- **AND** user is offered option to retry or use default time

#### Scenario: Network unavailable handling
- **WHEN** device has no internet connection
- **THEN** network error is detected immediately
- **AND** user is notified of offline status
- **AND** offline fallback behavior is offered (optional default time)

#### Scenario: API error response handling
- **WHEN** backend returns error status code (4xx, 5xx)
- **THEN** error is logged with details
- **AND** generic error message is shown to user
- **AND** user can retry or cancel

#### Scenario: Malformed response handling
- **WHEN** API returns invalid JSON or missing required fields
- **THEN** parsing error is caught
- **AND** error is logged for debugging
- **AND** user-friendly error message is displayed

### Requirement: Request Formatting
The system SHALL format user input and context data appropriately for LLM consumption.

#### Scenario: Purpose text formatting
- **WHEN** user's purpose text is prepared for LLM
- **THEN** text is trimmed of leading/trailing whitespace
- **AND** text is sanitized of potentially problematic characters
- **AND** text is included in request body as-is

#### Scenario: Context data formatting
- **WHEN** usage history is included
- **THEN** data is formatted as human-readable text summary
- **AND** includes relevant statistics (e.g., "Used 3 times today, 2 hours total")
- **AND** formatted to help LLM make informed decision

### Requirement: Mock Response Support
The system SHALL support mock LLM responses for testing before backend is available.

#### Scenario: Development mode with mocks
- **WHEN** backend API is not yet available
- **THEN** LLMService can use mock responses
- **AND** mock responses follow correct LLMResponse structure
- **AND** mock includes varied scenarios (approval, denial, different times)

#### Scenario: Toggle between mock and real API
- **WHEN** backend becomes available
- **THEN** app can switch from mock to real API via flag/config
- **AND** no other code changes are required
- **AND** mock mode can be re-enabled for testing

### Requirement: Response Processing
The system SHALL process LLM evaluation and prepare for session start or denial.

#### Scenario: Approval processing
- **WHEN** LLM approves with allocated time
- **THEN** approval status is communicated to UI
- **AND** allocated time is extracted in seconds
- **AND** session preparation begins with LLM data

#### Scenario: Denial processing
- **WHEN** LLM denies or allocates zero time
- **THEN** denial is communicated to user with reason
- **AND** user can either cancel or revise purpose
- **AND** app opening is blocked

### Requirement: Logging and Debugging
The system SHALL log all API requests and responses for debugging purposes.

#### Scenario: Request logging
- **WHEN** API request is sent
- **THEN** request URL, method, and body are logged
- **AND** timestamp is logged
- **AND** logs help debug integration issues

#### Scenario: Response logging
- **WHEN** API response is received
- **THEN** status code and response body are logged
- **AND** errors are logged with stack traces
- **AND** sensitive data is not logged
