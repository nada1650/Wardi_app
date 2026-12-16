import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalizationService extends GetxService {
  static LocalizationService get to => Get.find<LocalizationService>();

  static const String _langPrefKey = 'selected_language';

  // Supported Locales
  static const Locale localeEnglish = Locale('en', 'US');
  static const Locale localeArabic = Locale('ar', 'SA');

  static const List<Locale> supportedLocales = [
    localeEnglish,
    localeArabic,
  ];

  late SharedPreferences _prefs;
  final Rx<Locale> _currentLocale = localeArabic.obs;

  Locale get currentLocale => _currentLocale.value;
  bool get isArabic => _currentLocale.value.languageCode == 'ar';

  Future<LocalizationService> init() async {
    _prefs = await SharedPreferences.getInstance();
    final savedLang = _prefs.getString(_langPrefKey);

    if (savedLang != null) {
      if (savedLang == 'ar') {
        _currentLocale.value = localeArabic;
      } else {
        _currentLocale.value = localeEnglish;
      }
    } else {
      // Default to Arabic or device locale
      final deviceLocale = Get.deviceLocale;
      if (deviceLocale != null && deviceLocale.languageCode == 'ar') {
        _currentLocale.value = localeArabic;
      } else {
        _currentLocale.value = localeArabic; // Arabic as requested default
      }
    }
    return this;
  }

  Future<void> changeLocale(Locale locale) async {
    if (!supportedLocales.contains(locale)) return;
    _currentLocale.value = locale;
    await _prefs.setString(_langPrefKey, locale.languageCode);
    await Get.updateLocale(locale);
  }

  Future<void> toggleLanguage() async {
    if (isArabic) {
      await changeLocale(localeEnglish);
    } else {
      await changeLocale(localeArabic);
    }
  }
}
