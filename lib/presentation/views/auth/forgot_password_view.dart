import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/validators.dart';
import '../../controllers/auth_controller.dart';
import '../../widgets/custom_button.dart';
import 'widgets/auth_header.dart';
import 'widgets/auth_text_field.dart';

class ForgotPasswordView extends GetView<AuthController> {
  const ForgotPasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Get.back(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppDimensions.pagePadding,
          child: Form(
            key: controller.forgotFormKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AuthHeader(
                  title: AppStrings.forgotPassword.tr,
                  subtitle: AppStrings.forgotPasswordSubtitle.tr,
                  showLanguageToggle: false,
                ),
                const SizedBox(height: 32),

                AuthTextField(
                  label: AppStrings.email.tr,
                  hint: AppStrings.emailHint.tr,
                  controller: controller.forgotEmailController,
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.validateEmail,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => controller.sendPasswordReset(),
                ),
                const SizedBox(height: 28),

                Obx(() => CustomButton(
                      text: AppStrings.resetPasswordBtn.tr,
                      isLoading: controller.isLoading.value,
                      onPressed: controller.sendPasswordReset,
                    )),
                const SizedBox(height: 18),

                CustomButton(
                  text: AppStrings.backToLogin.tr,
                  variant: ButtonVariant.text,
                  onPressed: () => Get.back(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
