import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/services/gemini_stylist_service.dart';
import '../../core/services/wardrobe_sync_service.dart';
import 'wardrobe_controller.dart';

class OutfitModel {
  final String id;
  final String name;
  final String occasion; // 'casual', 'formal', 'work', 'event', 'university'
  final String season; // 'all', 'summer', 'winter', 'autumn', 'spring'
  final List<String> itemIds;
  final bool createdWithAi;
  final String? stylistAdvice;
  final int? matchScore;
  final List<String> tags;
  final DateTime createdAt;

  OutfitModel({
    required this.id,
    required this.name,
    required this.occasion,
    required this.season,
    required this.itemIds,
    this.createdWithAi = false,
    this.stylistAdvice,
    this.matchScore,
    this.tags = const [],
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'occasion': occasion,
    'season': season,
    'itemIds': itemIds,
    'createdWithAi': createdWithAi,
    'stylistAdvice': stylistAdvice,
    'matchScore': matchScore,
    'tags': tags,
    'createdAt': createdAt.toIso8601String(),
  };

  factory OutfitModel.fromJson(Map<String, dynamic> json) => OutfitModel(
    id: json['id'] as String,
    name: json['name'] as String,
    occasion: json['occasion'] as String? ?? 'casual',
    season: json['season'] as String? ?? 'all',
    itemIds: List<String>.from(json['itemIds'] ?? []),
    createdWithAi: json['createdWithAi'] as bool? ?? false,
    stylistAdvice: json['stylistAdvice'] as String?,
    matchScore: json['matchScore'] as int?,
    tags: List<String>.from(json['tags'] ?? []),
    createdAt: json['createdAt'] != null
        ? DateTime.tryParse(json['createdAt'] as String) ?? DateTime.now()
        : DateTime.now(),
  );
}

class CalendarOutfitModel {
  final String dateKey; // 'yyyy-MM-dd'
  final String outfitId;
  final String note;
  final bool isWorn;

  CalendarOutfitModel({
    required this.dateKey,
    required this.outfitId,
    this.note = '',
    this.isWorn = false,
  });

  Map<String, dynamic> toJson() => {
    'dateKey': dateKey,
    'outfitId': outfitId,
    'note': note,
    'isWorn': isWorn,
  };

  factory CalendarOutfitModel.fromJson(Map<String, dynamic> json) => CalendarOutfitModel(
    dateKey: json['dateKey'] as String,
    outfitId: json['outfitId'] as String,
    note: json['note'] as String? ?? '',
    isWorn: json['isWorn'] as bool? ?? false,
  );
}

class OutfitsController extends GetxController {
  static const String _outfitsKey = 'wardi_saved_outfits';
  static const String _calendarKey = 'wardi_calendar_plans';

  final RxList<OutfitModel> outfits = <OutfitModel>[].obs;
  List<OutfitModel> get savedOutfits => outfits;
  final RxMap<String, CalendarOutfitModel> calendarPlans = <String, CalendarOutfitModel>{}.obs;

  final Rx<DateTime> selectedDate = DateTime.now().obs;
  final Rx<String> selectedOccasionFilter = 'all'.obs;

  @override
  void onInit() {
    super.onInit();
    _loadFromLocal();
    syncWithCloud();
  }

  Future<void> syncWithCloud() async {
    try {
      // Upload any local-only outfits/plans & pull missing ones from Firestore
      for (final o in outfits) {
        await WardrobeSyncService.syncOutfitToCloud(o);
      }
      for (final p in calendarPlans.values) {
        await WardrobeSyncService.syncCalendarPlanToCloud(p);
      }

      final cloudOutfits = await WardrobeSyncService.fetchOutfitsFromCloud();
      if (cloudOutfits.isNotEmpty) {
        final existingIds = outfits.map((o) => o.id).toSet();
        bool added = false;
        for (final co in cloudOutfits) {
          if (!existingIds.contains(co.id)) {
            outfits.add(co);
            added = true;
          }
        }
        if (added) await _saveOutfitsToLocal();
      }

      final cloudPlans = await WardrobeSyncService.fetchCalendarPlansFromCloud();
      if (cloudPlans.isNotEmpty) {
        bool updated = false;
        cloudPlans.forEach((key, plan) {
          if (!calendarPlans.containsKey(key)) {
            calendarPlans[key] = plan;
            updated = true;
          }
        });
        if (updated) await _saveCalendarToLocal();
      }
    } catch (e) {
      debugPrint('[OutfitsController] Cloud sync notice: $e');
    }
  }

  void _loadFromLocal() {
    if (Get.isRegistered<SharedPreferences>()) {
      final prefs = Get.find<SharedPreferences>();

      // Load outfits
      final outfitsJson = prefs.getString(_outfitsKey);
      if (outfitsJson != null && outfitsJson.isNotEmpty) {
        try {
          final List<dynamic> list = jsonDecode(outfitsJson);
          outfits.value = list.map((e) => OutfitModel.fromJson(e)).toList();
        } catch (e) {
          debugPrint('Error loading outfits: $e');
        }
      }

      // Load calendar plans
      final calendarJson = prefs.getString(_calendarKey);
      if (calendarJson != null && calendarJson.isNotEmpty) {
        try {
          final Map<String, dynamic> map = jsonDecode(calendarJson);
          calendarPlans.value = map.map(
            (k, v) => MapEntry(k, CalendarOutfitModel.fromJson(v)),
          );
        } catch (e) {
          debugPrint('Error loading calendar plans: $e');
        }
      }
    }
  }

