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

class SignUpView extends GetView<AuthController> {
  const SignUpView({super.key});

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
            key: controller.signUpFormKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                AuthHeader(
                  title: AppStrings.signUpTitle.tr,
                  subtitle: AppStrings.signUpSubtitle.tr,
                  showLanguageToggle: false,
                ),
                const SizedBox(height: 28),

                // Full Name Input
                AuthTextField(
                  label: AppStrings.fullName.tr,
                  hint: AppStrings.fullNameHint.tr,
                  controller: controller.signUpNameController,
                  prefixIcon: Icons.person_outline_rounded,
                  validator: Validators.validateName,
                ),
                const SizedBox(height: 18),

                // Email Input
                AuthTextField(
                  label: AppStrings.email.tr,
                  hint: AppStrings.emailHint.tr,
                  controller: controller.signUpEmailController,
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.validateEmail,
                ),
                const SizedBox(height: 18),

                // Password Input
                Obx(() => AuthTextField(
                      label: AppStrings.password.tr,
                      hint: AppStrings.passwordHint.tr,
                      controller: controller.signUpPasswordController,
                      isPassword: true,
                      obscureText: controller.isPasswordHidden.value,
                      onToggleObscure: controller.togglePasswordVisibility,
                      prefixIcon: Icons.lock_outline_rounded,
                      validator: Validators.validatePassword,
                    )),
                const SizedBox(height: 18),

                // Confirm Password Input
                Obx(() => AuthTextField(
                      label: AppStrings.confirmPassword.tr,
                      hint: AppStrings.confirmPasswordHint.tr,
                      controller: controller.signUpConfirmPasswordController,
                      isPassword: true,
                      obscureText: controller.isConfirmPasswordHidden.value,
                      onToggleObscure: controller.toggleConfirmPasswordVisibility,
                      prefixIcon: Icons.lock_outline_rounded,
                      validator: (val) => Validators.validateConfirmPassword(
                        val,
                        controller.signUpPasswordController.text,
                      ),
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => controller.signUp(),
                    )),
                const SizedBox(height: 16),

                // Terms Notice
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: Text(
                    AppStrings.termsNotice.tr,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.mutedText,
                      height: 1.4,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Create Account Button
                Obx(() => CustomButton(
                      text: AppStrings.signUpBtn.tr,
                      isLoading: controller.isLoading.value,
                      onPressed: controller.signUp,
                    )),
                const SizedBox(height: 24),

                // Already Have Account? Sign In
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      AppStrings.alreadyHaveAccount.tr,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.mutedText,
                      ),
                    ),
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: () => Get.back(),
                      child: Text(
                        AppStrings.loginBtn.tr,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.brown,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
