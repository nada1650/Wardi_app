import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/localization/app_translations.dart';
import 'core/localization/localization_service.dart';
import 'core/routes/app_pages.dart';
import 'core/services/firebase_service.dart';
import 'core/services/notification_service.dart';
import 'core/services/storage_service.dart';
import 'core/theme/app_theme.dart';
import 'presentation/bindings/initial_binding.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize Core Services
  final sharedPreferences = await SharedPreferences.getInstance();
  Get.put<SharedPreferences>(sharedPreferences, permanent: true);

  final storageService = await StorageService().init();
  Get.put<StorageService>(storageService, permanent: true);

  final firebaseService = await FirebaseService().init();
  Get.put<FirebaseService>(firebaseService, permanent: true);

  final localizationService = await LocalizationService().init();
  Get.put<LocalizationService>(localizationService, permanent: true);

  // Initialize Local Notifications
  await NotificationService.init();

  runApp(const WARDIApp());
}

class WARDIApp extends StatelessWidget {
  const WARDIApp({super.key});

  @override
  Widget build(BuildContext context) {
    final localizationService = LocalizationService.to;

    return Obx(() => GetMaterialApp(
          title: 'WARDI',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          translations: AppTranslations(),
          locale: localizationService.currentLocale,
          fallbackLocale: LocalizationService.localeArabic,
          initialBinding: InitialBinding(),
          initialRoute: AppPages.initial,
          getPages: AppPages.routes,
        ));
  }
}
