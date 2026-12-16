import 'package:get/get.dart';

class MainNavController extends GetxController {
  final RxInt currentIndex = 0.obs;

  void changeTab(int index) {
    if (index == 2) return; // Center FAB handled separately
    currentIndex.value = index;
  }

  bool get isHome => currentIndex.value == 0;
  bool get isWardrobe => currentIndex.value == 1;
  bool get isOutfits => currentIndex.value == 3;
  bool get isAiStylist => currentIndex.value == 4;
}
