import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import '../constants/api_keys.dart';

class WeatherData {
  final String cityName;
  final double temperature;
  final String description;
  final String icon; // weather emoji
  final int humidity;
  final double windSpeed;
  final String season;

  const WeatherData({
    required this.cityName,
    required this.temperature,
    required this.description,
    required this.icon,
    required this.humidity,
    required this.windSpeed,
    required this.season,
  });

  /// What to wear recommendation based on temp
  String get styleHint {
    final isArabic = Get.locale?.languageCode == 'ar';
    if (temperature < 10) {
      return isArabic ? 'طقس بارد — المعطف ضروري' : 'Cold — Layer up with a coat';
    } else if (temperature < 18) {
      return isArabic ? 'طقس معتدل — جاكيت خفيف مثالي' : 'Cool — A light jacket works great';
    } else if (temperature < 26) {
      return isArabic ? 'طقس لطيف — ملابس كاجوال مريحة' : 'Pleasant — Casual & comfortable';
    } else {
      return isArabic ? 'طقس حار — ملابس خفيفة وفاتحة' : 'Hot — Light & breathable fabrics';
    }
  }
}

class WeatherService {
  static String get _apiKey => ApiKeys.openWeatherApiKey.isNotEmpty
      ? ApiKeys.openWeatherApiKey
      : 'YOUR_OPENWEATHERMAP_API_KEY';
  static const String _baseUrl = 'https://api.openweathermap.org/data/2.5/weather';

  /// Map OWM icon codes to emojis
  static String _iconEmoji(String iconCode) {
    if (iconCode.startsWith('01')) return '☀️';
    if (iconCode.startsWith('02')) return '🌤️';
    if (iconCode.startsWith('03') || iconCode.startsWith('04')) return '☁️';
    if (iconCode.startsWith('09') || iconCode.startsWith('10')) return '🌧️';
    if (iconCode.startsWith('11')) return '⛈️';
    if (iconCode.startsWith('13')) return '❄️';
    if (iconCode.startsWith('50')) return '🌫️';
    return '🌡️';
  }

  static String _getSeason(double lat, int month) {
    final isNorthernHemisphere = lat >= 0;
    final isArabic = Get.locale?.languageCode == 'ar';
    if (isNorthernHemisphere) {
      if (month >= 3 && month <= 5) return isArabic ? 'ربيع' : 'Spring';
      if (month >= 6 && month <= 8) return isArabic ? 'صيف' : 'Summer';
      if (month >= 9 && month <= 11) return isArabic ? 'خريف' : 'Autumn';
      return isArabic ? 'شتاء' : 'Winter';
    } else {
      if (month >= 3 && month <= 5) return isArabic ? 'خريف' : 'Autumn';
      if (month >= 6 && month <= 8) return isArabic ? 'شتاء' : 'Winter';
      if (month >= 9 && month <= 11) return isArabic ? 'ربيع' : 'Spring';
      return isArabic ? 'صيف' : 'Summer';
    }
  }

  /// Get device location permission and coordinates
  static Future<Position?> _getLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled()
          .timeout(const Duration(seconds: 2), onTimeout: () => false);
      if (!serviceEnabled) return null;

      LocationPermission permission = await Geolocator.checkPermission()
          .timeout(const Duration(seconds: 2), onTimeout: () => LocationPermission.denied);
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission()
            .timeout(const Duration(seconds: 3), onTimeout: () => LocationPermission.denied);
        if (permission == LocationPermission.denied) return null;
      }
      if (permission == LocationPermission.deniedForever) return null;

      // Try fast last known position first
      final lastKnown = await Geolocator.getLastKnownPosition();
      if (lastKnown != null) return lastKnown;

      try {
        return await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.low,
            timeLimit: Duration(seconds: 3),
          ),
        );
      } catch (_) {
        return null;
      }
    } catch (_) {
      return null;
    }
  }

  /// Fetch weather for current location
  static Future<WeatherData?> fetchWeather() async {
    try {
      final position = await _getLocation();
      if (position == null) return _fallbackWeather();

      final isArabic = Get.locale?.languageCode == 'ar';
      final lang = isArabic ? 'ar' : 'en';

      final uri = Uri.parse(
        '$_baseUrl?lat=${position.latitude}&lon=${position.longitude}'
        '&appid=$_apiKey&units=metric&lang=$lang',
      );

      final response = await http.get(uri).timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) return _fallbackWeather();

      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final weather = (json['weather'] as List).first as Map<String, dynamic>;
      final main = json['main'] as Map<String, dynamic>;
      final wind = json['wind'] as Map<String, dynamic>;
      final month = DateTime.now().month;

      return WeatherData(
        cityName: json['name'] as String,
        temperature: (main['temp'] as num).toDouble(),
        description: weather['description'] as String,
        icon: _iconEmoji(weather['icon'] as String),
        humidity: (main['humidity'] as num).toInt(),
        windSpeed: (wind['speed'] as num).toDouble(),
        season: _getSeason(position.latitude, month),
      );
    } catch (_) {
      return _fallbackWeather();
    }
  }

  /// Fallback when no internet/location
  static WeatherData _fallbackWeather() {
    final isArabic = Get.locale?.languageCode == 'ar';
    return WeatherData(
      cityName: isArabic ? 'موقعك' : 'Your Location',
      temperature: 22,
      description: isArabic ? 'مشمس' : 'Sunny',
      icon: '☀️',
      humidity: 50,
      windSpeed: 3.0,
      season: isArabic ? 'خريف' : 'Autumn',
    );
  }
}
