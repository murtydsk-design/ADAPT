import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:adapt_app/core/services/sound_detection_service.dart';
import 'package:adapt_app/core/services/speech_service.dart';
import 'package:adapt_app/core/services/tts_service.dart';
import 'package:adapt_app/features/sound/models/sound_feature_state.dart';
import 'package:adapt_app/features/sound/sound_controller.dart';
import 'package:adapt_app/features/sound/sound_dashboard_screen.dart';
import 'package:adapt_app/features/sound/widgets/sound_feature_card.dart';
import 'package:adapt_app/screens/home_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Sound Mode Dashboard 4-Feature Architecture Tests', () {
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

    test('Selecting Sound Mode does not auto-start listening or speech recognition', () {
      expect(controller.isListeningEnvironmental, isFalse);
      expect(controller.isCaptioning, isFalse);
      expect(controller.liveTranscript, isEmpty);
      expect(controller.sttStatusMessage, equals('Stopped'));
    });

    test('SoundFeatureType defines exactly the 4 main features', () {
      expect(SoundFeatureType.values.length, equals(4));
      expect(SoundFeatureType.liveConversation.title, equals('Live Conversation'));
      expect(SoundFeatureType.environmentalAwareness.title, equals('Environmental Awareness'));
      expect(SoundFeatureType.soundHistory.title, equals('Sound History'));
      expect(SoundFeatureType.settings.title, equals('Sound Settings'));
    });

    testWidgets('SoundDashboardScreen renders exactly 4 feature cards and removes separate status panel', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: SoundDashboardScreen(soundController: controller),
        ),
      );

      expect(find.text('Sound Mode Dashboard'), findsOneWidget);
      expect(find.byType(SoundFeatureCard), findsNWidgets(4));

      expect(find.text('Live Conversation'), findsOneWidget);
      expect(find.text('Environmental Awareness'), findsOneWidget);

      // Verify separate status panel and obsolete entries are removed
      expect(find.text('Sound Mode Unlocked'), findsNothing);
      expect(find.text('Sound Mode Ready'), findsNothing);
      expect(find.text('Speech-to-Text'), findsNothing);
      expect(find.text('Environmental Detection'), findsNothing);
      expect(find.text('Vibration Alerts'), findsNothing);
      expect(find.text('Conversation'), findsNothing);
    });

    testWidgets('HomeScreen renders dynamic Lock/Unlock button and removes separate status panel', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: HomeScreen(),
        ),
      );

      expect(find.text('Lock'), findsOneWidget);
      expect(find.text('Sound Mode Unlocked'), findsNothing);
      expect(find.text('Sound Mode Ready'), findsNothing);
      expect(find.byType(ChoiceChip), findsNothing);
    });
  });
}
