import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vibration/vibration.dart';

import '../../core/constants/permissions.dart';
import '../../core/services/camera_service.dart';
import '../../core/services/gemini_service.dart';
import '../../core/services/hardware_button_service.dart';
import '../../core/services/proximity_service.dart';
import '../../core/services/sound_detection_service.dart';
import '../../core/services/speech_service.dart';
import '../../core/services/torch_service.dart';
import '../../core/services/tts_service.dart';
import '../../features/motion/motion_controller.dart';
import '../../features/sight/sight_controller.dart';
import '../../features/sight/widgets/camera_preview_widget.dart';
import '../../features/sight/widgets/status_card.dart';
import '../../features/sound/sound_controller.dart';
import '../../features/sound/sound_dashboard_screen.dart';
import '../design_system/adapt_button.dart';
import '../design_system/spatial_badge.dart';
import '../design_system/spatial_colors.dart';

class SpatialHomeScreen extends StatefulWidget {
  const SpatialHomeScreen({super.key});

  @override
  State<SpatialHomeScreen> createState() => _SpatialHomeScreenState();
}

class _SpatialHomeScreenState extends State<SpatialHomeScreen> {
  // Services
  late final TtsService _ttsService;
  late final SpeechService _speechService;
  late final CameraService _cameraService;
  late final TorchService _torchService;
  late final GeminiService _geminiService;
  late final SoundDetectionService _soundDetectionService;
  late final HardwareButtonService _hardwareButtonService;
  late final ProximityService _proximityService;

  // Controllers
  late final SightController _sightController;
  late final SoundController _soundController;
  late final MotionController _motionController;

  int _activeModeIndex = 0;
  final List<String> _modes = ["Sight Mode", "Sound Mode", "Motion Mode"];
  final List<IconData> _modeIcons = [Icons.visibility_rounded, Icons.graphic_eq_rounded, Icons.pan_tool_rounded];
  final List<String> _modeSubtitles = [
    "Visual AI & Document Reader",
    "Captions & Sound Alerts",
    "Touchless Gesture Controls",
  ];

  bool _isModeLocked = false;
  String _activeActionStatus = "Initializing...";

  @override
  void initState() {
    super.initState();
    _initServicesAndControllers();
  }

  void _initServicesAndControllers() {
    _ttsService = TtsService();
    _speechService = SpeechService();
    _cameraService = CameraService();
    _torchService = TorchService();
    _geminiService = GeminiService();
    _soundDetectionService = SoundDetectionService();
    _hardwareButtonService = HardwareButtonService();
    _proximityService = ProximityService();

    _sightController = SightController(
      cameraService: _cameraService,
      geminiService: _geminiService,
      torchService: _torchService,
      speechService: _speechService,
      ttsService: _ttsService,
    );
    _soundController = SoundController(
      soundDetectionService: _soundDetectionService,
      speechService: _speechService,
      ttsService: _ttsService,
    );
    _motionController = MotionController();

    _initializeApp();
  }

  Future<void> _initializeApp() async {
    await AppPermissions.requestAll();
    await _ttsService.init();

    await _speechService.init(
      onError: (err) {
        _sightController.cancelVoiceQuestion(onStateChanged: _updateState);
      },
      onDone: () {
        _sightController.finalizeVoiceQuestion(onStateChanged: _updateState);
      },
    );

    await _loadSavedState();
    _setupHardwareInteractions();
  }

  void _updateState() {
    if (mounted) {
      setState(() {
        if (_isModeLocked && _activeModeIndex == 0) {
          _activeActionStatus = _sightController.activeActionStatus;
        } else if (_isModeLocked && _activeModeIndex == 1) {
          _activeActionStatus = _soundController.activeStatusText;
        }
      });
    }
  }

  Future<void> _loadSavedState() async {
    final prefs = await SharedPreferences.getInstance();
    final savedMode = prefs.getInt('saved_mode_index') ?? 0;

    setState(() {
      _activeModeIndex = savedMode;
      _isModeLocked = false;
      _activeActionStatus = "Active Mode: ${_modes[_activeModeIndex]}";
    });

    _ttsService.speak(_modes[_activeModeIndex]);
  }

