import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/utils/validators.dart';
import '../../controllers/auth_controller.dart';
import '../../widgets/custom_button.dart';
import 'widgets/auth_header.dart';
import 'widgets/auth_text_field.dart';
import 'widgets/social_auth_button.dart';

class LoginView extends GetView<AuthController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppDimensions.pagePadding,
          child: Form(
            key: controller.loginFormKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header (Language switch + Logo + Titles)
                AuthHeader(
                  title: AppStrings.loginTitle.tr,
                  subtitle: AppStrings.loginSubtitle.tr,
                ),
                const SizedBox(height: 32),

                // Email Input
                AuthTextField(
                  label: AppStrings.email.tr,
                  hint: AppStrings.emailHint.tr,
                  controller: controller.loginEmailController,
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.validateEmail,
                ),
                const SizedBox(height: 20),

                // Password Input
                Obx(() => AuthTextField(
                      label: AppStrings.password.tr,
                      hint: AppStrings.passwordHint.tr,
                      controller: controller.loginPasswordController,
                      isPassword: true,
                      obscureText: controller.isPasswordHidden.value,
                      onToggleObscure: controller.togglePasswordVisibility,
                      prefixIcon: Icons.lock_outline_rounded,
                      validator: Validators.validatePassword,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => controller.signIn(),
                    )),
                const SizedBox(height: 12),

                // Remember Me & Forgot Password Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () => controller.toggleRememberMe(!controller.rememberMe.value),
                      child: Row(
                        children: [
                          Obx(() => SizedBox(
                                height: 24,
                                width: 24,
                                child: Checkbox(
                                  value: controller.rememberMe.value,
                                  onChanged: controller.toggleRememberMe,
                                  activeColor: AppColors.primary,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                              )),
                          const SizedBox(width: 8),
                          Text(
                            AppStrings.rememberMe.tr,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.darkText,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        final typedEmail = controller.loginEmailController.text.trim();
                        if (typedEmail.isNotEmpty) {
                          controller.forgotEmailController.text = typedEmail;
                        }
                        Get.toNamed(AppRoutes.forgotPassword);
                      },
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        AppStrings.forgotPassword.tr,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.brown,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // Sign In Button
                Obx(() => CustomButton(
                      text: AppStrings.loginBtn.tr,
                      isLoading: controller.isLoading.value,
                      onPressed: controller.signIn,
                    )),
                const SizedBox(height: 14),

                // Guest Mode Option
                CustomButton(
                  text: AppStrings.exploreAsGuest.tr,
                  variant: ButtonVariant.outlined,
                  icon: Icons.person_outline_rounded,
                  onPressed: controller.signInAsGuest,
                ),
                const SizedBox(height: 26),

                // Divider: Or Continue With
                Row(
                  children: [
                    const Expanded(child: Divider()),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Text(
                        AppStrings.orContinueWith.tr,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.mutedText,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const Expanded(child: Divider()),
                  ],
                ),
                const SizedBox(height: 20),

                // Social Logins (Apple button shown only on iOS)
                Row(
                  children: [
                    Expanded(
                      child: SocialAuthButton.google(
                        label: 'Google',
                        onTap: () => controller.signInWithGoogle(),
                      ),
                    ),
                    if (!kIsWeb && Platform.isIOS) ...[
                      const SizedBox(width: 14),
                      Expanded(
                        child: SocialAuthButton.apple(
                          label: 'Apple',
                          onTap: () => controller.signInAsGuest(),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 32),

                // Switch to Sign Up
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      AppStrings.dontHaveAccount.tr,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.mutedText,
                      ),
                    ),
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: () => Get.toNamed(AppRoutes.signUp),
                      child: Text(
                        AppStrings.signUpBtn.tr,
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
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
