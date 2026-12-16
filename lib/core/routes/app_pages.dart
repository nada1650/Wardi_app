import 'package:get/get.dart';

import '../../presentation/bindings/main_nav_binding.dart';
import '../../presentation/bindings/onboarding_binding.dart';
import '../../presentation/bindings/splash_binding.dart';
import '../../presentation/views/auth/forgot_password_view.dart';
import '../../presentation/views/auth/login_view.dart';
import '../../presentation/views/auth/signup_view.dart';
import '../../presentation/views/main_nav/main_nav_view.dart';
import '../../presentation/views/onboarding/onboarding_view.dart';
import '../../presentation/views/settings/settings_view.dart';
import '../../presentation/views/splash/splash_view.dart';
import 'app_routes.dart';

class AppPages {
  AppPages._();

  static const initial = AppRoutes.splash;

  static final routes = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashView(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: AppRoutes.onboarding,
      page: () => const OnboardingView(),
      binding: OnboardingBinding(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginView(),
      
      transition: Transition.rightToLeftWithFade,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: AppRoutes.signUp,
      page: () => const SignUpView(),
     
      transition: Transition.rightToLeftWithFade,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: AppRoutes.forgotPassword,
      page: () => const ForgotPasswordView(),
     
      transition: Transition.rightToLeftWithFade,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: AppRoutes.main,
      page: () => const MainNavView(),
      binding: MainNavBinding(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 350),
    ),
    GetPage(
      name: AppRoutes.settings,
      page: () => const SettingsView(),
      
      transition: Transition.rightToLeftWithFade,
      transitionDuration: const Duration(milliseconds: 280),
    ),
  ];
}
