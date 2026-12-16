import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../controllers/splash_controller.dart';
import '../../widgets/app_logo.dart';

class SplashView extends GetView<SplashController> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Subtle luxury background ambient circles
          Positioned(
            top: -100,
            right: -60,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.secondary.withValues(alpha: 0.4),
              ),
            ),
          ),
          Positioned(
            bottom: -80,
            left: -80,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primaryLight.withValues(alpha: 0.2),
              ),
            ),
          ),

          // Central Branding
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Animated App Logo
                Obx(() => AnimatedScale(
                      scale: controller.scale.value,
                      duration: const Duration(milliseconds: 700),
                      curve: Curves.easeOutBack,
                      child: AnimatedOpacity(
                        opacity: controller.logoOpacity.value,
                        duration: const Duration(milliseconds: 600),
                        child: const AppLogo(
                          size: 96,
                          showTagline: false,
                        ),
                      ),
                    )),
                const SizedBox(height: 20),

                // Marketing Taglines (Dual English & Arabic)
                Obx(() => AnimatedOpacity(
                      opacity: controller.taglineOpacity.value,
                      duration: const Duration(milliseconds: 700),
                      child: Column(
                        children: [
                          Container(
                            height: 1.5,
                            width: 60,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  Colors.transparent,
                                  AppColors.primary,
                                  Colors.transparent,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(1),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            AppStrings.appTagline.tr,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.cairo(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.brown,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'لبس أكتر .. حيرة أقل',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.cairo(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppColors.mutedText,
                            ),
                          ),
                        ],
                      ),
                    )),
              ],
            ),
          ),

          // Bottom elegance indicator
          Positioned(
            bottom: 36,
            left: 0,
            right: 0,
            child: Center(
              child: Obx(() => AnimatedOpacity(
                    opacity: controller.taglineOpacity.value,
                    duration: const Duration(milliseconds: 800),
                    child: Column(
                      children: [
                        SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.0,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppColors.primary.withValues(alpha: 0.8),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'YOUR SMART CLOSET ASSISTANT',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2.2,
                            color: AppColors.lightText,
                          ),
                        ),
                      ],
                    ),
                  )),
            ),
          ),
        ],
      ),
    );
  }
}
