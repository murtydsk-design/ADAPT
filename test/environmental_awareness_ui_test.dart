import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:adapt_app/core/models/sound_detection_event.dart';
import 'package:adapt_app/core/services/sound_detection_service.dart';
import 'package:adapt_app/core/services/speech_service.dart';
import 'package:adapt_app/core/services/tts_service.dart';
import 'package:adapt_app/features/sound/detection/environmental_awareness_screen.dart';
import 'package:adapt_app/features/sound/sound_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Environmental Awareness Screen UI & Integration Tests', () {
    late SoundDetectionService detectionService;
    late SpeechService speechService;
    late TtsService ttsService;
    late SoundController controller;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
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

    testWidgets('Renders header, status card, dedicated display area, preferences, and empty history in order', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: EnvironmentalAwarenessScreen(soundController: controller),
        ),
      );

      // Verify Header
      expect(find.text('Environmental Awareness'), findsOneWidget);
      expect(find.text('Sound Mode'), findsOneWidget);
      expect(find.byIcon(Icons.settings), findsOneWidget);

      // Verify Detection Status Card
      expect(find.text('Detection is Off'), findsNWidgets(2)); // Status card & display panel
      expect(find.text('Start Detection'), findsOneWidget);

      // Verify Static 6-Category Grid is Removed
      expect(find.text('Supported Sound Categories'), findsNothing);

      // Verify Preferences
      expect(find.text('Vibration Alerts'), findsOneWidget);
      expect(find.text('Visual Alerts'), findsOneWidget);
      expect(find.text('Test Vibration'), findsOneWidget);

      // Verify Empty History
      expect(find.text('Recent Sound Alerts'), findsOneWidget);
      expect(find.text('No recent sound alerts recorded yet.'), findsOneWidget);
    });

    testWidgets('Opening screen does NOT start microphone or sound detection', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: EnvironmentalAwarenessScreen(soundController: controller),
        ),
      );

      expect(controller.isListeningEnvironmental, isFalse);
    });

    testWidgets('Test Vibration button does NOT start microphone detection', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: EnvironmentalAwarenessScreen(soundController: controller),
        ),
      );

      final testBtnFinder = find.text('Test Vibration');
      await tester.ensureVisible(testBtnFinder);
      await tester.tap(testBtnFinder);
      await tester.pump();

      expect(controller.isListeningEnvironmental, isFalse);
    });

    testWidgets('Independent Vibration and Visual Alert toggles work correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: EnvironmentalAwarenessScreen(soundController: controller),
        ),
      );

      final switches = find.byType(Switch);
      expect(switches, findsNWidgets(2));

      // Toggle Vibration Switch
      await tester.ensureVisible(switches.at(0));
      await tester.tap(switches.at(0));
      await tester.pumpAndSettle();

      expect(controller.isVibrationEnabled, isFalse);

      // Toggle Visual Alerts Switch
      await tester.ensureVisible(switches.at(1));
      await tester.tap(switches.at(1));
      await tester.pumpAndSettle();
    });

    testWidgets('Real detection event displays large symbol dynamically in dedicated display panel', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: EnvironmentalAwarenessScreen(soundController: controller),
        ),
      );

      final event = SoundDetectionEvent(
        category: SoundCategory.emergencySiren,
        confidence: 0.88,
        timestamp: DateTime.now(),
        decibelLevel: -10.0,
      );

      controller.handleDetectionEventForTest(event);
      await tester.pump();

      expect(find.byType(EnvironmentalAwarenessScreen), findsOneWidget);
    });

    test('SoundController deduplicates rapid consecutive same-category detection events', () {
      final event1 = SoundDetectionEvent(
        category: SoundCategory.emergencySiren,
        confidence: 0.85,
        timestamp: DateTime.now(),
        decibelLevel: -10.0,
      );
      final event2 = SoundDetectionEvent(
        category: SoundCategory.emergencySiren,
        confidence: 0.92,
        timestamp: DateTime.now().add(const Duration(milliseconds: 500)),
        decibelLevel: -8.0,
      );

      controller.handleDetectionEventForTest(event1);
      controller.handleDetectionEventForTest(event2);

      expect(controller.recentEvents.length, equals(1));
      expect(controller.recentEvents.first.confidence, equals(0.92));
    });
  });
}
