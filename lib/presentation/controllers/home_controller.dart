import 'package:get/get.dart';
import '../../core/constants/app_strings.dart';
import '../../core/services/weather_service.dart';
import 'outfits_controller.dart';
import 'wardrobe_controller.dart';

class DayPlanModel {
  final DateTime date;
  final String dayKey;
  final String dayLabel;
  final bool isToday;
  final bool hasOutfit;
  final String? outfitEmoji;
  final OutfitModel? outfit;
  final CalendarOutfitModel? calendarPlan;

  const DayPlanModel({
    required this.date,
    required this.dayKey,
    required this.dayLabel,
    required this.isToday,
    this.hasOutfit = false,
    this.outfitEmoji,
    this.outfit,
    this.calendarPlan,
  });
}

class HomeController extends GetxController {
  // ─── Weather ─────────────────────────────────────────────────────────────────
  final Rx<WeatherData?> weather = Rx<WeatherData?>(null);
  final RxBool isWeatherLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    _loadWeather();
  }

  Future<void> _loadWeather() async {
    isWeatherLoading.value = true;
    weather.value = await WeatherService.fetchWeather();
    isWeatherLoading.value = false;
  }

  void refreshWeather() => _loadWeather();

  // ─── Weather display helpers ──────────────────────────────────────────────────
  String get weatherLine {
    final w = weather.value;
    if (w == null) return '';
    final temp = w.temperature.round();
    return '${w.icon} ${w.cityName}  $temp°C • ${w.season}';
  }

  // ─── Greeting ─────────────────────────────────────────────────────────────────
  String get greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return AppStrings.greetingMorning.tr;
    if (hour < 18) return AppStrings.greetingAfternoon.tr;
    return AppStrings.greetingEvening.tr;
  }

  // ─── Connected Controllers ───────────────────────────────────────────────────
  WardrobeController? get _wardrobeCtrl =>
      Get.isRegistered<WardrobeController>() ? Get.find<WardrobeController>() : null;

  OutfitsController? get _outfitsCtrl =>
      Get.isRegistered<OutfitsController>() ? Get.find<OutfitsController>() : null;

  // ─── Wardrobe stats linked to WardrobeController ──────────────────────────────
  int get tops => _wardrobeCtrl?.countByCategory(ClothingCategory.tops) ?? 0;
  int get bottoms => _wardrobeCtrl?.countByCategory(ClothingCategory.bottoms) ?? 0;
  int get outerwear => _wardrobeCtrl?.countByCategory(ClothingCategory.outerwear) ?? 0;
  int get hijab => _wardrobeCtrl?.countByCategory(ClothingCategory.hijab) ?? 0;
  int get shoes => _wardrobeCtrl?.countByCategory(ClothingCategory.shoes) ?? 0;
  int get accessories => _wardrobeCtrl?.countByCategory(ClothingCategory.accessories) ?? 0;
  int get suits => _wardrobeCtrl?.countByCategory(ClothingCategory.suits) ?? 0;
  int get bags => _wardrobeCtrl?.countByCategory(ClothingCategory.bags) ?? 0;

  int get totalPieces =>
      tops + bottoms + outerwear + hijab + shoes + accessories + suits + bags;

  int get savedLooks => _outfitsCtrl?.outfits.length ?? 0;

  // ─── Real Today's Look (Connected to Outfits & Calendar) ─────────────────────
  CalendarOutfitModel? get todayPlan => _outfitsCtrl?.getPlanForDate(DateTime.now());

  OutfitModel? get todayOutfit {
    final plan = todayPlan;
    if (plan == null) return null;
    return _outfitsCtrl?.savedOutfits.firstWhereOrNull((o) => o.id == plan.outfitId);
  }

  List<ClothingItem> get todayOutfitItems {
    final outfit = todayOutfit;
    if (outfit == null || _wardrobeCtrl == null) return [];
    return outfit.itemIds
        .map((id) => _wardrobeCtrl!.items.firstWhereOrNull((i) => i.id == id))
        .whereType<ClothingItem>()
        .toList();
  }

  bool get isTodayWorn => todayPlan?.isWorn ?? false;

  void toggleTodayWorn() {
    _outfitsCtrl?.toggleWornForDate(DateTime.now());
  }

  // ─── Real Weekly planner ───────────────────────────────────────────────────────
  List<DayPlanModel> get weeklyPlan {
    final now = DateTime.now();
    final outfitsCtrl = _outfitsCtrl;
    final bool isArabic = Get.locale?.languageCode == 'ar';
    const dayLabels = [
      ('Mon', 'الإثنين'),
      ('Tue', 'الثلاثاء'),
      ('Wed', 'الأربعاء'),
      ('Thu', 'الخميس'),
      ('Fri', 'الجمعة'),
      ('Sat', 'السبت'),
      ('Sun', 'الأحد'),
    ];

    // Find Monday of current week
    final todayNormalized = DateTime(now.year, now.month, now.day);
    final monday = todayNormalized.subtract(Duration(days: todayNormalized.weekday - 1));

    return List.generate(7, (i) {
      final dayDate = monday.add(Duration(days: i));
      final d = dayLabels[i];
      final plan = outfitsCtrl?.getPlanForDate(dayDate);
      final hasOutfit = plan != null;
      final outfit = hasOutfit
          ? outfitsCtrl?.savedOutfits.firstWhereOrNull((o) => o.id == plan.outfitId)
          : null;

      return DayPlanModel(
        date: dayDate,
        dayKey: d.$1,
        dayLabel: isArabic ? d.$2 : d.$1,
        isToday: dayDate.day == now.day && dayDate.month == now.month && dayDate.year == now.year,
        hasOutfit: hasOutfit,
        outfitEmoji: hasOutfit ? (plan.isWorn ? '✅' : '✨') : null,
        outfit: outfit,
        calendarPlan: plan,
      );
    });
  }
}
