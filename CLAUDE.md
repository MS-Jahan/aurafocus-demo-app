<!-- OPENSPEC:START -->
# OpenSpec Instructions

These instructions are for AI assistants working in this project.

Always open `@/openspec/AGENTS.md` when the request:
- Mentions planning or proposals (words like proposal, spec, change, plan)
- Introduces new capabilities, breaking changes, architecture shifts, or big performance/security work
- Sounds ambiguous and you need the authoritative spec before coding

Use `@/openspec/AGENTS.md` to learn:
- How to create and apply change proposals
- Spec format and conventions
- Project structure and guidelines

Keep this managed block so 'openspec update' can refresh the instructions.

<!-- OPENSPEC:END -->

- Please review the PDF @GiveUpAndDie_NationalUniversity_AuraFocus.docx.pdf to understand the app's concept. We have a working UI prototype, but the initial app will be a minimal version, omitting many features and screens.

Our plan is to develop a Flutter app that incorporates accessibility and requires several permissions. The app will function as follows:

*   **First-Time User Experience:** When a user opens the app for the first time, they will be prompted to grant all necessary permissions. The homepage will feature prominent buttons specifically for granting these permissions.
*   **Backend API:** The app will utilize a backend API, serving as a proxy for ChatGPT or other LLMs. We will provide you with the API once the backend development is complete.
*   **App Usage Tracking:** Upon granting permissions, the app will begin tracking app usage using accessibility and data usage APIs. This tracking will record which apps are used, and for how long, in a format suitable for LLMs.
*   **Intent/Page Prompt:** When a user opens an app, especially social media, a new intent or page will appear, prompting the user to state the reason for opening the app. The user will enter text in a text box, which will then be sent to the LLM.
*   **LLM Processing:** The LLM will assess the legitimacy of the user's stated purpose and estimate the time needed for the task. The LLM will also evaluate whether the task is important or represents unproductive activity (e.g., doom scrolling). With the power of prompt engineering, we'll ensure the LLM provides appropriate responses.
*   **Session Start:** If the LLM approves and provides a time estimate, the user can click "Start" to open the app they intended to use.
*   **Persistent Notification:** A persistent notification will display the remaining time (in seconds or minutes).
*   **Time Limit Reached:** Once the allocated time expires, a prompt will appear, indicating that the time is up and displaying the duration of social media usage. The user can then request more time.
*   **Reprompting:** If the user chooses to continue, the prompting page will reappear, allowing them to provide a new reason to the LLM and receive a new time allocation.

This outlines the core functionality of the minimal app we require for now.

We will be utilizing Puro for Flutter versioning. Please use the latest Flutter version and manage it with Puro.

After implementing new features or making modifications, always run `dart analyze` or `flutter analyze` or similar commands to check for errors.

Based on these requirements, we'll create a comprehensive to-do list, detailing what needs to be done and how. From that detailed to-do list, we will create multiple openspecs for building the app, and then follow each openspec to build the complete app.