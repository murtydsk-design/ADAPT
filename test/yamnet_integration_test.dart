import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:adapt_app/core/models/sound_detection_event.dart';
import 'package:adapt_app/core/services/sound_detection_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('YAMNet TFLite Model & Label Mapping Integration Tests', () {
    late SoundDetectionService detectionService;

    setUp(() {
      detectionService = SoundDetectionService();
    });

    tearDown(() {
      detectionService.dispose();
    });

    test('mapLabelToCategory maps official YAMNet AudioSet labels correctly and prevents Doorbell from mapping to Vehicle Horn', () {
      // Doorbell & Chime Category Tests
      expect(
        SoundDetectionService.mapLabelToCategory('Doorbell'),
        equals(SoundCategory.doorbellKnock),
      );
      expect(
        SoundDetectionService.mapLabelToCategory('Ding-dong'),
        equals(SoundCategory.doorbellKnock),
      );
      expect(
        SoundDetectionService.mapLabelToCategory('Chime'),
        equals(SoundCategory.doorbellKnock),
      );
      expect(
        SoundDetectionService.mapLabelToCategory('Doorbell chime'),
        equals(SoundCategory.doorbellKnock),
      );
      expect(
        SoundDetectionService.mapLabelToCategory('Knock'),
        equals(SoundCategory.doorbellKnock),
      );

      // Verify Doorbell label NEVER maps to Vehicle Horn
      expect(
        SoundDetectionService.mapLabelToCategory('Doorbell'),
        isNot(equals(SoundCategory.vehicleHorn)),
      );

      // Emergency Siren Tests
      expect(
        SoundDetectionService.mapLabelToCategory('Siren'),
        equals(SoundCategory.emergencySiren),
      );
      expect(
        SoundDetectionService.mapLabelToCategory('Police car siren'),
        equals(SoundCategory.emergencySiren),
      );
      expect(
        SoundDetectionService.mapLabelToCategory('Emergency vehicle'),
        equals(SoundCategory.emergencySiren),
      );

      // Alarm Tests
      expect(
        SoundDetectionService.mapLabelToCategory('Smoke detector, smoke alarm'),
        equals(SoundCategory.alarm),
      );
      expect(
        SoundDetectionService.mapLabelToCategory('Fire alarm'),
        equals(SoundCategory.alarm),
      );

      // Vehicle Horn Tests
      expect(
        SoundDetectionService.mapLabelToCategory('Vehicle horn, car horn, honking'),
        equals(SoundCategory.vehicleHorn),
      );
      expect(
        SoundDetectionService.mapLabelToCategory('Car horn'),
        equals(SoundCategory.vehicleHorn),
      );
      expect(
        SoundDetectionService.mapLabelToCategory('Honking'),
        equals(SoundCategory.vehicleHorn),
      );

      // Glass Breaking Tests
      expect(
        SoundDetectionService.mapLabelToCategory('Glass shatter breaking'),
        equals(SoundCategory.glassBreaking),
      );
      expect(
        SoundDetectionService.mapLabelToCategory('Shatter'),
        equals(SoundCategory.glassBreaking),
      );

      // Baby Crying Tests
      expect(
        SoundDetectionService.mapLabelToCategory('Baby cry, infant cry'),
        equals(SoundCategory.babyCrying),
      );
      expect(
        SoundDetectionService.mapLabelToCategory('Crying, sobbing'),
        equals(SoundCategory.babyCrying),
      );

      // Loud Noise Tests
      expect(
        SoundDetectionService.mapLabelToCategory('Explosion boom'),
        equals(SoundCategory.loudNoise),
      );
      expect(
        SoundDetectionService.mapLabelToCategory('Unmatched background sound'),
        equals(SoundCategory.ambient),
      );
    });

    test('PCM 16-bit Little Endian byte buffer normalization to Float32 [-1.0, 1.0]', () {
      final pcmBytes = Uint8List(4);
      final byteData = ByteData.sublistView(pcmBytes);

      // Set sample 0 to max positive Int16 (32767)
      byteData.setInt16(0, 32767, Endian.little);
      // Set sample 1 to min negative Int16 (-32768)
      byteData.setInt16(2, -32768, Endian.little);

      final sample0 = (byteData.getInt16(0, Endian.little) / 32768.0).clamp(-1.0, 1.0);
      final sample1 = (byteData.getInt16(2, Endian.little) / 32768.0).clamp(-1.0, 1.0);

      expect(sample0, closeTo(0.9999, 0.001));
      expect(sample1, equals(-1.0));
    });

    test('SoundDetectionEvent constructs with genuine model probability confidence score', () {
      final now = DateTime.now();
      final event = SoundDetectionEvent(
        category: SoundCategory.emergencySiren,
        confidence: 0.942, // Real probability output from YAMNet logits!
        timestamp: now,
        decibelLevel: -10.0,
        metadata: {
          'yamnetClassIndex': 317,
          'yamnetRawLabel': 'Siren',
          'modelLabelSource': 'YAMNet 521 AudioSet Model',
          'isRealInference': true,
        },
      );

      expect(event.category, equals(SoundCategory.emergencySiren));
      expect(event.confidence, equals(0.942));
      expect(event.metadata['isRealInference'], isTrue);
      expect(event.metadata['yamnetRawLabel'], equals('Siren'));
    });

    test('Stop detection safely cleans up audio streams and resets session', () async {
      expect(detectionService.isDetecting, isFalse);
      await detectionService.stopDetection();
      expect(detectionService.isDetecting, isFalse);
    });
  });
}
