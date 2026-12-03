enum SoundFeatureType {
  liveConversation('Live Conversation', 'Read what others say and communicate back using text-to-speech'),
  environmentalAwareness('Environmental Awareness', 'Sound detection, visual alerts & haptic vibration controls'),
  soundHistory('Sound History', 'Recent alert records'),
  settings('Sound Settings', 'Text size & alert options');

  final String title;
  final String description;
  const SoundFeatureType(this.title, this.description);
}
