import 'package:flutter/material.dart';

class SoundFeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final String? statusText;
  final Color themeColor;
  final VoidCallback onTap;

  const SoundFeatureCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.statusText,
    required this.themeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const deepGreen = Color(0xFF12281A);
    const softGreen = Color(0xFFEAF2E9);
    const softBorder = Color(0xFFE2E8E0);
    const mutedText = Color(0xFF667067);

    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: softBorder, width: 1.0),
      ),
      color: Colors.white,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: const BoxDecoration(
                  color: softGreen,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 24, color: themeColor),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: deepGreen,
                            ),
                          ),
                        ),
                        if (statusText != null && statusText!.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: softGreen,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: themeColor.withValues(alpha: 0.3)),
                            ),
                            child: Text(
                              statusText!,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: themeColor,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: const TextStyle(
                        fontSize: 12,
                        color: mutedText,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right_rounded, color: mutedText),
            ],
          ),
        ),
      ),
    );
  }
}
