import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:smart_assistent/theme/app_colors.dart';
import 'package:smart_assistent/services/voice_service.dart';
import 'package:smart_assistent/view_model/home_view_model.dart';

class VoiceAssistantSheet extends StatelessWidget {
  final HomeViewModel controller;

  const VoiceAssistantSheet({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final voiceService = Get.find<VoiceService>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        decoration: BoxDecoration(
          color: isDark
              ? Colors.black.withValues(alpha: 0.7)
              : Colors.white.withValues(alpha: 0.85),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(40)),
          border: Border.all(color: Colors.white.withValues(alpha: 0.2), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 30,
              spreadRadius: 5,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Premium Drag Handle
            Container(
              width: 48,
              height: 5,
              margin: const EdgeInsets.only(bottom: 30),
              decoration: BoxDecoration(
                color: isDark ? Colors.white38 : Colors.black26,
                borderRadius: BorderRadius.circular(10),
              ),
            ),

            // Text transcription area (Top)
            SizedBox(
              height: 80,
              child: Center(
                child: Obx(() {
                  if (controller.isProcessingVoice.value) {
                    return Text(
                      "Processing...",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                        letterSpacing: 1.2,
                      ),
                    );
                  }

                  if (voiceService.isListening.value) {
                    if (voiceService.lastWords.value.isEmpty) {
                      return Text(
                        "I'm listening...",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white70 : Colors.black54,
                        ),
                      );
                    }
                    return Text(
                      '"${voiceService.lastWords.value}"',
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w500,
                        color: isDark ? Colors.white : Colors.black87,
                        fontStyle: FontStyle.italic,
                      ),
                    );
                  }

                  return Text(
                    "Tap mic to speak",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white54 : Colors.black45,
                    ),
                  );
                }),
              ),
            ),

            const SizedBox(height: 20),

            // Pulsing Mic Animation
            Obx(() {
              if (controller.isProcessingVoice.value) {
                return SizedBox(
                  width: 120,
                  height: 120,
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primary,
                      strokeWidth: 3,
                    ),
                  ),
                );
              }

              final level = voiceService.soundLevel.value;
              final double baseScale = voiceService.isListening.value
                  ? 1.1
                  : 1.0;
              final double activeScale =
                  baseScale + (level.clamp(0.0, 10.0) / 10.0) * 0.5;

              return GestureDetector(
                onTap: () {
                  if (voiceService.isListening.value) {
                    voiceService.stopListening();
                  } else {
                    voiceService.startListening(
                      onResult: (text) {
                        if (text.isNotEmpty) {
                          controller.processVoiceInputFromSheet(text);
                        }
                      },
                    );
                  }
                },
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Outer Ripple 2
                    if (voiceService.isListening.value)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        width: 130 * activeScale,
                        height: 130 * activeScale,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primary.withValues(alpha: 0.05),
                        ),
                      ),
                    // Outer Ripple 1
                    if (voiceService.isListening.value)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 100),
                        width: 100 * activeScale,
                        height: 100 * activeScale,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primary.withValues(alpha: 0.15),
                        ),
                      ),
                    // Core Mic Button
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        gradient: voiceService.isListening.value
                            ? LinearGradient(
                                colors: [AppColors.primary, Color(0xFF818CF8)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              )
                            : null,
                        color: voiceService.isListening.value
                            ? null
                            : (isDark ? Colors.grey[800] : Colors.white),
                        shape: BoxShape.circle,
                        boxShadow: [
                          if (voiceService.isListening.value)
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.5),
                              blurRadius: 20 * activeScale,
                              spreadRadius: 2 * activeScale,
                            )
                          else
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.08),
                              blurRadius: 15,
                              spreadRadius: 1,
                            ),
                        ],
                      ),
                      child: Center(
                        child: Icon(
                          voiceService.isListening.value
                              ? Icons.mic_rounded
                              : Icons.mic_none_rounded,
                          color: voiceService.isListening.value
                              ? Colors.white
                              : AppColors.primary,
                          size: 38,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),

            const SizedBox(height: 40),

            // Suggestion Chip
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.auto_awesome,
                    size: 16,
                    color: isDark ? Colors.amber[300] : Colors.amber[700],
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "Try: 'Kal 9 AM meeting add karo'",
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: isDark ? Colors.white70 : Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
