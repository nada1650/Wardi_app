import 'package:get/get.dart';
import '../../core/services/storage_service.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/get_current_user_usecase.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/reset_password_usecase.dart';
import '../../domain/usecases/signup_usecase.dart';
import '../controllers/auth_controller.dart';

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    final authRepo = Get.find<AuthRepository>();

    Get.lazyPut<LoginUseCase>(() => LoginUseCase(authRepo), fenix: true);
    Get.lazyPut<SignUpUseCase>(() => SignUpUseCase(authRepo), fenix: true);
    Get.lazyPut<LogoutUseCase>(() => LogoutUseCase(authRepo), fenix: true);
    Get.lazyPut<ResetPasswordUseCase>(() => ResetPasswordUseCase(authRepo), fenix: true);

    Get.lazyPut<AuthController>(
      () => AuthController(
        loginUseCase: Get.find<LoginUseCase>(),
        signUpUseCase: Get.find<SignUpUseCase>(),
        logoutUseCase: Get.find<LogoutUseCase>(),
        getCurrentUserUseCase: Get.find<GetCurrentUserUseCase>(),
        resetPasswordUseCase: Get.find<ResetPasswordUseCase>(),
        authRepository: authRepo,
        storageService: Get.find<StorageService>(),
      ),
      fenix: true,
    );
  }
}