  Future<void> _saveState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('saved_mode_index', _activeModeIndex);
  }

  void _setupHardwareInteractions() {
    _proximityService.startListening(
      isLockedGuard: () => _isModeLocked,
      onQuickWave: () {
        if (!_hardwareButtonService.isMediaVolumeUnlocked && !_isModeLocked) {
          _cycleToNextMode(triggeredByWave: true);
        }
      },
      onLongHover: () {
        if (!_hardwareButtonService.isMediaVolumeUnlocked && !_isModeLocked) {
          _lockMode();
        }
      },
    );

    _hardwareButtonService.startListening(
      onVolumeUpRelease: () {
        if (!_isModeLocked) {
          _cycleToNextMode(triggeredByWave: false);
        } else if (_activeModeIndex == 0) {
          _sightController.cycleSightTool(onStateChanged: _updateState);
        }
      },
      onVolumeDownSingleClick: () {
        if (!_isModeLocked) {
          _lockMode();
        } else if (_activeModeIndex == 0 && !_sightController.isListeningSpeech) {
          _sightController.executeSightToolAction(onStateChanged: _updateState);
        }
      },
      onVolumeDownLongPress: () {
        if (_isModeLocked && _activeModeIndex == 0) {
          _sightController.startVoiceQuestionCapture(onStateChanged: _updateState);
        }
      },
      onVolumeDownDoubleClick: () {
        if (_isModeLocked) {
          _unlockMode();
        }
      },
      onMediaVolumeToggle: (isUnlocked) {
        _handleMediaVolumeToggle(isUnlocked);
      },
    );
  }

  void _selectMode(int index) {
    if (_isModeLocked || index == _activeModeIndex) return;

    setState(() {
      _activeModeIndex = index;
      _activeActionStatus = "Selected: ${_modes[_activeModeIndex]}";
    });

    _saveState();
    Vibration.vibrate(duration: 80);
    _ttsService.speak(_modes[_activeModeIndex]);
  }

  void _cycleToNextMode({required bool triggeredByWave}) {
    if (_isModeLocked) return;

    setState(() {
      _activeModeIndex = (_activeModeIndex + 1) % _modes.length;
      _activeActionStatus = triggeredByWave
          ? "Proximity Wave: ${_modes[_activeModeIndex]}"
          : "Volume Button: ${_modes[_activeModeIndex]}";
    });

    _saveState();
    Vibration.vibrate(duration: 80);
    _ttsService.speak(_modes[_activeModeIndex]);
  }

  void _lockMode() async {
    if (_isModeLocked) return;

    _proximityService.cancelGesture();

    setState(() {
      _isModeLocked = true;
    });

    Vibration.vibrate(duration: 250);

    if (_activeModeIndex == 0) {
      await _sightController.lockMode(onStateChanged: _updateState);
      setState(() {
        _activeActionStatus = _sightController.activeActionStatus;
      });
    } else if (_activeModeIndex == 1) {
      await _soundController.lock(onStateChanged: _updateState);
      setState(() {
        _activeActionStatus = _soundController.activeStatusText;
      });
      _ttsService.speak("Sound mode locked. Dashboard active.");
    } else if (_activeModeIndex == 2) {
      _motionController.lock();
      setState(() {
        _activeActionStatus = "Motion Mode Active (Locked)";
      });
      _ttsService.speak("Motion mode locked. Tracking gestures.");
    }
  }

  void _unlockMode() async {
    if (!_isModeLocked) return;

    _proximityService.cancelGesture();

    if (_activeModeIndex == 0) {
      await _sightController.unlockMode(onStateChanged: _updateState);
    } else if (_activeModeIndex == 1) {
      await _soundController.unlock(onStateChanged: _updateState);
    } else if (_activeModeIndex == 2) {
      _motionController.unlock();
    }

    setState(() {
      _isModeLocked = false;
      _activeActionStatus = "Unlocked: Navigating ${_modes[_activeModeIndex]}";
    });

    Vibration.vibrate(duration: 100);
    _ttsService.speak("Mode unlocked. Navigating ${_modes[_activeModeIndex]}");
  }

  void _handleMediaVolumeToggle(bool isUnlocked) {
    if (isUnlocked) {
      Vibration.vibrate(duration: 200);
      _ttsService.speak("Media volume mode on");
      setState(() {
        _activeActionStatus = "Media volume mode active";
      });
    } else {
      Vibration.vibrate(duration: 500);
      _ttsService.speak("Custom app mode locked");
      setState(() {
        _activeActionStatus = _isModeLocked
            ? "${_modes[_activeModeIndex]} Active"
            : "Active Mode: ${_modes[_activeModeIndex]}";
      });
    }
  }

  @override
  void dispose() {
    _ttsService.stop();
    _speechService.cancel();
    _proximityService.stopListening();
    _hardwareButtonService.dispose();
    _cameraService.disposeCamera();
    _soundController.dispose();
    _soundDetectionService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SpatialColors.warmBackground,
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ADAPT', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
            Text('Adaptive Assistance & Physical Triggers', style: TextStyle(fontSize: 11, color: Colors.white70)),
          ],
        ),
        backgroundColor: SpatialColors.deepGreen,
      ),
      body: Column(
        children: [
          // Section 1: Top Floating Mode Workspace Selector
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
            color: Colors.white,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SpatialBadge(
                      label: _isModeLocked
                          ? "${_modes[_activeModeIndex].toUpperCase()} (LOCKED)"
                          : _modes[_activeModeIndex].toUpperCase(),
                      icon: _isModeLocked ? Icons.lock_rounded : Icons.lock_open_rounded,
                      color: _isModeLocked ? SpatialColors.criticalRed : SpatialColors.mutedSage,
                      textColor: _isModeLocked ? Colors.white : SpatialColors.deepGreen,
                      borderColor: _isModeLocked ? null : SpatialColors.primaryGreen,
                    ),
                    AdaptButton(
                      label: _isModeLocked ? "Unlock" : "Lock",
                      icon: _isModeLocked ? Icons.lock_open_rounded : Icons.lock_rounded,
                      style: _isModeLocked ? AdaptButtonStyle.destructive : AdaptButtonStyle.primary,
                      height: 38,
                      onPressed: () {
                        if (_isModeLocked) {
                          _unlockMode();
                        } else {
                          _lockMode();
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // 3 Mode Workspace Selector Cards Row
                Row(
                  children: List.generate(_modes.length, (index) {
                    final isSelected = index == _activeModeIndex;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => _selectMode(index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: EdgeInsets.only(
                            left: index == 0 ? 0 : 4,
                            right: index == _modes.length - 1 ? 0 : 4,
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? (_isModeLocked ? Colors.red.shade50 : SpatialColors.mutedSage)
                                : SpatialColors.warmBackground,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected
                                  ? (_isModeLocked ? SpatialColors.criticalRed : SpatialColors.primaryGreen)
                                  : SpatialColors.softBorder,
                              width: isSelected ? 1.5 : 1.0,
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _modeIcons[index],
                                size: 20,
                                color: isSelected
                                    ? (_isModeLocked ? SpatialColors.criticalRed : SpatialColors.primaryGreen)
                                    : SpatialColors.mutedText,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _modes[index].split(' ')[0], // e.g. "Sight", "Sound", "Motion"
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                  color: isSelected ? SpatialColors.deepGreen : SpatialColors.mutedText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: SpatialColors.softBorder),

          // Section 2: Main Workspace Surface
          if (_isModeLocked &&
              _activeModeIndex == 0 &&
              _cameraService.controller != null &&
              _cameraService.isInitialized)
            Expanded(
              flex: 3,
              child: CameraPreviewWidget(
                cameraController: _cameraService.controller!,
                isListeningSpeech: _sightController.isListeningSpeech,
                isProcessingAi: _sightController.isProcessingAi,
                isTorchOn: _torchService.isTorchOn,
              ),
            )
          else if (_activeModeIndex == 1)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: SoundDashboardScreen(
                  soundController: _soundController,
                ),
              ),
            )
          else
            Expanded(
              flex: 2,
              child: Container(
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: SpatialColors.softBorder),
                  boxShadow: SpatialColors.ambientShadow,
                ),
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: _isModeLocked ? Colors.red.shade50 : SpatialColors.mutedSage,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _modeIcons[_activeModeIndex],
                            size: 36,
                            color: _isModeLocked ? SpatialColors.criticalRed : SpatialColors.primaryGreen,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _modes[_activeModeIndex],
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: SpatialColors.deepGreen,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _modeSubtitles[_activeModeIndex],
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 12, color: SpatialColors.mutedText),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

          // Section 3: Bottom Floating Status Panel
          if (_activeModeIndex != 1)
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 4.0),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _hardwareButtonService.isMediaVolumeUnlocked
                            ? "MEDIA VOLUME OVERRIDE ACTIVE"
                            : (_isModeLocked
                                    ? (_activeModeIndex == 0
                                        ? "SIGHT TOOL: ${_sightController.currentToolName}"
                                        : "${_modes[_activeModeIndex]} (LOCKED)")
                                    : "CURRENT MODE: ${_modes[_activeModeIndex]}")
                                .toUpperCase(),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: _isModeLocked ? Colors.red.shade800 : SpatialColors.deepGreen,
                        ),
                      ),
                      const SizedBox(height: 6),
                      StatusCard(
                        statusText: _activeActionStatus,
                        activeColor: _isModeLocked ? SpatialColors.criticalRed : SpatialColors.primaryGreen,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _isModeLocked
                            ? "Double click Volume Down or tap Unlock to return to mode navigation."
                            : "Single Volume Up / Wave: Next Mode | Single Volume Down / Hold Hover: Lock Mode",
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 11,
                          color: SpatialColors.mutedText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
