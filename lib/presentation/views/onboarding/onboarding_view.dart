import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../controllers/onboarding_controller.dart';
import '../../widgets/custom_button.dart';
import 'widgets/language_toggle_button.dart';
import 'widgets/onboarding_item_widget.dart';

class OnboardingView extends GetView<OnboardingController> {
  const OnboardingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar: Language Switcher and Skip Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const LanguageToggleButton(),
                  Obx(() {
                    if (controller.isLastPage) {
                      return const SizedBox(width: 48);
                    }
                    return TextButton(
                      onPressed: controller.skip,
                      child: Text(
                        AppStrings.skip.tr,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.brown,
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),

            // PageView for slides
            Expanded(
              child: PageView.builder(
                controller: controller.pageController,
                itemCount: controller.pages.length,
                onPageChanged: controller.onPageChanged,
                itemBuilder: (context, index) {
                  return OnboardingItemWidget(
                    index: index,
                    model: controller.pages[index],
                  );
                },
              ),
            ),

            // Bottom Navigation Area: Page Indicators & Action Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
              child: Column(
                children: [
                  // Animated Dot Indicators
                  Obx(() => Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          controller.pages.length,
                          (index) {
                            final isActive = controller.currentPage.value == index;
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              margin: const EdgeInsets.symmetric(horizontal: 4.0),
                              height: 7.0,
                              width: isActive ? 28.0 : 7.0,
                              decoration: BoxDecoration(
                                color: isActive ? AppColors.primary : AppColors.border,
                                borderRadius: BorderRadius.circular(4.0),
                              ),
                            );
                          },
                        ),
                      )),
                  const SizedBox(height: 24),

                  // Next / Get Started Button
                  Obx(() => CustomButton(
                        text: controller.isLastPage
                            ? AppStrings.getStarted.tr
                            : AppStrings.next.tr,
                        icon: controller.isLastPage
                            ? Icons.arrow_forward_rounded
                            : null,
                        onPressed: controller.nextPage,
                      )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
