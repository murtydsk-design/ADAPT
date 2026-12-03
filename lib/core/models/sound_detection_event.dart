enum SoundCategory {
  vehicleHorn('Vehicle Horn', 'Siren / Horn detected'),
  emergencySiren('Emergency Siren', 'Emergency Siren nearby'),
  alarm('Alarm / Smoke Detector', 'Alarm sounding'),
  doorbellKnock('Doorbell / Knock', 'Doorbell or Knock'),
  glassBreaking('Glass Breaking', 'Glass breaking sound'),
  babyCrying('Baby Crying', 'Baby crying detected'),
  loudNoise('Loud Noise Spike', 'Sudden loud noise'),
  unknownSound('Unknown Sound', 'Unidentified background sound'),
  ambient('Ambient Noise', 'Background ambient');

  final String label;
  final String alertMessage;
  const SoundCategory(this.label, this.alertMessage);
}

enum AlertPriority {
  critical('CRITICAL', '🚨'),
  important('IMPORTANT', '⚠️'),
  informational('INFORMATIONAL', 'ℹ️');

  final String label;
  final String iconSymbol;
  const AlertPriority(this.label, this.iconSymbol);
}

class SoundDetectionEvent {
  final String id;
  final SoundCategory category;
  final AlertPriority priority;
  final double confidence; // 0.0 to 1.0
  final DateTime timestamp;
  final double decibelLevel; // dB level (e.g. -60.0 to 0.0)
  final Map<String, dynamic> metadata;
  bool isAcknowledged;

  SoundDetectionEvent({
    String? id,
    required this.category,
    AlertPriority? priority,
    required this.confidence,
    required this.timestamp,
    required this.decibelLevel,
    this.metadata = const {},
    this.isAcknowledged = false,
  })  : id = id ?? "${timestamp.millisecondsSinceEpoch}_${category.name}",
        priority = priority ?? _determineDefaultPriority(category);

  static AlertPriority _determineDefaultPriority(SoundCategory cat) {
    switch (cat) {
      case SoundCategory.emergencySiren:
      case SoundCategory.alarm:
        return AlertPriority.critical;

      case SoundCategory.vehicleHorn:
      case SoundCategory.doorbellKnock:
      case SoundCategory.glassBreaking:
      case SoundCategory.babyCrying:
        return AlertPriority.important;

      case SoundCategory.loudNoise:
      case SoundCategory.unknownSound:
      case SoundCategory.ambient:
        return AlertPriority.informational;
    }
  }

  void acknowledge() {
    isAcknowledged = true;
  }

  @override
  String toString() {
    return 'SoundDetectionEvent(id: $id, priority: ${priority.label}, category: ${category.label}, confidence: ${(confidence * 100).toStringAsFixed(1)}%, dB: ${decibelLevel.toStringAsFixed(1)}, acknowledged: $isAcknowledged)';
  }
}
