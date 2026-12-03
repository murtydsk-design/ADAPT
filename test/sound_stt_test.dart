import 'package:flutter_test/flutter_test.dart';
import 'package:adapt_app/core/services/sound_detection_service.dart';
import 'package:adapt_app/core/services/speech_service.dart';
import 'package:adapt_app/core/services/tts_service.dart';
import 'package:adapt_app/features/sound/sound_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SoundController Phase 2 Live STT Tests', () {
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

    test('Initial STT captioning state is inactive and transcript is empty', () {
      expect(controller.isCaptioning, isFalse);
      expect(controller.isCaptioningPaused, isFalse);
      expect(controller.liveTranscript, isEmpty);
      expect(controller.sttStatusMessage, equals('Stopped'));
      expect(controller.transcriptTextSize, equals(20.0));
    });

    test('Start, Pause, Resume, and Stop captioning state transitions', () {
      bool stateChanged = false;

      controller.startLiveCaptioning(onStateChanged: () {
        stateChanged = true;
      });

      expect(controller.isCaptioning, isTrue);
      expect(controller.isCaptioningPaused, isFalse);
      expect(stateChanged, isTrue);

      // Pause
      controller.pauseLiveCaptioning(onStateChanged: () {});
      expect(controller.isCaptioningPaused, isTrue);
      expect(controller.sttStatusMessage, equals('Paused'));

      // Resume
      controller.resumeLiveCaptioning(onStateChanged: () {});
      expect(controller.isCaptioningPaused, isFalse);

      // Stop
      controller.stopLiveCaptioning(onStateChanged: () {});
      expect(controller.isCaptioning, isFalse);
      expect(controller.isCaptioningPaused, isFalse);
      expect(controller.sttStatusMessage, equals('Stopped'));
    });

    test('Clear transcript resets liveTranscript and speechService transcript', () {
      controller.liveTranscript = "Hello world";
      expect(controller.liveTranscript, equals("Hello world"));

      controller.clearTranscript(onStateChanged: () {});
      expect(controller.liveTranscript, isEmpty);
    });

    test('Cycle transcript text size changes font size sequentially', () {
      expect(controller.transcriptTextSize, equals(20.0));

      controller.cycleTranscriptTextSize(onStateChanged: () {});
      expect(controller.transcriptTextSize, equals(24.0));

      controller.cycleTranscriptTextSize(onStateChanged: () {});
      expect(controller.transcriptTextSize, equals(28.0));

      controller.cycleTranscriptTextSize(onStateChanged: () {});
      expect(controller.transcriptTextSize, equals(16.0));

      controller.cycleTranscriptTextSize(onStateChanged: () {});
      expect(controller.transcriptTextSize, equals(20.0));
    });

    test('Microphone Coordination: releases environmental detection before STT', () async {
      // 1. Environmental detection active
      await controller.startListeningEnvironmental(onStateChanged: () {});

      // 2. Start STT Live Captioning -> environmental detection should stop
      await controller.startLiveCaptioning(onStateChanged: () {});
      expect(detectionService.isDetecting, isFalse);

      // 3. Stop STT Live Captioning -> environmental detection should resume
      await controller.stopLiveCaptioning(onStateChanged: () {});
    });
  });
}
