import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vibration/vibration.dart';
import '../../core/models/sound_detection_event.dart';
import '../../core/services/sound_detection_service.dart';
import '../../core/services/speech_service.dart';
import '../../core/services/tts_service.dart';

class SoundController {
  final SoundDetectionService soundDetectionService;
  final SpeechService speechService;
  final TtsService ttsService;

  bool isLocked = false;
  bool isListeningEnvironmental = false;
  bool isCaptioning = false;
  bool isCaptioningPaused = false;
  bool isVibrationEnabled = true;
  bool _isSttStarting = false;
  bool _wasSoundDetectionActiveBeforeStt = false;

  String activeStatusText = "Sound Mode Ready";
  String sttStatusMessage = "Stopped";
  String liveTranscript = "";
  double transcriptTextSize = 20.0;

  SoundDetectionEvent? lastEvent;
  final List<SoundDetectionEvent> _recentEvents = [];

  // Deduplication & cooldown map: tracks last alert time per category
  final Map<SoundCategory, DateTime> _categoryLastAlertTime = {};
  static const Duration _categoryCooldownDuration = Duration(milliseconds: 2500);

  StreamSubscription<SoundDetectionEvent>? _detectionSubscription;

  SoundController({
    required this.soundDetectionService,
    required this.speechService,
    required this.ttsService,
  }) {
    loadVibrationPreference();
  }

  bool get isListening => isListeningEnvironmental || isCaptioning;

  List<SoundDetectionEvent> get recentEvents => List.unmodifiable(_recentEvents);

  SoundDetectionEvent? get activeUnacknowledgedAlert {
    for (final event in _recentEvents) {
      if (!event.isAcknowledged) {
        return event;
      }
    }
    return lastEvent;
  }

