import 'package:flutter/material.dart';
import '../../core/theme/spatial_theme.dart';
import 'conversation/live_conversation_screen.dart';
import 'detection/environmental_awareness_screen.dart';
import 'history/sound_history_screen.dart';
import 'models/sound_feature_state.dart';
import 'settings/sound_settings_screen.dart';
import 'sound_controller.dart';
import 'widgets/sound_feature_card.dart';

class SoundDashboardScreen extends StatefulWidget {
  final SoundController soundController;

  const SoundDashboardScreen({
    super.key,
    required this.soundController,
  });

  @override
  State<SoundDashboardScreen> createState() => _SoundDashboardScreenState();
}

class _SoundDashboardScreenState extends State<SoundDashboardScreen> {
  void _updateState() {
    if (mounted) {
      setState(() {});
    }
  }

  void _navigateToFeature(Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => screen),
    ).then((_) {
      _updateState();
    });
  }

  @override
  Widget build(BuildContext context) {
    final activeAlert = widget.soundController.activeUnacknowledgedAlert;

    return Scaffold(
      backgroundColor: SpatialColors.warmBackground,
      appBar: AppBar(
        title: const Text('Sound Mode Dashboard'),
        backgroundColor: SpatialColors.deepGreen,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Active Alert Indicator if present
            if (activeAlert != null && !activeAlert.isAcknowledged) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3E0),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE65100), width: 1.5),
                  boxShadow: SpatialColors.ambientShadow,
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: Color(0xFFE65100), size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Active Environmental Alert",
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFE65100),
                            ),
                          ),
                          Text(
                            activeAlert.category.alertMessage,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: SpatialColors.deepGreen,
                            ),
                          ),
                        ],
                      ),
                    ),
                    AdaptButton(
                      label: "Acknowledge",
                      style: AdaptButtonStyle.destructive,
                      height: 36,
                      onPressed: () {
                        widget.soundController.acknowledgeActiveAlert(onStateChanged: _updateState);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            const Text(
              "Sound Assistance Features",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: SpatialColors.deepGreen,
              ),
            ),
            const SizedBox(height: 12),

            // 4 Core Sound Mode Features Layout
            SoundFeatureCard(
              icon: Icons.forum_rounded,
              title: SoundFeatureType.liveConversation.title,
              description: SoundFeatureType.liveConversation.description,
              statusText: widget.soundController.isCaptioning ? "Captioning Active" : null,
              themeColor: SpatialColors.primaryGreen,
              onTap: () => _navigateToFeature(
                LiveConversationScreen(soundController: widget.soundController),
              ),
            ),
            SoundFeatureCard(
              icon: Icons.graphic_eq_rounded,
              title: SoundFeatureType.environmentalAwareness.title,
              description: SoundFeatureType.environmentalAwareness.description,
              statusText: widget.soundController.isListeningEnvironmental
                  ? "Listening Active"
                  : (widget.soundController.isVibrationEnabled ? "Vibration Enabled" : null),
              themeColor: SpatialColors.primaryGreen,
              onTap: () => _navigateToFeature(
                EnvironmentalAwarenessScreen(soundController: widget.soundController),
              ),
            ),
            SoundFeatureCard(
              icon: Icons.history_rounded,
              title: SoundFeatureType.soundHistory.title,
              description: SoundFeatureType.soundHistory.description,
              statusText: "${widget.soundController.recentEvents.length} records",
              themeColor: SpatialColors.primaryGreen,
              onTap: () => _navigateToFeature(
                SoundHistoryScreen(soundController: widget.soundController),
              ),
            ),
            SoundFeatureCard(
              icon: Icons.settings_rounded,
              title: SoundFeatureType.settings.title,
              description: SoundFeatureType.settings.description,
              themeColor: SpatialColors.primaryGreen,
              onTap: () => _navigateToFeature(
                SoundSettingsScreen(soundController: widget.soundController),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
