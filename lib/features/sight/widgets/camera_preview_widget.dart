import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/spatial_theme.dart';

class CameraPreviewWidget extends StatelessWidget {
  final CameraController cameraController;
  final bool isListeningSpeech;
  final bool isProcessingAi;
  final bool isTorchOn;

  const CameraPreviewWidget({
    super.key,
    required this.cameraController,
    required this.isListeningSpeech,
    required this.isProcessingAi,
    required this.isTorchOn,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: SpatialColors.ambientShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            Positioned.fill(
              child: CameraPreview(cameraController),
            ),
            if (isListeningSpeech)
              Positioned.fill(
                child: Container(
                  color: Colors.black.withValues(alpha: 0.70),
                  child: const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.mic_rounded,
                          color: SpatialColors.yellowAccent,
                          size: 52,
                        ),
                        SizedBox(height: 12),
                        Text(
                          "Listening to follow-up question...",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else if (isProcessingAi)
              Positioned.fill(
                child: Container(
                  color: Colors.black.withValues(alpha: 0.60),
                  child: const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(
                          color: SpatialColors.primaryGreen,
                          strokeWidth: 3.5,
                        ),
                        SizedBox(height: 14),
                        Text(
                          "Analyzing visual scene with Gemini AI...",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            if (isTorchOn)
              const Positioned(
                top: 14,
                left: 14,
                child: SpatialBadge(
                  label: "TORCH ON",
                  icon: Icons.flash_on_rounded,
                  color: SpatialColors.yellowAccent,
                  textColor: SpatialColors.deepGreen,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