  Future<void> _saveOutfitsToLocal() async {
    if (Get.isRegistered<SharedPreferences>()) {
      final prefs = Get.find<SharedPreferences>();
      final list = outfits.map((o) => o.toJson()).toList();
      await prefs.setString(_outfitsKey, jsonEncode(list));
    }
  }

  Future<void> _saveCalendarToLocal() async {
    if (Get.isRegistered<SharedPreferences>()) {
      final prefs = Get.find<SharedPreferences>();
      final map = calendarPlans.map((k, v) => MapEntry(k, v.toJson()));
      await prefs.setString(_calendarKey, jsonEncode(map));
    }
  }

  // ─── Outfit CRUD ───────────────────────────────────────────────────────────
  void createOutfit({
    required String name,
    required String occasion,
    required String season,
    required List<String> itemIds,
    bool createdWithAi = false,
    String? stylistAdvice,
    int? matchScore,
    List<String> tags = const [],
  }) {
    final outfit = OutfitModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      occasion: occasion,
      season: season,
      itemIds: itemIds,
      createdWithAi: createdWithAi,
      stylistAdvice: stylistAdvice,
      matchScore: matchScore,
      tags: tags,
      createdAt: DateTime.now(),
    );
    outfits.insert(0, outfit);
    _saveOutfitsToLocal();
    WardrobeSyncService.syncOutfitToCloud(outfit);
  }

  void updateOutfit({
    required String id,
    required String name,
    required String occasion,
    required String season,
    required List<String> itemIds,
    String? stylistAdvice,
    int? matchScore,
    List<String> tags = const [],
  }) {
    final index = outfits.indexWhere((o) => o.id == id);
    if (index != -1) {
      final existing = outfits[index];
      final updated = OutfitModel(
        id: existing.id,
        name: name,
        occasion: occasion,
        season: season,
        itemIds: itemIds,
        createdWithAi: existing.createdWithAi,
        stylistAdvice: stylistAdvice ?? existing.stylistAdvice,
        matchScore: matchScore ?? existing.matchScore,
        tags: tags.isNotEmpty ? tags : existing.tags,
        createdAt: existing.createdAt,
      );
      outfits[index] = updated;
      _saveOutfitsToLocal();
      outfits.refresh();
      WardrobeSyncService.syncOutfitToCloud(updated);
    }
  }

  void deleteOutfit(String id) {
    outfits.removeWhere((o) => o.id == id);
    _saveOutfitsToLocal();
    WardrobeSyncService.deleteOutfitFromCloud(id);
    // Remove from calendar if assigned
    final removedDates = calendarPlans.entries
        .where((e) => e.value.outfitId == id)
        .map((e) => e.key)
        .toList();
    calendarPlans.removeWhere((_, plan) => plan.outfitId == id);
    _saveCalendarToLocal();
    for (final key in removedDates) {
      WardrobeSyncService.deleteCalendarPlanFromCloud(key);
    }
  }

  OutfitModel? getOutfitById(String id) {
    try {
      return outfits.firstWhere((o) => o.id == id);
    } catch (_) {
      return null;
    }
  }

  List<OutfitModel> get filteredOutfits {
    if (selectedOccasionFilter.value == 'all') return outfits;
    return outfits.where((o) => o.occasion == selectedOccasionFilter.value).toList();
  }

