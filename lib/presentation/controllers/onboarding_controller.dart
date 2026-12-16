import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/constants/app_strings.dart';
import '../../core/routes/app_routes.dart';
import '../../core/services/storage_service.dart';

class OnboardingModel {
  final String titleKey;
  final String bodyKey;

  const OnboardingModel({
    required this.titleKey,
    required this.bodyKey,
  });
}

class OnboardingController extends GetxController {
  final StorageService storageService;

  OnboardingController({required this.storageService});

  final PageController pageController = PageController();
  final RxInt currentPage = 0.obs;

  final List<OnboardingModel> pages = const [
    OnboardingModel(
      titleKey: AppStrings.onboardingTitle1,
      bodyKey: AppStrings.onboardingBody1,
    ),
    OnboardingModel(
      titleKey: AppStrings.onboardingTitle2,
      bodyKey: AppStrings.onboardingBody2,
    ),
    OnboardingModel(
      titleKey: AppStrings.onboardingTitle3,
      bodyKey: AppStrings.onboardingBody3,
    ),
  ];

  bool get isLastPage => currentPage.value == pages.length - 1;

  void onPageChanged(int index) {
    currentPage.value = index;
  }

  void nextPage() {
    if (isLastPage) {
      finishOnboarding();
    } else {
      pageController.nextPage(
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  void skip() {
    finishOnboarding();
  }

  Future<void> finishOnboarding() async {
    await storageService.setFirstTimeCompleted();
    Get.offNamed(AppRoutes.login);
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}
