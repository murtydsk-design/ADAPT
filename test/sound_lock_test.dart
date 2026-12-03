import 'package:flutter_test/flutter_test.dart';
import 'package:adapt_app/core/services/sound_detection_service.dart';
import 'package:adapt_app/core/services/speech_service.dart';
import 'package:adapt_app/core/services/tts_service.dart';
import 'package:adapt_app/features/sound/sound_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Sound Mode Lock and Explicit Activation Tests', () {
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

    test('Selecting Sound Mode leaves it unlocked and STT inactive', () {
      expect(controller.isLocked, isFalse);
      expect(controller.isCaptioning, isFalse);
      expect(controller.isListeningEnvironmental, isFalse);
      expect(controller.liveTranscript, isEmpty);
      expect(controller.sttStatusMessage, equals('Stopped'));
    });

    test('Locking Sound Mode sets isLocked true but DOES NOT auto-start STT or microphone', () async {
      bool stateChanged = false;
      await controller.lock(onStateChanged: () {
        stateChanged = true;
      });

      expect(controller.isLocked, isTrue);
      expect(controller.isCaptioning, isFalse);
      expect(controller.isListeningEnvironmental, isFalse);
      expect(controller.sttStatusMessage, equals('Stopped'));
      expect(stateChanged, isTrue);
    });

    test('Unlocking Sound Mode sets isLocked false', () async {
      await controller.lock(onStateChanged: () {});
      expect(controller.isLocked, isTrue);

      bool stateChanged = false;
      await controller.unlock(onStateChanged: () {
        stateChanged = true;
      });

      expect(controller.isLocked, isFalse);
      expect(controller.isCaptioning, isFalse);
      expect(controller.isListeningEnvironmental, isFalse);
      expect(stateChanged, isTrue);
    });

    test('STT starts ONLY when startLiveCaptioning is explicitly invoked', () async {
      expect(controller.isCaptioning, isFalse);

      await controller.startLiveCaptioning(onStateChanged: () {});

      expect(controller.isCaptioning, isTrue);
      expect(controller.sttStatusMessage, equals('Listening...'));

      await controller.stopLiveCaptioning(onStateChanged: () {});

      expect(controller.isCaptioning, isFalse);
      expect(controller.sttStatusMessage, equals('Stopped'));
    });
  });
}