  // ─── Calendar Management ───────────────────────────────────────────────────
  String formatDateKey(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  CalendarOutfitModel? getPlanForDate(DateTime dt) {
    final key = formatDateKey(dt);
    return calendarPlans[key];
  }

  void assignOutfitToDate(DateTime date, String outfitId, {String note = ''}) {
    final key = formatDateKey(date);
    final plan = CalendarOutfitModel(
      dateKey: key,
      outfitId: outfitId,
      note: note,
      isWorn: false,
    );
    calendarPlans[key] = plan;
    _saveCalendarToLocal();
    WardrobeSyncService.syncCalendarPlanToCloud(plan);
  }

  void scheduleOutfitOnDate(String outfitId, DateTime date) =>
      assignOutfitToDate(date, outfitId);

  void removeOutfitFromDate(DateTime date) {
    final key = formatDateKey(date);
    calendarPlans.remove(key);
    _saveCalendarToLocal();
    WardrobeSyncService.deleteCalendarPlanFromCloud(key);
  }

  void toggleWornForDate(DateTime date) {
    final key = formatDateKey(date);
    final current = calendarPlans[key];
    if (current != null) {
      final updated = CalendarOutfitModel(
        dateKey: key,
        outfitId: current.outfitId,
        note: current.note,
        isWorn: !current.isWorn,
      );
      calendarPlans[key] = updated;
      _saveCalendarToLocal();
      WardrobeSyncService.syncCalendarPlanToCloud(updated);
    }
  }

  // ─── AI Stylist Recommendation Engine ──────────────────────────────────────
  Future<OutfitModel?> generateAiOutfitAsync({
    required String occasion,
    required String season,
    String? fixedItemId,
    bool includeHijab = true,
    String? weatherContext,
  }) async {
    final wardrobeCtrl = Get.isRegistered<WardrobeController>()
        ? Get.find<WardrobeController>()
        : null;

    if (wardrobeCtrl == null || wardrobeCtrl.items.isEmpty) return null;

    final result = await GeminiStylistService.coordinateOutfit(
      wardrobeItems: wardrobeCtrl.items,
      occasion: occasion,
      season: season,
      fixedItemId: fixedItemId,
      includeHijab: includeHijab,
      weatherContext: weatherContext,
    );

    if (result == null) return null;

    return OutfitModel(
      id: 'preview_${DateTime.now().millisecondsSinceEpoch}',
      name: result.outfitName,
      occasion: occasion,
      season: season,
      itemIds: result.selectedItemIds,
      createdWithAi: true,
      stylistAdvice: result.stylistAdvice,
      matchScore: result.matchScore,
      tags: result.styleTags,
      createdAt: DateTime.now(),
    );
  }

  OutfitModel? generateAiOutfit({
    required String occasion,
    required String season,
    String? fixedItemId,
    bool includeHijab = false,
  }) {
    final wardrobeCtrl = Get.isRegistered<WardrobeController>()
        ? Get.find<WardrobeController>()
        : null;

    if (wardrobeCtrl == null || wardrobeCtrl.items.isEmpty) return null;

    final allItems = wardrobeCtrl.items;
    final selectedIds = <String>[];

    // If user selected a required piece, start with it
    if (fixedItemId != null) {
      final fixed = allItems.firstWhereOrNull((i) => i.id == fixedItemId);
      if (fixed != null) selectedIds.add(fixed.id);
    }

    // 1. Tops
    final tops = allItems.where((i) => i.category == ClothingCategory.tops).toList();
    if (tops.isNotEmpty && !selectedIds.any((id) => allItems.firstWhere((i) => i.id == id).category == ClothingCategory.tops)) {
      tops.shuffle();
      selectedIds.add(tops.first.id);
    }

    // 2. Bottoms
    final bottoms = allItems.where((i) => i.category == ClothingCategory.bottoms).toList();
    if (bottoms.isNotEmpty && !selectedIds.any((id) => allItems.firstWhere((i) => i.id == id).category == ClothingCategory.bottoms)) {
      bottoms.shuffle();
      selectedIds.add(bottoms.first.id);
    }

    // 3. Hijab / Scarf (if selected or available)
    if (includeHijab) {
      final hijabs = allItems.where((i) => i.category == ClothingCategory.hijab).toList();
      if (hijabs.isNotEmpty) {
        hijabs.shuffle();
        selectedIds.add(hijabs.first.id);
      }
    }

    // 4. Outerwear or Suits (for formal/winter)
    if (occasion == 'formal' || season == 'winter') {
      final outer = allItems.where((i) => i.category == ClothingCategory.suits || i.category == ClothingCategory.outerwear).toList();
      if (outer.isNotEmpty) {
        outer.shuffle();
        selectedIds.add(outer.first.id);
      }
    }

    // 5. Shoes
    final shoes = allItems.where((i) => i.category == ClothingCategory.shoes).toList();
    if (shoes.isNotEmpty) {
      shoes.shuffle();
      selectedIds.add(shoes.first.id);
    }

    // 6. Accessories / Bags
    final bags = allItems.where((i) => i.category == ClothingCategory.bags || i.category == ClothingCategory.accessories).toList();
    if (bags.isNotEmpty) {
      bags.shuffle();
      selectedIds.add(bags.first.id);
    }

    if (selectedIds.isEmpty) return null;

    return OutfitModel(
      id: 'preview_${DateTime.now().millisecondsSinceEpoch}',
      name: _suggestOutfitName(occasion),
      occasion: occasion,
      season: season,
      itemIds: selectedIds,
      createdWithAi: true,
      createdAt: DateTime.now(),
    );
  }

  String _suggestOutfitName(String occasion) {
    final isArabic = Get.locale?.languageCode == 'ar';
    switch (occasion) {
      case 'formal':
        return isArabic ? 'إطلالة فورمال أنيقة ✨' : 'Elegant Formal Look ✨';
      case 'work':
        return isArabic ? 'طقم دوام وعمل مريح 💼' : 'Work & Business Look 💼';
      case 'university':
        return isArabic ? 'ستايل جامعة شبابي 🎓' : 'Campus University Style 🎓';
      case 'event':
        return isArabic ? 'طقم مناسبة وسهرة راقية 🌟' : 'Evening Event Look 🌟';
      case 'casual':
      default:
        return isArabic ? 'إطلالة كاجوال يومية ☕' : 'Daily Casual Look ☕';
    }
  }
}
