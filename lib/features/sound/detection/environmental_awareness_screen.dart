import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vibration/vibration.dart';
import '../../../core/models/sound_detection_event.dart';
import '../history/sound_history_screen.dart';
import '../settings/sound_settings_screen.dart';
import '../sound_controller.dart';
import '../widgets/sound_alert_card.dart';

class EnvironmentalAwarenessScreen extends StatefulWidget {
  final SoundController soundController;

  const EnvironmentalAwarenessScreen({
    super.key,
    required this.soundController,
  });

  @override
  State<EnvironmentalAwarenessScreen> createState() => _EnvironmentalAwarenessScreenState();
}

class _EnvironmentalAwarenessScreenState extends State<EnvironmentalAwarenessScreen> {
  bool _isVisualAlertsEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadVisualAlertsPreference();
  }

  Future<void> _loadVisualAlertsPreference() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (mounted) {
        setState(() {
          _isVisualAlertsEnabled = prefs.getBool('sound_visual_alerts_enabled') ?? true;
        });
      }
    } catch (_) {}
  }

  Future<void> _toggleVisualAlerts(bool value) async {
    setState(() {
      _isVisualAlertsEnabled = value;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('sound_visual_alerts_enabled', value);
    } catch (_) {}
  }

  void _updateState() {
    if (mounted) {
      setState(() {});
    }
  }

  void _testVibrationPattern(AlertPriority priority) {
    try {
      switch (priority) {
        case AlertPriority.critical:
          Vibration.vibrate(pattern: [0, 250, 100, 250, 100, 250]);
          break;
        case AlertPriority.important:
          Vibration.vibrate(pattern: [0, 180, 100, 180]);
          break;
        case AlertPriority.informational:
          Vibration.vibrate(pattern: [0, 120]);
          break;
      }
    } catch (_) {}
  }

  IconData _getCategoryIcon(SoundCategory category) {
    switch (category) {
      case SoundCategory.emergencySiren:
        return Icons.warning_amber_rounded;
      case SoundCategory.alarm:
        return Icons.notifications_active;
      case SoundCategory.vehicleHorn:
        return Icons.directions_car;
      case SoundCategory.doorbellKnock:
        return Icons.doorbell;
      case SoundCategory.glassBreaking:
        return Icons.flash_on;
      case SoundCategory.babyCrying:
        return Icons.child_care;
      case SoundCategory.loudNoise:
        return Icons.volume_up;
      case SoundCategory.unknownSound:
        return Icons.help_outline;
      case SoundCategory.ambient:
        return Icons.graphic_eq;
    }
  }

  Color _getPriorityColor(AlertPriority priority) {
    switch (priority) {
      case AlertPriority.critical:
        return const Color(0xFFC62828);
      case AlertPriority.important:
        return const Color(0xFFD84315);
      case AlertPriority.informational:
        return const Color(0xFF12281A);
    }
  }

  Widget _buildDedicatedSoundDetectionDisplayArea({
    required bool isDetecting,
    required SoundDetectionEvent? activeAlert,
  }) {
    const primaryGreen = Color(0xFF078516);
    const deepGreen = Color(0xFF12281A);
    const softGreen = Color(0xFFEAF2E9);
    const softBorder = Color(0xFFE2E8E0);

    // State 1: Genuine Sound Event Detected & Visual Alerts Enabled
    if (isDetecting && _isVisualAlertsEnabled && activeAlert != null) {
      final categoryIcon = _getCategoryIcon(activeAlert.category);
      final priorityColor = _getPriorityColor(activeAlert.priority);

      return Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: priorityColor, width: 2.0),
        ),
        color: priorityColor.withValues(alpha: 0.04),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 22.0, horizontal: 16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: priorityColor.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  categoryIcon,
                  size: 56,
                  color: priorityColor,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                activeAlert.category.label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: priorityColor,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                activeAlert.category.alertMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: deepGreen,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: priorityColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      activeAlert.priority.label.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: softBorder,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      "${(activeAlert.confidence * 100).toInt()}% Confidence",
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: deepGreen,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: priorityColor,
                  side: BorderSide(color: priorityColor),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                icon: const Icon(Icons.check_circle_outline, size: 18),
                label: const Text("Acknowledge Alert"),
                onPressed: () {
                  widget.soundController.acknowledgeActiveAlert(onStateChanged: _updateState);
                },
              ),
            ],
          ),
        ),
      );
    }

    // State 2: Detection Active (Waiting for sounds)
    if (isDetecting) {
      return Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: primaryGreen, width: 1.5),
        ),
        color: softGreen,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 32.0, horizontal: 20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.graphic_eq_rounded,
                  size: 44,
                  color: primaryGreen,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                "Waiting for sounds...",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: deepGreen,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                "YAMNet AI model actively analyzing ambient acoustic waveform in real time.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF667067),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // State 3: Detection Inactive (Off)
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: softBorder, width: 1.0),
      ),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 32.0, horizontal: 20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: const BoxDecoration(
                color: Color(0xFFF7F8F5),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.mic_off_rounded,
                size: 44,
                color: Color(0xFF667067),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              "Detection is Off",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: deepGreen,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              "Tap Start Detection above to begin monitoring ambient environmental sounds.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFF667067),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const deepGreen = Color(0xFF12281A);
    const primaryGreen = Color(0xFF078516);
    const softGreen = Color(0xFFEAF2E9);
    const softBorder = Color(0xFFE2E8E0);

    final bool isDetecting = widget.soundController.isListeningEnvironmental;
    final activeAlert = widget.soundController.activeUnacknowledgedAlert;
    final recentEvents = widget.soundController.recentEvents;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F5),
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Environmental Awareness', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text('Sound Mode', style: TextStyle(fontSize: 12, color: Colors.white70)),
          ],
        ),
        backgroundColor: deepGreen,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Sound Mode Settings',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SoundSettingsScreen(soundController: widget.soundController),
                ),
              ).then((_) => _updateState());
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section 1: Detection Status Card
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: softBorder),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: isDetecting ? softGreen : const Color(0xFFF7F8F5),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isDetecting ? Icons.graphic_eq : Icons.mic_off_rounded,
                            size: 26,
                            color: isDetecting ? primaryGreen : const Color(0xFF667067),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isDetecting ? "Environmental Detection Active" : "Detection is Off",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: isDetecting ? primaryGreen : deepGreen,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                isDetecting
                                    ? "Monitoring ambient noise for sirens, horns, alarms, doorbells, and loud spikes."
                                    : "Tap Start Detection to begin monitoring ambient environmental sounds.",
                                style: const TextStyle(fontSize: 12, color: Color(0xFF667067)),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isDetecting ? const Color(0xFFC62828) : primaryGreen,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        icon: Icon(isDetecting ? Icons.stop : Icons.play_arrow),
                        label: Text(
                          isDetecting ? "Stop Detection" : "Start Detection",
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                        onPressed: () {
                          if (isDetecting) {
                            widget.soundController.stopListeningEnvironmental(onStateChanged: _updateState);
                          } else {
                            widget.soundController.startListeningEnvironmental(onStateChanged: _updateState);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Section 2: Dedicated Large Sound Detection Display Area
            SizedBox(
              width: double.infinity,
              child: _buildDedicatedSoundDetectionDisplayArea(
                isDetecting: isDetecting,
                activeAlert: activeAlert,
              ),
            ),
            const SizedBox(height: 18),

            // Section 3: Alert Preferences
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: softBorder),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Column(
                  children: [
                    SwitchListTile(
                      secondary: const Icon(Icons.vibration, color: primaryGreen),
                      title: const Text("Vibration Alerts", style: TextStyle(fontWeight: FontWeight.bold, color: deepGreen)),
                      subtitle: const Text("Triggers tactile vibration pulses on detected events", style: TextStyle(fontSize: 12)),
                      value: widget.soundController.isVibrationEnabled,
                      activeTrackColor: primaryGreen,
                      onChanged: (_) {
                        widget.soundController.toggleVibration(onStateChanged: _updateState);
                      },
                    ),
                    const Divider(height: 1, color: softBorder),
                    SwitchListTile(
                      secondary: const Icon(Icons.visibility, color: primaryGreen),
                      title: const Text("Visual Alerts", style: TextStyle(fontWeight: FontWeight.bold, color: deepGreen)),
                      subtitle: const Text("Displays high-contrast alert symbols on detection", style: TextStyle(fontSize: 12)),
                      value: _isVisualAlertsEnabled,
                      activeTrackColor: primaryGreen,
                      onChanged: _toggleVisualAlerts,
                    ),
                    const Divider(height: 1, color: softBorder),
                    Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Row(
                        children: [
                          const Icon(Icons.touch_app, color: primaryGreen),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Text(
                              "Manual Vibration Test",
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: deepGreen),
                            ),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: softGreen,
                              foregroundColor: primaryGreen,
                              side: const BorderSide(color: primaryGreen),
                            ),
                            onPressed: () => _testVibrationPattern(AlertPriority.important),
                            child: const Text("Test Vibration"),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Section 4: Recent Sound Alerts
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Recent Sound Alerts",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: deepGreen),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SoundHistoryScreen(soundController: widget.soundController),
                      ),
                    ).then((_) => _updateState());
                  },
                  child: const Text("View History", style: TextStyle(color: primaryGreen, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 8),

            recentEvents.isEmpty
                ? Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: softBorder),
                    ),
                    child: Column(
                      children: [
                        const Icon(Icons.history_rounded, size: 40, color: Color(0xFF667067)),
                        const SizedBox(height: 8),
                        Text(
                          "No recent sound alerts recorded yet.",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: deepGreen,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          "Events detected during active sessions will appear here automatically.",
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, color: Color(0xFF667067)),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: recentEvents.length > 3 ? 3 : recentEvents.length,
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
          ],
        ),
      ),
    );
  }
}
