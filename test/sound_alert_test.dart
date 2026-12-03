import 'package:flutter_test/flutter_test.dart';
import 'package:adapt_app/core/models/sound_detection_event.dart';
import 'package:adapt_app/core/services/sound_detection_service.dart';
import 'package:adapt_app/core/services/speech_service.dart';
import 'package:adapt_app/core/services/tts_service.dart';
import 'package:adapt_app/features/sound/sound_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SoundDetectionEvent Alert Priority Mapping', () {
    test('Correct default priority assignment for sound categories', () {
      final now = DateTime.now();

      final sirenEvent = SoundDetectionEvent(
        category: SoundCategory.emergencySiren,
        confidence: 0.90,
        timestamp: now,
        decibelLevel: -10.0,
      );
      expect(sirenEvent.priority, equals(AlertPriority.critical));

      final alarmEvent = SoundDetectionEvent(
        category: SoundCategory.alarm,
        confidence: 0.85,
        timestamp: now,
        decibelLevel: -15.0,
      );
      expect(alarmEvent.priority, equals(AlertPriority.critical));

      final hornEvent = SoundDetectionEvent(
        category: SoundCategory.vehicleHorn,
        confidence: 0.80,
        timestamp: now,
        decibelLevel: -18.0,
      );
      expect(hornEvent.priority, equals(AlertPriority.important));

      final doorbellEvent = SoundDetectionEvent(
        category: SoundCategory.doorbellKnock,
        confidence: 0.75,
        timestamp: now,
        decibelLevel: -20.0,
      );
      expect(doorbellEvent.priority, equals(AlertPriority.important));

      final noiseEvent = SoundDetectionEvent(
        category: SoundCategory.loudNoise,
        confidence: 0.70,
        timestamp: now,
        decibelLevel: -22.0,
      );
      expect(noiseEvent.priority, equals(AlertPriority.informational));
    });

    test('Alert acknowledgment updates isAcknowledged status', () {
      final now = DateTime.now();
      final event = SoundDetectionEvent(
        category: SoundCategory.alarm,
        confidence: 0.88,
        timestamp: now,
        decibelLevel: -12.0,
      );

      expect(event.isAcknowledged, isFalse);
      event.acknowledge();
      expect(event.isAcknowledged, isTrue);
    });
  });

  group('SoundController Phase 3 Alerts and Preferences', () {
    late SoundDetectionService detectionService;
    late SpeechService speechService;
    late TtsService ttsService;
    late SoundController controller;

    setUp(() {
      detectionService = SoundDetectionService();
      speechService = SpeechService();
      ttsService = TtsService();
      controller = SoundController(
        soundDetectionService: detectionService,
        speechService: speechService,
        ttsService: ttsService,
      );
    });

    tearDown(() {
      controller.dispose();
      detectionService.dispose();
      speechService.cancel();
    });

    test('Initial vibration preference is enabled', () {
      expect(controller.isVibrationEnabled, isTrue);
    });

    test('Toggle vibration updates preference state', () async {
      bool stateChanged = false;
      await controller.toggleVibration(onStateChanged: () {
        stateChanged = true;
      });

      expect(controller.isVibrationEnabled, isFalse);
      expect(stateChanged, isTrue);
    });

    test('Active unacknowledged alert is retrieved correctly', () async {
      final now = DateTime.now();
      final event1 = SoundDetectionEvent(
        id: 'event1',
        category: SoundCategory.vehicleHorn,
        confidence: 0.82,
        timestamp: now,
        decibelLevel: -15.0,
      );

      await controller.startListeningEnvironmental(onStateChanged: () {});
      await Future.delayed(const Duration(milliseconds: 10));

      detectionService.emitDetectionEvent(event1);
      await Future.delayed(const Duration(milliseconds: 10));

      final active = controller.activeUnacknowledgedAlert;
      expect(active, isNotNull);

      if (active != null) {
        expect(active.id, equals('event1'));
        controller.acknowledgeActiveAlert(onStateChanged: () {});
        expect(active.isAcknowledged, isTrue);
      }
    });
  });
}
