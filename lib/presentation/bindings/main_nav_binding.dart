import 'package:get/get.dart';
import '../controllers/main_nav_controller.dart';
import '../controllers/home_controller.dart';
import '../controllers/wardrobe_controller.dart';
import '../controllers/outfits_controller.dart';

class MainNavBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MainNavController>(() => MainNavController(), fenix: true);
    Get.lazyPut<HomeController>(() => HomeController(), fenix: true);
    Get.lazyPut<WardrobeController>(() => WardrobeController(), fenix: true);
    Get.lazyPut<OutfitsController>(() => OutfitsController(), fenix: true);
  }
}
