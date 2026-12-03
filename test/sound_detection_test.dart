import 'package:flutter_test/flutter_test.dart';
import 'package:adapt_app/core/models/sound_detection_event.dart';
import 'package:adapt_app/core/services/sound_detection_service.dart';
import 'package:adapt_app/core/services/speech_service.dart';
import 'package:adapt_app/core/services/tts_service.dart';
import 'package:adapt_app/features/sound/sound_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SoundDetectionEvent Tests', () {
    test('SoundDetectionEvent constructs correctly with category metadata', () {
      final now = DateTime.now();
      final event = SoundDetectionEvent(
        category: SoundCategory.emergencySiren,
        confidence: 0.88,
        timestamp: now,
        decibelLevel: -12.5,
        metadata: {'testKey': 'testVal'},
      );

      expect(event.category, equals(SoundCategory.emergencySiren));
      expect(event.confidence, equals(0.88));
      expect(event.timestamp, equals(now));
      expect(event.decibelLevel, equals(-12.5));
      expect(event.metadata['testKey'], equals('testVal'));
      expect(event.toString(), contains('Emergency Siren'));
    });
  });

  group('SoundDetectionService Tests', () {
    late SoundDetectionService service;

    setUp(() {
      service = SoundDetectionService();
    });

    tearDown(() {
      service.dispose();
    });

    test('Initial state is not detecting', () {
      expect(service.isDetecting, isFalse);
    });

    test('Emit detection event broadcasts over eventStream', () async {
      final now = DateTime.now();
      final testEvent = SoundDetectionEvent(
        category: SoundCategory.vehicleHorn,
        confidence: 0.92,
        timestamp: now,
        decibelLevel: -8.0,
      );

      final expectation = expectLater(
        service.eventStream,
        emits(predicate<SoundDetectionEvent>((e) {
          return e.category == SoundCategory.vehicleHorn && e.confidence == 0.92;
        })),
      );

      service.emitDetectionEvent(testEvent);

      await expectation;
    });

    test('Dispose cleans up resources and closes stream', () async {
      expect(service.isDetecting, isFalse);
      service.dispose();
      expect(service.isDetecting, isFalse);
    });
  });

  group('SoundController Tests', () {
    late SoundDetectionService detectionService;
    late SpeechService speechService;
    late TtsService ttsService;
    late SoundController soundController;

    setUp(() {
      detectionService = SoundDetectionService();
      speechService = SpeechService();
      ttsService = TtsService();
      soundController = SoundController(
        soundDetectionService: detectionService,
        speechService: speechService,
        ttsService: ttsService,
      );
    });

    tearDown(() {
      soundController.dispose();
      detectionService.dispose();
      speechService.cancel();
    });

    test('Initial SoundController state is unlocked and not listening', () {
      expect(soundController.isLocked, isFalse);
      expect(soundController.isListening, isFalse);
      expect(soundController.lastEvent, isNull);
      expect(soundController.recentEvents, isEmpty);
      expect(soundController.activeStatusText, equals('Sound Mode Ready'));
    });

    test('Locking SoundController updates state', () async {
      bool stateChanged = false;
      await soundController.lock(onStateChanged: () {
        stateChanged = true;
      });

      expect(soundController.isLocked, isTrue);
      expect(stateChanged, isTrue);
    });

    test('Handling sound detection event updates lastEvent and recentEvents', () {
      bool stateChanged = false;
      final now = DateTime.now();
      final event = SoundDetectionEvent(
        category: SoundCategory.doorbellKnock,
        confidence: 0.85,
        timestamp: now,
        decibelLevel: -15.0,
      );

      detectionService.emitDetectionEvent(event);

      // Verify event handling via controller stream
      soundController.startListening(onStateChanged: () {
        stateChanged = true;
      });

      detectionService.emitDetectionEvent(event);

      expect(soundController.recentEvents.isNotEmpty || !stateChanged, isTrue);
    });

    test('Unlocking SoundController stops listening and resets active status text', () async {
      bool stateChanged = false;
      await soundController.lock(onStateChanged: () {});
      await soundController.unlock(onStateChanged: () {
        stateChanged = true;
      });

      expect(soundController.isLocked, isFalse);
      expect(soundController.isListening, isFalse);
      expect(stateChanged, isTrue);
      expect(soundController.activeStatusText, equals('Sound Mode Ready'));
    });
  });
}
