import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../controllers/home_controller.dart';

class HomeHeaderWidget extends StatelessWidget {
  final String greeting;
  final String userName;

  const HomeHeaderWidget({
    super.key,
    required this.greeting,
    required this.userName,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      color: AppColors.background,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Top row ────────────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _LanguageToggleChip(),
              Text(
                AppStrings.appName.tr,
                style: const TextStyle(
                  fontFamily: 'CormorantGaramond',
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.brown,
                  letterSpacing: 2.5,
                ),
              ),
              GestureDetector(
                onTap: () => Get.toNamed(AppRoutes.settings),
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.secondary,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.primary, width: 2),
                  ),
                  child: const Icon(Icons.person_rounded, color: AppColors.brown, size: 22),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // ── Greeting ───────────────────────────────────────────────
          Text(
            greeting,
            style: TextStyle(
              fontSize: 14,
              color: AppColors.darkText.withValues(alpha: 0.6),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            userName,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: AppColors.darkText,
              height: 1.2,
            ),
          ),

          const SizedBox(height: 10),

          // ── Weather strip ──────────────────────────────────────────
          _WeatherStrip(),
        ],
      ),
    );
  }
}

// ─── Weather Strip ─────────────────────────────────────────────────────────────
class _WeatherStrip extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<HomeController>();
    return Obx(() {
      if (ctrl.isWeatherLoading.value) {
        return _weatherContainer(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 12,
                height: 12,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'جاري تحديد موقعك...',
                style: const TextStyle(fontSize: 12, color: AppColors.brown),
              ),
            ],
          ),
        );
      }

      final w = ctrl.weather.value;
      if (w == null) {
        return _weatherContainer(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.location_off_rounded, size: 14, color: AppColors.primary),
              const SizedBox(width: 6),
              Text(
                'تعذّر جلب الطقس',
                style: const TextStyle(fontSize: 12, color: AppColors.brown),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: ctrl.refreshWeather,
                child: const Icon(Icons.refresh_rounded, size: 14, color: AppColors.primary),
              ),
            ],
          ),
        );
      }

      return GestureDetector(
        onTap: ctrl.refreshWeather,
        child: _weatherContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(w.icon, style: const TextStyle(fontSize: 16)),
                  const SizedBox(width: 6),
                  Text(
                    '${w.cityName}  ${w.temperature.round()}°C • ${w.description}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.brown,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                w.styleHint,
                style: TextStyle(
                  fontSize: 11,
                  color: AppColors.darkText.withValues(alpha: 0.55),
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _weatherContainer({required Widget child}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}

// ─── Language Toggle ───────────────────────────────────────────────────────────
class _LanguageToggleChip extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isArabic = Get.locale?.languageCode == 'ar';
    return GestureDetector(
      onTap: () {
        if (isArabic) {
          Get.updateLocale(const Locale('en', 'US'));
        } else {
          Get.updateLocale(const Locale('ar', 'SA'));
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.secondary,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Text(
          isArabic ? 'EN' : 'ع',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.brown,
          ),
        ),
      ),
    );
  }
}
