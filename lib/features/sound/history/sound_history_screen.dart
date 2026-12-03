import 'package:flutter/material.dart';
import '../sound_controller.dart';
import '../widgets/sound_alert_card.dart';

class SoundHistoryScreen extends StatefulWidget {
  final SoundController soundController;

  const SoundHistoryScreen({
    super.key,
    required this.soundController,
  });

  @override
  State<SoundHistoryScreen> createState() => _SoundHistoryScreenState();
}

class _SoundHistoryScreenState extends State<SoundHistoryScreen> {
  void _updateState() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    const deepGreen = Color(0xFF12281A);
    const softBorder = Color(0xFFE2E8E0);

    final recentEvents = widget.soundController.recentEvents;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F5),
      appBar: AppBar(
        title: const Text('Sound Alert History'),
        backgroundColor: deepGreen,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: recentEvents.isEmpty
            ? Center(
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: softBorder),
                  ),
                  child: const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.history_rounded, size: 56, color: Color(0xFF667067)),
                      SizedBox(height: 12),
                      Text(
                        "No sound alerts recorded yet.",
                        style: TextStyle(fontSize: 16, color: deepGreen, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 6),
                      Text(
                        "Detected sound events will appear here automatically when Environmental Sound Detection is active.",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, color: Color(0xFF667067)),
                      ),
                    ],
                  ),
                ),
              )
            : ListView.builder(
                itemCount: recentEvents.length,
                itemBuilder: (context, index) {
                  final event = recentEvents[index];
                  return SoundAlertCard(
                    alertEvent: event,
                    onAcknowledge: () {
                      widget.soundController.acknowledgeEvent(event.id, onStateChanged: _updateState);
                    },
                  );
                },
              ),
      ),
    );
  }
}
