import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService extends GetxService {
  static StorageService get to => Get.find<StorageService>();

  static const String _firstTimeKey = 'is_first_time';
  static const String _userTokenKey = 'user_token';
  static const String _rememberMeKey = 'remember_me';
  static const String _keepLoggedInKey = 'keep_logged_in';
  static const String _savedEmailKey = 'saved_email';
  static const String _removeBgApiKey = 'remove_bg_api_key';
  static const String _geminiApiKey = 'gemini_api_key';

  late SharedPreferences _prefs;

  Future<StorageService> init() async {
    _prefs = await SharedPreferences.getInstance();
    return this;
  }

  bool get isFirstTime => _prefs.getBool(_firstTimeKey) ?? true;

  Future<void> setFirstTimeCompleted() async {
    await _prefs.setBool(_firstTimeKey, false);
  }

  String? get userToken => _prefs.getString(_userTokenKey);

  Future<void> saveUserToken(String token) async {
    await _prefs.setString(_userTokenKey, token);
  }

  Future<void> clearUserToken() async {
    await _prefs.remove(_userTokenKey);
  }

  bool get isRememberMe => _prefs.getBool(_rememberMeKey) ?? false;

  bool get shouldAutoLogin => _prefs.getBool(_keepLoggedInKey) ?? isRememberMe;

  Future<void> setKeepLoggedIn(bool value) async {
    await _prefs.setBool(_keepLoggedInKey, value);
  }

  Future<void> setRememberMe(bool value, {String? email}) async {
    await _prefs.setBool(_rememberMeKey, value);
    await _prefs.setBool(_keepLoggedInKey, value);
    if (value && email != null) {
      await _prefs.setString(_savedEmailKey, email);
    } else {
      await _prefs.remove(_savedEmailKey);
    }
  }

  String? get savedEmail => _prefs.getString(_savedEmailKey);

  String? get removeBgApiKey => _prefs.getString(_removeBgApiKey);

  Future<void> setRemoveBgApiKey(String key) async {
    await _prefs.setString(_removeBgApiKey, key);
  }

  String? get geminiApiKey => _prefs.getString(_geminiApiKey);

  Future<void> setGeminiApiKey(String key) async {
    await _prefs.setString(_geminiApiKey, key);
  }
}
