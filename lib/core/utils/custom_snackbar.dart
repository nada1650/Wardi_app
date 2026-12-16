import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../constants/app_colors.dart';
import '../constants/app_dimensions.dart';

class CustomSnackbar {
  CustomSnackbar._();

  static void showSuccess({required String title, required String message}) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.brown,
      colorText: AppColors.white,
      margin: const EdgeInsets.all(AppDimensions.md),
      borderRadius: AppDimensions.radiusMd,
      icon: const Icon(Icons.check_circle_rounded, color: AppColors.secondary),
      duration: const Duration(seconds: 3),
    );
  }

  static void showError({required String title, required String message}) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.error,
      colorText: AppColors.white,
      margin: const EdgeInsets.all(AppDimensions.md),
      borderRadius: AppDimensions.radiusMd,
      icon: const Icon(Icons.error_outline_rounded, color: AppColors.white),
      duration: const Duration(seconds: 4),
    );
  }

  static void showInfo({required String title, required String message}) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.secondary,
      colorText: AppColors.darkText,
      margin: const EdgeInsets.all(AppDimensions.md),
      borderRadius: AppDimensions.radiusMd,
      icon: const Icon(Icons.info_outline_rounded, color: AppColors.brown),
      duration: const Duration(seconds: 3),
    );
  }
}
