import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/routes/app_routes.dart';
import '../../core/services/storage_service.dart';
import '../../domain/usecases/get_current_user_usecase.dart';

class SplashController extends GetxController {
  final StorageService storageService;
  final GetCurrentUserUseCase getCurrentUserUseCase;

  SplashController({
    required this.storageService,
    required this.getCurrentUserUseCase,
  });

  final RxDouble logoOpacity = 0.0.obs;
  final RxDouble taglineOpacity = 0.0.obs;
  final RxDouble scale = 0.85.obs;

  @override
  void onInit() {
    super.onInit();
    _startAnimationAndNavigate();
  }

  
Future<void> _startAnimationAndNavigate() async {
  try {
    // Logo animation
    await Future.delayed(const Duration(milliseconds: 300));
    logoOpacity.value = 1.0;
    scale.value = 1.0;

    // Tagline animation
    await Future.delayed(const Duration(milliseconds: 500));
    taglineOpacity.value = 1.0;

    // Splash duration
    await Future.delayed(const Duration(milliseconds: 1600));

    // First time user
    if (storageService.isFirstTime) {
      Get.offNamed(AppRoutes.onboarding);
      return;
    }

    // Check current user & Remember Me preference
    final user = await getCurrentUserUseCase();

    if (user != null && storageService.shouldAutoLogin) {
      Get.offNamed(AppRoutes.main);
    } else {
      Get.offNamed(AppRoutes.login);
    }
  } catch (e, stackTrace) {
    debugPrint('Splash Navigation Error: $e');
    debugPrintStack(stackTrace: stackTrace);

    Get.offNamed(AppRoutes.login);
  }
}

}