  Future<void> loadVibrationPreference() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      isVibrationEnabled = prefs.getBool('sound_vibration_enabled') ?? true;
    } catch (e) {
      debugPrint("Failed to load vibration preference: $e");
    }
  }

  Future<void> toggleVibration({required VoidCallback onStateChanged}) async {
    isVibrationEnabled = !isVibrationEnabled;
    _safeVibrate(duration: 50);
    onStateChanged();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('sound_vibration_enabled', isVibrationEnabled);
    } catch (e) {
      debugPrint("Failed to save vibration preference: $e");
    }
  }

  void _safeVibrate({int? duration, List<int>? pattern}) {
    if (!isVibrationEnabled) return;

    try {
      if (pattern != null) {
        Vibration.vibrate(pattern: pattern).catchError((_) {});
      } else if (duration != null) {
        Vibration.vibrate(duration: duration).catchError((_) {});
      } else {
        Vibration.vibrate().catchError((_) {});
      }
    } catch (e) {
      debugPrint("Vibration platform exception: $e");
    }
  }

  /// Lock Sound Mode (Locks mode state only - DOES NOT auto-start Speech-to-Text or microphone)
  Future<void> lock({required VoidCallback onStateChanged}) async {
    isLocked = true;
    activeStatusText = "Sound Mode Active (Locked)";
    onStateChanged();
  }

  /// Unlock Sound Mode (Unlocks mode state & cleans up active listening sessions)
  Future<void> unlock({required VoidCallback onStateChanged}) async {
    isLocked = false;
    await stopLiveCaptioning(onStateChanged: onStateChanged);
    await stopListeningEnvironmental(onStateChanged: onStateChanged);
    activeStatusText = "Sound Mode Ready";
    onStateChanged();
  }

  /// Start Environmental Sound Detection (Phase 1)
  Future<void> startListeningEnvironmental({required VoidCallback onStateChanged}) async {
    if (isListeningEnvironmental || isCaptioning) return;

    try {
      final started = await soundDetectionService.startDetection();
      if (started) {
        isListeningEnvironmental = true;
        activeStatusText = "👂 Listening for sounds...";
        onStateChanged();

        _detectionSubscription?.cancel();
        _detectionSubscription = soundDetectionService.eventStream.listen(
          (event) {
            _handleDetectionEvent(event, onStateChanged: onStateChanged);
          },
          onError: (err) {
            debugPrint("Sound controller detection stream error: $err");
          },
        );
      }
    } catch (e) {
      isListeningEnvironmental = false;
      activeStatusText = "Microphone unavailable";
      onStateChanged();
      ttsService.speak("Microphone permission or hardware unavailable.");
    }
  }

  Future<void> startListening({required VoidCallback onStateChanged}) =>
      startListeningEnvironmental(onStateChanged: onStateChanged);

  void handleDetectionEventForTest(SoundDetectionEvent event, {VoidCallback? onStateChanged}) {
    _handleDetectionEvent(event, onStateChanged: onStateChanged ?? () {});
  }

  void _handleDetectionEvent(
    SoundDetectionEvent event, {
    required VoidCallback onStateChanged,
  }) {
    final now = DateTime.now();

    // Cooldown & Deduplication: Suppress vibration spam for continuous sound detections of same category
    final lastCategoryTime = _categoryLastAlertTime[event.category];
    final isSuppressed = lastCategoryTime != null &&
        now.difference(lastCategoryTime) < _categoryCooldownDuration;

    _categoryLastAlertTime[event.category] = now;

    lastEvent = event;

    // Deduplication: Avoid inserting duplicate cards for the exact same category within cooldown window (3.0s)
    final bool isDuplicateRecent = _recentEvents.isNotEmpty &&
        _recentEvents.first.category == event.category &&
        now.difference(_recentEvents.first.timestamp).inMilliseconds < 3000;

    if (!isDuplicateRecent) {
      _recentEvents.insert(0, event);
      if (_recentEvents.length > 20) {
        _recentEvents.removeLast();
      }
    } else {
      // Replace existing top event with fresh timestamp and higher confidence
      final top = _recentEvents.first;
      final maxConf = event.confidence > top.confidence ? event.confidence : top.confidence;
      _recentEvents[0] = SoundDetectionEvent(
        id: top.id,
        category: top.category,
        priority: top.priority,
        confidence: maxConf,
        timestamp: now,
        decibelLevel: event.decibelLevel,
        metadata: event.metadata,
        isAcknowledged: top.isAcknowledged,
      );
    }

    activeStatusText = "🔊 ${event.priority.label}: ${event.category.alertMessage}";
    onStateChanged();

    if (!isSuppressed) {
      _triggerPriorityVibrationPattern(event.priority);
    }
  }

  void _triggerPriorityVibrationPattern(AlertPriority priority) {
    switch (priority) {
      case AlertPriority.critical:
        _safeVibrate(pattern: [0, 250, 100, 250, 100, 250]);
        break;
      case AlertPriority.important:
        _safeVibrate(pattern: [0, 180, 100, 180]);
        break;
      case AlertPriority.informational:
        _safeVibrate(pattern: [0, 120]);
        break;
    }
  }

  void acknowledgeEvent(String id, {required VoidCallback onStateChanged}) {
    for (final event in _recentEvents) {
      if (event.id == id) {
        event.acknowledge();
        break;
      }
    }
    if (lastEvent?.id == id) {
      lastEvent?.acknowledge();
    }
    _safeVibrate(duration: 40);
    onStateChanged();
  }

  void acknowledgeActiveAlert({required VoidCallback onStateChanged}) {
    final active = activeUnacknowledgedAlert;
    if (active != null) {
      acknowledgeEvent(active.id, onStateChanged: onStateChanged);
    }
  }

  Future<void> stopListeningEnvironmental({required VoidCallback onStateChanged}) async {
    isListeningEnvironmental = false;
    await _detectionSubscription?.cancel();
    _detectionSubscription = null;

    await soundDetectionService.stopDetection();
    activeStatusText = isLocked ? "Sound Mode Active (Locked)" : "Sound Mode Ready";
    onStateChanged();
  }

  Future<void> stopListening({required VoidCallback onStateChanged}) =>
      stopListeningEnvironmental(onStateChanged: onStateChanged);

  /// Phase 2: Start Live Speech-To-Text Captioning (Triggered ONLY on explicit user button tap)
  Future<void> startLiveCaptioning({required VoidCallback onStateChanged}) async {
    // Guard against duplicate concurrent calls
    if (_isSttStarting || (isCaptioning && !isCaptioningPaused)) return;

    _isSttStarting = true;

    try {
      // 1. Microphone Coordination: Release environmental audio capture before starting STT
      _wasSoundDetectionActiveBeforeStt = soundDetectionService.isDetecting || isListeningEnvironmental;
      if (_wasSoundDetectionActiveBeforeStt) {
        await stopListeningEnvironmental(onStateChanged: onStateChanged);
      }

      isCaptioning = true;
      isCaptioningPaused = false;
      sttStatusMessage = "Listening...";
      activeStatusText = "🎤 Live Speech Captioning Active";
      onStateChanged();

      _safeVibrate(duration: 80);

      final success = await speechService.startContinuousListening(
        onTranscript: (partial, finalized) {
          if (finalized.isEmpty) {
            liveTranscript = partial;
          } else {
            liveTranscript = partial.isEmpty ? finalized : "$finalized $partial";
          }
          onStateChanged();
        },
        onStatusChange: (status) {
          sttStatusMessage = status;
          onStateChanged();
        },
        onError: (error) {
          isCaptioning = false;
          sttStatusMessage = "Error: $error";
          activeStatusText = "Speech Recognition Error";
          onStateChanged();
        },
      );

      if (!success) {
        isCaptioning = false;
        sttStatusMessage = "Failed to start speech recognition";
        activeStatusText = "Permission or Hardware Error";
        onStateChanged();
      }
    } catch (e) {
      isCaptioning = false;
      sttStatusMessage = "Error starting speech recognition";
      activeStatusText = "Error starting speech recognition";
      onStateChanged();
    } finally {
      _isSttStarting = false;
    }
  }

  void pauseLiveCaptioning({required VoidCallback onStateChanged}) {
    if (!isCaptioning || isCaptioningPaused) return;

    isCaptioningPaused = true;
    sttStatusMessage = "Paused";
    speechService.pauseContinuousListening();
    _safeVibrate(duration: 50);
    onStateChanged();
  }

  void resumeLiveCaptioning({required VoidCallback onStateChanged}) {
    if (isCaptioningPaused) {
      isCaptioningPaused = false;
      sttStatusMessage = "Listening...";
      speechService.resumeContinuousListening();
      _safeVibrate(duration: 80);
      onStateChanged();
    } else {
      startLiveCaptioning(onStateChanged: onStateChanged);
    }
  }

  Future<void> stopLiveCaptioning({required VoidCallback onStateChanged}) async {
    if (!isCaptioning && !isCaptioningPaused) return;

    isCaptioning = false;
    isCaptioningPaused = false;
    sttStatusMessage = "Stopped";
    speechService.stopContinuousListening();

    _safeVibrate(duration: 100);

    // 2. Microphone Coordination: Resume environmental detection if previously active
    if (_wasSoundDetectionActiveBeforeStt) {
      await startListeningEnvironmental(onStateChanged: onStateChanged);
    } else {
      activeStatusText = isLocked ? "Sound Mode Active (Locked)" : "Sound Mode Ready";
      onStateChanged();
    }
  }

  void clearTranscript({required VoidCallback onStateChanged}) {
    liveTranscript = "";
    speechService.clearTranscript();
    _safeVibrate(duration: 50);
    onStateChanged();
  }

  Future<void> copyTranscript(BuildContext context) async {
    if (liveTranscript.trim().isEmpty) return;

    await Clipboard.setData(ClipboardData(text: liveTranscript));
    _safeVibrate(duration: 80);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Transcript copied to clipboard"),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void cycleTranscriptTextSize({required VoidCallback onStateChanged}) {
    if (transcriptTextSize == 16.0) {
      transcriptTextSize = 20.0;
    } else if (transcriptTextSize == 20.0) {
      transcriptTextSize = 24.0;
    } else if (transcriptTextSize == 24.0) {
      transcriptTextSize = 28.0;
    } else {
      transcriptTextSize = 16.0;
    }
    _safeVibrate(duration: 40);
    onStateChanged();
  }

  void dispose() {
    _detectionSubscription?.cancel();
    soundDetectionService.stopDetection();
    speechService.stopContinuousListening();
  }
}
