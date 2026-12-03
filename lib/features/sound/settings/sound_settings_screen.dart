import 'package:flutter/material.dart';
import '../sound_controller.dart';

class SoundSettingsScreen extends StatefulWidget {
  final SoundController soundController;

  const SoundSettingsScreen({
    super.key,
    required this.soundController,
  });

  @override
  State<SoundSettingsScreen> createState() => _SoundSettingsScreenState();
}

class _SoundSettingsScreenState extends State<SoundSettingsScreen> {
  void _updateState() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    const deepGreen = Color(0xFF12281A);
    const primaryGreen = Color(0xFF078516);
    const softGreen = Color(0xFFEAF2E9);
    const softBorder = Color(0xFFE2E8E0);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F5),
      appBar: AppBar(
        title: const Text('Sound Mode Settings'),
        backgroundColor: deepGreen,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // Caption Font Size Setting
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: softBorder),
            ),
            child: ListTile(
              leading: const Icon(Icons.text_fields, color: primaryGreen),
              title: const Text("Caption Text Size", style: TextStyle(fontWeight: FontWeight.bold, color: deepGreen)),
              subtitle: Text("Current size: ${widget.soundController.transcriptTextSize.toInt()}px", style: const TextStyle(fontSize: 12)),
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: softGreen,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: primaryGreen),
                ),
                child: Text(
                  "${widget.soundController.transcriptTextSize.toInt()}px",
                  style: const TextStyle(fontWeight: FontWeight.bold, color: primaryGreen),
                ),
              ),
              onTap: () {
                widget.soundController.cycleTranscriptTextSize(onStateChanged: _updateState);
              },
            ),
          ),
          const SizedBox(height: 10),

          // Vibration Alerts Toggle
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: softBorder),
            ),
            child: SwitchListTile(
              secondary: const Icon(Icons.vibration, color: primaryGreen),
              title: const Text("Vibration Alerts", style: TextStyle(fontWeight: FontWeight.bold, color: deepGreen)),
              subtitle: const Text("Trigger tactile vibration pulses on detected sound events", style: TextStyle(fontSize: 12)),
              value: widget.soundController.isVibrationEnabled,
              activeTrackColor: primaryGreen,
              onChanged: (_) {
                widget.soundController.toggleVibration(onStateChanged: _updateState);
              },
            ),
          ),
          const SizedBox(height: 10),

          // About Sound Mode
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: softBorder),
            ),
            child: const Padding(
              padding: EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("About ADAPT Sound Mode", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: deepGreen)),
                  SizedBox(height: 6),
                  Text(
                    "ADAPT Sound Mode supports deaf and hard-of-hearing users with live speech-to-text captions and real-time environmental sound alerts. All settings are saved locally on your device.",
                    style: TextStyle(fontSize: 12, color: Color(0xFF667067)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
