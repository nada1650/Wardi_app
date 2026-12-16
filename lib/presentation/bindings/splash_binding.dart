import 'package:get/get.dart';
import '../../core/services/storage_service.dart';
import '../../domain/usecases/get_current_user_usecase.dart';
import '../controllers/splash_controller.dart';

class SplashBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<SplashController>(
      SplashController(
        storageService: Get.find<StorageService>(),
        getCurrentUserUseCase: Get.find<GetCurrentUserUseCase>(),
      ),
    );
  }
}
