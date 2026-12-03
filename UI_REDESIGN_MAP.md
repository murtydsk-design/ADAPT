# ADAPT (UniAccess) — Clean 3-Layer Architecture & UI Redesign Map

## 1. Clean 3-Layer System Architecture

```
+-----------------------------------------------------------------------+
|                       LAYER A: PRESENTATION LAYER                     |
|  - New Spatial UI Widgets (SpatialHome, SpatialSight, SpatialSound)   |
|  - visionOS-inspired Glassmorphism, Surface Elevation, AdaptButton    |
|  - Accessibility-first touch targets & responsive viewports           |
+-----------------------------------------------------------------------+
                                  |
                                  v
+-----------------------------------------------------------------------+
|                    LAYER B: INTEGRATION / ADAPTER LAYER               |
|  - EngineAdapter & State Connection Bridges                           |
|  - Controller State Callbacks (onStateChanged, lock/unlock triggers)   |
|  - Service Interface Translators (No business logic duplication)      |
+-----------------------------------------------------------------------+
                                  |
                                  v
+-----------------------------------------------------------------------+
|                    LAYER C: EXISTING APPLICATION ENGINE               |
|  - Controllers: SightController, SoundController, MotionController    |
|  - Services: Camera, Gemini, SoundDetection, Speech, TTS, Proximity   |
|  - Hardware Intercepts: MainActivity.kt (Volume buttons), Proximity   |
|  - Models: SoundDetectionEvent, SoundCategory, AiIntent, Conversation |
+-----------------------------------------------------------------------+
```

---

## 2. Existing Screen & Feature Inventory

| Existing Screen | Key Features | Controller / Service Dependencies | Callbacks & Event Triggers |
| :--- | :--- | :--- | :--- |
| **`HomeScreen`** | Mode Carousel, Mode Lock/Unlock, Navigation Status | `SightController`, `SoundController`, `MotionController`, `HardwareButtonService`, `ProximityService` | Single Vol Down (Lock), Double Vol Down (Unlock), Vol Up (Next Mode/Tool), Wave Gesture |
| **`CameraPreviewWidget`** | Camera Viewfinder, Torch Status, AI Progress | `CameraService`, `SightController`, `TorchService` | Tool Execution, Voice Question Capture |
| **`SoundDashboardScreen`** | 4-Feature Grid (Live Captions, Detection, History, Settings) | `SoundController` | Feature Navigation, Alert Acknowledgment |
| **`EnvironmentalAwarenessScreen`** | Real-time Sound Stage, Threshold Alerts, Vibration Toggle | `SoundDetectionService`, `SoundController` | Start/Stop Detection, Acknowledge Alert, Test Vibration |
| **`LiveConversationScreen`** | Speech-to-Text Captions, Transcript Controls, Canned Replies | `SpeechService`, `TtsService`, `SoundController` | Start/Pause/Resume STT, Clear/Copy Transcript, Speak Reply |
| **`SoundHistoryScreen`** | Recorded Sound Detection Event Timeline | `SoundController` | Event Acknowledge |
| **`SoundSettingsScreen`** | Text Size Slider/Cycle, Vibration Preference | `SoundController` | Text Size Cycle, Vibration Toggle |

---

## 3. Callback & State Dependency Mapping

1. **Hardware Volume Buttons (`HardwareButtonService` $\rightarrow$ `MainActivity.kt`):**
   - Single Vol Down: Triggers `_lockMode()` when unlocked; executes active Sight tool when locked.
   - Double Vol Down: Triggers `_unlockMode()`.
   - Vol Up Release: Cycles mode when unlocked (`_cycleToNextMode()`); cycles Sight tool when locked.
   - Vol Up Hold (3s): Toggles media volume override mode (`_handleMediaVolumeToggle()`).
2. **Proximity Sensor (`ProximityService`):**
   - Quick Wave ($>80\text{ ms}$): Cycles mode when unlocked.
   - Long Hover ($\ge 1.5\text{ s}$): Locks or unlocks mode.
3. **Sound Detection Stream (`SoundDetectionService` $\rightarrow$ YAMNet TFLite Logits):**
   - `eventStream` emits `SoundDetectionEvent` to `SoundController`.
   - `SoundController` sets `activeUnacknowledgedAlert` and triggers vibration alert if enabled.
4. **Speech-to-Text Stream (`SpeechService` $\rightarrow$ `speech_to_text`):**
   - Emits live transcript text to `SoundController.liveTranscript`.

---

## 4. New Presentation Architecture (`lib/presentation/`)

```
lib/
  presentation/
    design_system/
      spatial_colors.dart         # Color tokens (#078516, #12281A, #EAF0E8, #F7F8F5)
      adapt_button.dart           # Professional button component (Primary, Secondary, Destructive, Outline)
      spatial_card.dart           # Layered card container with ambient shadow
      spatial_glass_panel.dart    # Frosted glass panel (BackdropFilter blur)
      spatial_badge.dart          # Floating status pill
    home/
      spatial_home_screen.dart    # Redesigned Home Screen Presentation View
    sight/
      spatial_sight_stage.dart    # Redesigned Camera-Centered Sight Viewport
    sound/
      spatial_sound_dashboard.dart # Recomposed 2x2 Sound Feature Stage
      spatial_environmental_stage.dart # Dedicated Sound Detection Stage
      spatial_conversation_stage.dart  # Live Conversation & Captions Board
      spatial_sound_history_stage.dart # Sound Event Timeline Stage
      spatial_sound_settings_stage.dart# Sound Settings Stage
    motion/
      spatial_motion_stage.dart   # Redesigned Touchless Gesture Workspace
```

---

## 5. Migration & Functionality Preservation Checklist

- [x] Read `AGENT_RULES.md` before making changes.
- [x] Keep `Layer C` (Application Engine & Services) 100% intact.
- [x] Maintain physical volume button interception contracts (`com.adapt/hardware_buttons`).
- [x] Maintain proximity wave and long-hover gesture triggers (`ProximityService`).
- [x] Preserve YAMNet TFLite inference pipeline & AudioSet label mapper.
- [x] Preserve speech recognition and text-to-speech coordination.
- [x] Preserve Gemini Vision AI REST API integration (`gemini-3.6-flash`).
- [x] Run `flutter analyze`, `flutter test`, and `flutter build apk --debug` sequentially after each phase.
