# ADAPT (UniAccess) — Permanent Project Development Rules

**Application:** ADAPT (Adaptive Disability Assistance & Physical Triggers)  
**Package Name:** `com.adapt.adapt_app`  
**Flutter SDK:** `3.47.0` (Dart `3.13.0`)  
**Android Target:** `compileSdk 36`, `minSdk 26`, `targetSdk 36`, Java/Kotlin JVM 17  
**Canonical Policy File:** `AGENT_RULES.md` (Single source of truth for all future development tasks)

---

## RULE 1 — READ THE RULES BEFORE EVERY TASK
For every task in this project:
1. Read `AGENT_RULES.md` before inspecting or editing code.
2. Read the user's current request carefully.
3. Inspect relevant existing code and test suites before making changes.
4. Identify which rules apply to the task.
5. Follow all rules throughout implementation and validation.
6. Never assume a new conversation or prompt means the rules no longer apply.

---

## RULE 2 — PROJECT IDENTITY AND PURPOSE
ADAPT (UniAccess) is a specialized accessibility application supporting three disability groups:
- **Sight Mode:** Blind and visually impaired users (Item Scanner, Document Reader, Torch Light, Camera, Speech-to-Text follow-up, Gemini Vision AI).
- **Sound Mode:** Deaf and hard-of-hearing users (Live Caption Speech-to-Text, Environmental Sound Detection, Smart Haptic Vibration Alerts, High-Contrast Alert UI).
- **Motion Mode:** Users with motor disabilities (Touchless gesture navigation, proximity sensor triggers).

All engineering decisions must prioritize accessibility, independence, usability, reliability, and user safety. Never remove or compromise an accessibility feature.

---

## RULE 3 — INSPECT BEFORE EDITING
Before modifying any code:
- Inspect current project structure and relevant source files (`lib/`, `android/`, `test/`).
- Trace how the existing feature works across controllers, services, models, navigation, permissions, and platform channels.
- Identify reusable services (`TtsService`, `SpeechService`, `CameraService`, `TorchService`, `SoundDetectionService`, `HardwareButtonService`, `ProximityService`).
- Check whether requested functionality already exists wholly or partially.
- Check for regression risks in connected modes or services.
- Never invent file paths, APIs, classes, or methods without verifying the codebase.

---

## RULE 4 — PRESERVE EXISTING FUNCTIONALITY
- Treat all existing working functionality as protected by default.
- Do not remove working features or replace existing services unnecessarily.
- Do not rewrite working modules or application architecture to implement small features.
- Do not modify unrelated screens, controllers, dependencies, or configurations.
- Do not break existing platform channels (`com.adapt/hardware_buttons`, `com.adapt/hardware_switch`).
- Make the smallest reliable change that fulfills the requirement.

---

## RULE 5 — HARDWARE AND ACCESSIBILITY CONTROLS
Hardware integrations form a strict application contract. Preserve established behavior for:
1. **Physical Volume Buttons:** Intercepted natively in `MainActivity.kt`.
   - Single Vol Down: Locks active mode (in Sound Mode: activates Live Captioning & STT; in Sight Mode: executes tool).
   - Double Vol Down (<500ms window): Unlocks active mode across all modes.
   - Hold Vol Up (3s): Toggles system media volume override (`isMediaVolumeUnlocked`).
   - Vol Up release: Cycles modes when unlocked, or cycles Sight tools when Sight Mode is locked.
2. **Proximity Sensor:** Handled by `ProximityService`.
   - Quick Wave (>80ms): Cycles main modes when unlocked.
   - Long Hover (≥1.5s): Locks or unlocks active mode.
3. **Camera & Torch:** Handled by `CameraService` and `TorchService`. Flashlight operates via native `cameraController.setFlashMode(FlashMode.torch/off)` with fallback to `TorchLight`.
4. **Vibration & Haptics:** Category-specific vibration patterns with 2.5s deduplication cooldowns.
5. **Text-to-Speech (TTS):** Chunked sequential speech output via `TtsService`.
6. **Permissions & Lifecycle:** Handle denied/permanently denied states cleanly.

---

## RULE 6 — ARCHITECTURE AND CODE QUALITY
- Follow established project architecture:
  - **Controllers:** `SightController`, `SoundController`, `MotionController`.
  - **Services:** `CameraService`, `GeminiService`, `HardwareButtonService`, `ProximityService`, `SoundDetectionService`, `SpeechService`, `TorchService`, `TtsService`.
  - **Models:** `SoundDetectionEvent`, `AiIntent`, `ConversationTurn`.
  - **UI/Screens:** `HomeScreen`, `CameraPreviewWidget`, `LiveCaptionWidget`, `SoundAlertCard`, `StatusCard`.
