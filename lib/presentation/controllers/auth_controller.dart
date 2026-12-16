import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/constants/app_strings.dart';
import '../../core/routes/app_routes.dart';
import '../../core/services/storage_service.dart';
import '../../core/utils/custom_snackbar.dart';
import '../../data/datasources/auth_local_datasource.dart';
import '../../data/models/user_model.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/get_current_user_usecase.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/reset_password_usecase.dart';
import '../../domain/usecases/signup_usecase.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthController extends GetxController {
  final LoginUseCase loginUseCase;
  final SignUpUseCase signUpUseCase;
  final LogoutUseCase logoutUseCase;
  final GetCurrentUserUseCase getCurrentUserUseCase;
  final ResetPasswordUseCase resetPasswordUseCase;
  final AuthRepository authRepository;
  final StorageService storageService;

  AuthController({
    required this.loginUseCase,
    required this.signUpUseCase,
    required this.logoutUseCase,
    required this.getCurrentUserUseCase,
    required this.resetPasswordUseCase,
    required this.authRepository,
    required this.storageService,
  });

  // Controllers for Login
  final loginEmailController = TextEditingController();
  final loginPasswordController = TextEditingController();
  final loginFormKey = GlobalKey<FormState>();

  // Controllers for Sign Up
  final signUpNameController = TextEditingController();
  final signUpEmailController = TextEditingController();
  final signUpPasswordController = TextEditingController();
  final signUpConfirmPasswordController = TextEditingController();
  final signUpFormKey = GlobalKey<FormState>();

  // Controllers for Forgot Password
  final forgotEmailController = TextEditingController();
  final forgotFormKey = GlobalKey<FormState>();

  // Observables
  final RxBool isLoading = false.obs;
  final RxBool isPasswordHidden = true.obs;
  final RxBool isConfirmPasswordHidden = true.obs;
  final RxBool rememberMe = false.obs;
  final Rx<UserEntity?> currentUser = Rx<UserEntity?>(null);

  @override
  void onInit() {
    super.onInit();
    _loadSavedEmail();
    _checkCurrentUser();
  }

  void _loadSavedEmail() {
    rememberMe.value = storageService.isRememberMe;
    final saved = storageService.savedEmail;
    if (saved != null && saved.isNotEmpty) {
      loginEmailController.text = saved;
    }
  }

  Future<void> _checkCurrentUser() async {
    final user = await getCurrentUserUseCase();
    if (user != null) {
      currentUser.value = user;
    }
  }

  Future<void> updateProfile({required String name, String? photoUrl}) async {
    final current = currentUser.value;
    final updated = UserModel(
      id: current?.id ?? 'user_${DateTime.now().millisecondsSinceEpoch}',
      email: current?.email ?? '',
      name: name.trim().isEmpty ? 'WARDI Stylist' : name.trim(),
      photoUrl: photoUrl ?? current?.photoUrl,
      isGuest: current?.isGuest ?? false,
      createdAt: current?.createdAt ?? DateTime.now(),
    );
    currentUser.value = updated;
    if (Get.isRegistered<AuthLocalDataSource>()) {
      await Get.find<AuthLocalDataSource>().cacheUser(updated);
    }
  }

  void togglePasswordVisibility() {
    isPasswordHidden.value = !isPasswordHidden.value;
  }

  void toggleConfirmPasswordVisibility() {
    isConfirmPasswordHidden.value = !isConfirmPasswordHidden.value;
  }

  void toggleRememberMe(bool? value) {
    rememberMe.value = value ?? false;
  }

  Future<void> signIn() async {
    if (!loginFormKey.currentState!.validate()) return;

    try {
      isLoading.value = true;
      final email = loginEmailController.text.trim();
      final password = loginPasswordController.text;

      final user = await loginUseCase(
        email: email,
        password: password,
      );

      currentUser.value = user;
      await storageService.setRememberMe(rememberMe.value, email: email);

      CustomSnackbar.showSuccess(
        title: AppStrings.appName.tr,
        message: AppStrings.loginSuccess.tr,
      );

      Get.offAllNamed(AppRoutes.main);
    } catch (e) {
      CustomSnackbar.showError(
        title: AppStrings.appName.tr,
        message: _friendlyErrorMessage(e),
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signUp() async {
    if (!signUpFormKey.currentState!.validate()) return;

    try {
      isLoading.value = true;
      final name = signUpNameController.text.trim();
      final email = signUpEmailController.text.trim();
      final password = signUpPasswordController.text;

      final user = await signUpUseCase(
        name: name,
        email: email,
        password: password,
      );

      currentUser.value = user;
      await storageService.setKeepLoggedIn(true);

      CustomSnackbar.showSuccess(
        title: AppStrings.appName.tr,
        message: AppStrings.signUpSuccess.tr,
      );

      Get.offAllNamed(AppRoutes.main);
    } catch (e) {
      CustomSnackbar.showError(
        title: AppStrings.appName.tr,
        message: _friendlyErrorMessage(e),
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signInAsGuest() async {
    try {
      isLoading.value = true;
      final guest = await authRepository.signInAsGuest();
      currentUser.value = guest;
      await storageService.setKeepLoggedIn(true);

      CustomSnackbar.showInfo(
        title: AppStrings.appName.tr,
        message: AppStrings.guestLoginNotice.tr,
      );

      Get.offAllNamed(AppRoutes.main);
    } catch (e) {
      CustomSnackbar.showError(
        title: AppStrings.appName.tr,
        message: _friendlyErrorMessage(e),
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signInWithGoogle() async {
    try {
      isLoading.value = true;
      final user = await authRepository.signInWithGoogle();
      currentUser.value = user;
      await storageService.setKeepLoggedIn(true);

      CustomSnackbar.showSuccess(
        title: AppStrings.appName.tr,
        message: AppStrings.loginSuccess.tr,
      );

      Get.offAllNamed(AppRoutes.main);
    } catch (e) {
      CustomSnackbar.showError(
        title: AppStrings.appName.tr,
        message: _friendlyErrorMessage(e),
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> sendPasswordReset() async {
    if (!forgotFormKey.currentState!.validate()) return;

    try {
      isLoading.value = true;
      final email = forgotEmailController.text.trim();
      await resetPasswordUseCase(email: email);

      CustomSnackbar.showSuccess(
        title: AppStrings.appName.tr,
        message: AppStrings.resetLinkSent.tr,
      );

      Get.back();
    } catch (e) {
      CustomSnackbar.showError(
        title: AppStrings.appName.tr,
        message: _friendlyErrorMessage(e),
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signOut() async {
    try {
      await logoutUseCase();
      await storageService.setKeepLoggedIn(false);
      currentUser.value = null;
      CustomSnackbar.showSuccess(
        title: AppStrings.appName.tr,
        message: AppStrings.logoutSuccess.tr,
      );
      Get.offAllNamed(AppRoutes.login);
    } catch (e) {
      CustomSnackbar.showError(
        title: AppStrings.appName.tr,
        message: _friendlyErrorMessage(e),
      );
    }
  }

  String _friendlyErrorMessage(dynamic error) {
    final msg = error.toString();
    if (msg.contains('cancelled') || msg.contains('canceled')) {
      return Get.locale?.languageCode == 'ar'
          ? 'تم إلغاء تسجيل الدخول بحساب Google'
          : 'Google sign in was cancelled';
    }
    if (msg.contains('user-not-found') || msg.contains('wrong-password') || msg.contains('invalid-credential')) {
      return 'Invalid email or password / البريد الإلكتروني أو كلمة المرور غير صحيحة';
    }
    if (msg.contains('invalid-email')) {
      return 'Invalid email address / صيغة البريد الإلكتروني غير صحيحة';
    }
    if (msg.contains('too-many-requests')) {
      return 'Too many attempts, please wait / محاولات كثيرة جداً، حاول لاحقاً';
    }
    if (msg.contains('network-request-failed')) {
      return 'No internet connection / يرجى التحقق من الاتصال بالإنترنت';
    }
    if (msg.contains('email-already-in-use')) {
      return 'Email is already in use / البريد الإلكتروني مستخدم بالفعل';
    }
    if (msg.contains('weak-password')) {
      return 'Password is too weak / كلمة المرور ضعيفة جداً';
    }
    return AppStrings.errorOccurred.tr;
  }

  @override
  void onClose() {
    loginEmailController.dispose();
    loginPasswordController.dispose();
    signUpNameController.dispose();
    signUpEmailController.dispose();
    signUpPasswordController.dispose();
    signUpConfirmPasswordController.dispose();
    forgotEmailController.dispose();
    super.onClose();
  }
}
