import 'package:flutter/material.dart';
import '../sound_controller.dart';
import 'sound_alert_card.dart';

class LiveCaptionWidget extends StatelessWidget {
  final SoundController soundController;
  final VoidCallback onStateChanged;

  const LiveCaptionWidget({
    super.key,
    required this.soundController,
    required this.onStateChanged,
  });

  @override
  Widget build(BuildContext context) {
    const primaryGreen = Color(0xFF078516);
    const deepGreen = Color(0xFF12281A);
    const softGreen = Color(0xFFEAF2E9);
    const accentYellow = Color(0xFFFFC926);

    final bool isListening = soundController.isCaptioning && !soundController.isCaptioningPaused;
    final bool isPaused = soundController.isCaptioningPaused;
    final activeAlert = soundController.activeUnacknowledgedAlert;

    final Color primaryThemeColor = isListening
        ? primaryGreen
        : (isPaused ? const Color(0xFFE65100) : deepGreen);

    return Column(
      children: [
        // Active Sound Alert Banner
        if (activeAlert != null && !activeAlert.isAcknowledged) ...[
          SoundAlertCard(
            alertEvent: activeAlert,
            onAcknowledge: () {
              soundController.acknowledgeActiveAlert(onStateChanged: onStateChanged);
            },
          ),
          const SizedBox(height: 6),
        ],

        // Status Badge & Controls Bar
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: isListening ? softGreen : Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: primaryThemeColor, width: 1.5),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isListening
                        ? Icons.mic
                        : (isPaused ? Icons.pause_circle_filled : Icons.mic_none),
                    size: 15,
                    color: primaryThemeColor,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    soundController.sttStatusMessage.toUpperCase(),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: primaryThemeColor,
                    ),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                IconButton(
                  icon: Icon(
                    soundController.isVibrationEnabled
                        ? Icons.vibration
                        : Icons.mobile_off,
                    color: soundController.isVibrationEnabled ? primaryGreen : const Color(0xFF667067),
                  ),
                  tooltip: "Vibration Alerts (${soundController.isVibrationEnabled ? 'ON' : 'OFF'})",
                  onPressed: () {
                    soundController.toggleVibration(onStateChanged: onStateChanged);
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.text_fields, color: deepGreen),
                  tooltip: "Adjust Text Size (${soundController.transcriptTextSize.toInt()}px)",
                  onPressed: () {
                    soundController.cycleTranscriptTextSize(onStateChanged: onStateChanged);
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.copy, color: deepGreen),
                  tooltip: "Copy Transcript",
                  onPressed: soundController.liveTranscript.trim().isEmpty
                      ? null
                      : () => soundController.copyTranscript(context),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: deepGreen),
                  tooltip: "Clear Transcript",
                  onPressed: soundController.liveTranscript.trim().isEmpty
                      ? null
                      : () => soundController.clearTranscript(onStateChanged: onStateChanged),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 6),

        // Live Transcript Viewing Container
        Expanded(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: deepGreen,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: primaryThemeColor, width: 1.5),
            ),
            child: soundController.liveTranscript.trim().isEmpty
                ? Center(
                    child: Text(
                      isListening
                          ? "Listening for speech... Speak near the microphone."
                          : "Tap 'Start Captioning' below for live speech-to-text.",
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  )
                : SingleChildScrollView(
                    reverse: true, // Auto-scrolls to latest transcribed sentence
                    child: SelectableText(
                      soundController.liveTranscript,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: soundController.transcriptTextSize,
                        fontWeight: FontWeight.w500,
                        height: 1.4,
                      ),
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 10),

        // Main Live Captioning Action Controls
        Row(
          children: [
            Expanded(
              flex: 2,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: isListening ? accentYellow : primaryGreen,
                  foregroundColor: isListening ? deepGreen : Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: Icon(isListening ? Icons.pause : Icons.play_arrow),
                label: Text(
                  isListening
                      ? "Pause"
                      : (isPaused ? "Resume" : "Start Captioning"),
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
                onPressed: () {
                  if (isListening) {
                    soundController.pauseLiveCaptioning(onStateChanged: onStateChanged);
                  } else if (isPaused) {
                    soundController.resumeLiveCaptioning(onStateChanged: onStateChanged);
                  } else {
                    soundController.startLiveCaptioning(onStateChanged: onStateChanged);
                  }
                },
              ),
            ),
            if (isListening || isPaused) ...[
              const SizedBox(width: 8),
              Expanded(
                flex: 1,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFC62828),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: const Icon(Icons.stop),
                  label: const Text(
                    "Stop",
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  onPressed: () {
                    soundController.stopLiveCaptioning(onStateChanged: onStateChanged);
                  },
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