- Manage state via `StatefulWidget` and `setState()` called through controller state callbacks (`onStateChanged`).
- Dispose of stream subscriptions, timers, and platform listeners properly in `dispose()`.
- Prevent duplicate event subscriptions and memory leaks.

---

## RULE 7 — REAL FUNCTIONALITY ONLY
- Never claim a feature works when it is only a mockup or placeholder.
- Do not fabricate API responses, sound detections, confidence scores, or mock data.
- Do not leave non-functional buttons or hide errors to simulate success.
- Show honest loading, success, empty, permission-denied, and error states.
- Clearly report implemented, partially implemented, and untested functionality.

---

## RULE 8 — AI, APIs, AND PRIVACY
- Primary AI Engine: Google Generative Language REST API (`gemini-3.6-flash`).
- API Configuration: Configured via `GEMINI_API_KEY` (e.g. `String.fromEnvironment('GEMINI_API_KEY')`).
- Secrets Protection: Never hardcode API keys or print credentials in logs, screenshots, or code outputs.
- Network Resilience: Bounded exponential backoff retries for transient HTTP errors (`429`, `408`, `500`, `502`, `503`, `504`).
- Privacy: Avoid sending unnecessary sensitive user data externally.

---

## RULE 9 — PERMISSIONS AND DEVICE LIFECYCLE
- Request permissions (`CAMERA`, `RECORD_AUDIO`, `FLASHLIGHT`, `VIBRATE`, `FINE_LOCATION`) only when required.
- Handle permission denial gracefully with clear UI status messages.
- Coordinate microphone ownership between services (`SoundDetectionService` vs. `SpeechService`) to prevent simultaneous microphone conflicts.
- Release device hardware (camera, recorder, speech listener) on screen disposal or mode transition.

---

## RULE 10 — UI AND USER EXPERIENCE
- Follow the high-contrast ADAPT design system (Mode colors: Sight = Indigo/Purple, Sound = Teal, Motion = Deep Orange).
- Accessible touch targets, large text sizes, and readable contrast ratios.
- Do not rely on color alone to convey alert priority (use clear text badges, icons, and borders).
- Keep on-screen controls and physical hardware triggers perfectly in sync.

---

## RULE 11 — DEPENDENCIES AND CONFIGURATION
- Existing dependencies in `pubspec.yaml`:
  - `camera: ^0.12.0+2`, `proximity_sensor: ^1.0.1`, `geolocator: ^11.0.0`, `flutter_tts: ^4.0.2`, `speech_to_text: ^7.4.0`, `record: ^7.1.1`, `vibration: ^3.2.0`, `torch_light: ^1.0.0`, `shared_preferences: ^2.5.5`, `permission_handler: ^11.3.1`, `http: ^1.2.1`, `image: ^4.10.1`.
- Verify compatibility before introducing any new dependency. Avoid unnecessary package additions or upgrades.

---

## RULE 12 — TESTING IS MANDATORY
After making code changes:
1. Format Dart files (`dart format`).
2. Run `flutter analyze` and ensure **0 errors, 0 warnings**.
3. Run `flutter test` and ensure all unit/widget tests pass.
4. Add or update unit tests for new service methods, state transitions, and edge cases.
5. Never delete or weaken assertions merely to pass a test.

---

## RULE 13 — GIT AND FILE SAFETY
**STRICT PROHIBITION:** Do NOT commit or push to GitHub unless explicitly authorized by the user in a separate prompt.
- Inspect `git status` and `git diff` before making changes.
- Do not overwrite uncommitted changes or run destructive Git commands (`git reset --hard`, `git clean -fd`, `git push --force`).
- Keep working tree modifications surgical and clean.

---

## RULE 14 — WORKFLOW PROTOCOL
Follow this workflow for every task:
1. **Step A: Understand** — Read `AGENT_RULES.md` and user requirements.
2. **Step B: Inspect** — Trace existing code, controllers, services, and tests.
3. **Step C: Plan** — Formulate smallest safe implementation step.
4. **Step D: Implement** — Surgical, precise code edits.
5. **Step E: Validate** — Run `flutter analyze` and `flutter test`.
6. **Step F: Report** — Summarize changes, test results, and confirm no Git commit or push was executed.

---

## RULE 15 — CLARIFICATION AND CONFLICTS
- If a user request is ambiguous and could cause data loss or break core hardware controls, ask a concise clarification question.
- Update `AGENT_RULES.md` only when the user explicitly authorizes a lasting change to project policy.

---

## RULE 16 — MAINTENANCE OF CANONICAL RULES
`AGENT_RULES.md` in the project root is the single canonical policy document for ADAPT (UniAccess). All future development sessions must adhere to these rules.
