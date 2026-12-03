import 'package:flutter/material.dart';
import '../sound_controller.dart';
import '../widgets/live_caption_widget.dart';

class LiveConversationScreen extends StatefulWidget {
  final SoundController soundController;

  const LiveConversationScreen({
    super.key,
    required this.soundController,
  });

  @override
  State<LiveConversationScreen> createState() => _LiveConversationScreenState();
}

class _LiveConversationScreenState extends State<LiveConversationScreen> {
  final TextEditingController _replyTextController = TextEditingController();

  final List<String> _cannedResponses = [
    "Yes",
    "No",
    "Thank you!",
    "Could you repeat that please?",
    "I am deaf/hard of hearing.",
    "I use text-to-speech to reply.",
  ];

  void _updateState() {
    if (mounted) {
      setState(() {});
    }
  }

  void _speakReply(String text) {
    final cleanText = text.trim();
    if (cleanText.isEmpty) return;

    widget.soundController.ttsService.speak(cleanText);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Spoken aloud: \"$cleanText\""),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  void dispose() {
    if (widget.soundController.isCaptioning) {
      widget.soundController.stopLiveCaptioning(onStateChanged: () {});
    }
    _replyTextController.dispose();
    super.dispose();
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
        title: const Text('Live Conversation'),
        backgroundColor: deepGreen,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Section A: Incoming Speech (Live Captions)
            Expanded(
              flex: 5,
              child: LiveCaptionWidget(
                soundController: widget.soundController,
                onStateChanged: _updateState,
              ),
            ),
            const SizedBox(height: 12),
            const Divider(color: softBorder, height: 1),
            const SizedBox(height: 10),

            // Section B: Your Reply (Type to Speak & Quick Canned Chips)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "YOUR REPLY (TYPE TO SPEAK ALOUD)",
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: deepGreen,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 8),

                // Quick Canned Response Chips
                SizedBox(
                  height: 38,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _cannedResponses.length,
                    separatorBuilder: (context, index) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final resp = _cannedResponses[index];
                      return ActionChip(
                        label: Text(resp, style: const TextStyle(fontSize: 12, color: deepGreen)),
                        backgroundColor: softGreen,
                        side: const BorderSide(color: primaryGreen),
                        onPressed: () => _speakReply(resp),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10),

                // Reply Input Field & Speak Message Button
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _replyTextController,
                        decoration: InputDecoration(
                          hintText: "Type your reply...",
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(color: softBorder),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                        ),
                        onSubmitted: (val) {
                          _speakReply(val);
                          _replyTextController.clear();
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: const Icon(Icons.volume_up, size: 18),
                      label: const Text(
                        "Speak Message",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      onPressed: () {
                        _speakReply(_replyTextController.text);
                        _replyTextController.clear();
                      },
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
