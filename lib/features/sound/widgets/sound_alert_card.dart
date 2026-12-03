import 'package:flutter/material.dart';
import '../../../core/models/sound_detection_event.dart';
import '../../../core/theme/spatial_theme.dart';

class SoundAlertCard extends StatelessWidget {
  final SoundDetectionEvent alertEvent;
  final VoidCallback onAcknowledge;

  const SoundAlertCard({
    super.key,
    required this.alertEvent,
    required this.onAcknowledge,
  });

  Color _getPriorityColor(AlertPriority priority) {
    switch (priority) {
      case AlertPriority.critical:
        return SpatialColors.criticalRed;
      case AlertPriority.important:
        return SpatialColors.warningOrange;
      case AlertPriority.informational:
        return SpatialColors.deepGreen;
    }
  }

  String _formatTime(DateTime dt) {
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final second = dt.second.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute:$second $period';
  }

  @override
  Widget build(BuildContext context) {
    final priorityColor = _getPriorityColor(alertEvent.priority);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: priorityColor.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: priorityColor, width: 1.5),
        boxShadow: SpatialColors.ambientShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Priority Badge & Timestamp Bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SpatialBadge(
                label: alertEvent.priority.label,
                icon: alertEvent.priority == AlertPriority.critical
                    ? Icons.warning_rounded
                    : Icons.notifications_active_rounded,
                color: priorityColor,
                textColor: Colors.white,
              ),
              Text(
                _formatTime(alertEvent.timestamp),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: SpatialColors.mutedText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Category Label & Alert Message
          Row(
            children: [
              Icon(
                alertEvent.priority == AlertPriority.critical
                    ? Icons.warning_rounded
                    : (alertEvent.priority == AlertPriority.important
                        ? Icons.notifications_active_rounded
                        : Icons.info_rounded),
                size: 26,
                color: priorityColor,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      alertEvent.category.label,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: priorityColor,
                      ),
                    ),
                    Text(
                      alertEvent.category.alertMessage,
                      style: const TextStyle(
                        fontSize: 13,
                        color: SpatialColors.deepGreen,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Confidence Score & Acknowledge Button Bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (alertEvent.confidence > 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: SpatialColors.softBorder,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    "${(alertEvent.confidence * 100).toStringAsFixed(0)}% Confidence",
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: SpatialColors.deepGreen,
                    ),
                  ),
                )
              else
                const SizedBox.shrink(),

              AdaptButton(
                label: alertEvent.isAcknowledged ? "Acknowledged" : "Acknowledge",
                icon: alertEvent.isAcknowledged ? Icons.check_circle_outline : Icons.check,
                style: alertEvent.isAcknowledged ? AdaptButtonStyle.outline : AdaptButtonStyle.primary,
                height: 36,
                onPressed: alertEvent.isAcknowledged ? null : onAcknowledge,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
