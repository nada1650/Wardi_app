import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../controllers/onboarding_controller.dart';
import 'onboarding_custom_art.dart';

class OnboardingItemWidget extends StatelessWidget {
  final int index;
  final OnboardingModel model;

  const OnboardingItemWidget({
    super.key,
    required this.index,
    required this.model,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Custom Illustrated Artwork for this step
          OnboardingArt(stepIndex: index),
          const SizedBox(height: 38),

          // Slide Title
          Text(
            model.titleKey.tr,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: AppColors.darkText,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 14),

          // Slide Subtitle / Description
          Text(
            model.bodyKey.tr,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w400,
              color: AppColors.mutedText,
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }
}
