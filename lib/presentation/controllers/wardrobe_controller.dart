import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/services/background_removal_service.dart';
import '../../core/services/wardrobe_sync_service.dart';
import '../views/wardrobe/widgets/item_image_editor_view.dart';

enum ClothingCategory {
  tops,
  bottoms,
  suits,
  outerwear,
  hijab,
  shoes,
  accessories,
  bags,
}

extension ClothingCategoryExt on ClothingCategory {
  String get labelAr {
    switch (this) {
      case ClothingCategory.tops: return 'تيشرتات وقمصان';
      case ClothingCategory.bottoms: return 'بناطيل وتنانير';
      case ClothingCategory.suits: return 'بدل وجاكيتات';
      case ClothingCategory.outerwear: return 'معاطف وسترات';
      case ClothingCategory.hijab: return 'طرح وحجاب';
      case ClothingCategory.shoes: return 'أحذية';
      case ClothingCategory.accessories: return 'إكسسوارات';
      case ClothingCategory.bags: return 'حقائب';
    }
  }

  String get labelEn {
    switch (this) {
      case ClothingCategory.tops: return 'Tops & Shirts';
      case ClothingCategory.bottoms: return 'Pants & Skirts';
      case ClothingCategory.suits: return 'Suits & Blazers';
      case ClothingCategory.outerwear: return 'Coats & Jackets';
      case ClothingCategory.hijab: return 'Hijabs & Scarves';
      case ClothingCategory.shoes: return 'Shoes';
      case ClothingCategory.accessories: return 'Accessories';
      case ClothingCategory.bags: return 'Bags';
    }
  }

  String get emoji {
    switch (this) {
      case ClothingCategory.tops: return '👕';
      case ClothingCategory.bottoms: return '👖';
      case ClothingCategory.suits: return '🤵';
      case ClothingCategory.outerwear: return '🧥';
      case ClothingCategory.hijab: return '🧕';
      case ClothingCategory.shoes: return '👟';
      case ClothingCategory.accessories: return '💍';
      case ClothingCategory.bags: return '👜';
    }
  }
}

class ClothingItem {
  final String id;
  final String name;
  final ClothingCategory category;
  final String? imagePath;
  final String? cloudImageUrl;
  final String colorTag;
  final String brand;
  final DateTime addedAt;

  ClothingItem({
    required this.id,
    required this.name,
    required this.category,
    this.imagePath,
    this.cloudImageUrl,
    required this.colorTag,
    required this.brand,
    required this.addedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'category': category.name,
    'imagePath': imagePath,
    'cloudImageUrl': cloudImageUrl,
    'colorTag': colorTag,
    'brand': brand,
    'addedAt': addedAt.toIso8601String(),
  };

  factory ClothingItem.fromJson(Map<String, dynamic> json) => ClothingItem(
    id: json['id'] as String,
    name: json['name'] as String,
    category: ClothingCategory.values.firstWhere(
      (c) => c.name == json['category'],
      orElse: () => ClothingCategory.tops,
    ),
    imagePath: json['imagePath'] as String?,
    cloudImageUrl: json['cloudImageUrl'] as String?,
    colorTag: json['colorTag'] as String? ?? '#808080',
    brand: json['brand'] as String? ?? '',
    addedAt: json['addedAt'] != null
        ? DateTime.tryParse(json['addedAt'] as String) ?? DateTime.now()
        : DateTime.now(),
  );
}

class WardrobeController extends GetxController {
  static const String _storageKey = 'wardi_clothing_items';

  final RxList<ClothingItem> items = <ClothingItem>[].obs;
  final Rx<ClothingCategory?> selectedCategory = Rx<ClothingCategory?>(null);
  final RxString searchQuery = ''.obs;
  final RxBool isAddingItem = false.obs;

  // Add item form fields
  final RxString newItemName = ''.obs;
  final RxString newItemBrand = ''.obs;
  final RxString newItemColor = ''.obs;
  final Rx<ClothingCategory> newItemCategory = ClothingCategory.tops.obs;
  final Rx<String?> newItemImagePath = Rx<String?>(null);

  @override
  void onInit() {
    super.onInit();
    _loadSavedItems();
    _syncWithCloud();
    // Pre-download on-device ML Kit segmentation model in the background
    BackgroundRemovalService.warmUpAiModel();
  }

  Future<void> _syncWithCloud() async {
    try {
      final cloudItems = await WardrobeSyncService.fetchItemsFromCloud();
      if (cloudItems.isNotEmpty) {
        final existingIds = items.map((i) => i.id).toSet();
        for (final ci in cloudItems) {
          if (!existingIds.contains(ci.id)) {
            items.add(ci);
          }
        }
        await _saveItemsLocally();
      }
    } catch (e) {
      debugPrint('[WardrobeController] Cloud sync notice: $e');
    }
  }

  void _loadSavedItems() {
    if (Get.isRegistered<SharedPreferences>()) {
      final prefs = Get.find<SharedPreferences>();
      final savedStr = prefs.getString(_storageKey);
      if (savedStr != null && savedStr.isNotEmpty) {
        try {
          final List<dynamic> list = jsonDecode(savedStr);
          items.value = list.map((e) => ClothingItem.fromJson(e)).toList();
        } catch (e) {
          debugPrint('Error loading saved wardrobe items: $e');
        }
      }
    }
  }

  Future<void> _saveItemsLocally() async {
    if (Get.isRegistered<SharedPreferences>()) {
      final prefs = Get.find<SharedPreferences>();
      final list = items.map((i) => i.toJson()).toList();
      await prefs.setString(_storageKey, jsonEncode(list));
    }
  }

  List<ClothingItem> get _searchedItems {
    final q = searchQuery.value.trim().toLowerCase();
    if (q.isEmpty) return items;
    return items.where((i) {
      return i.name.toLowerCase().contains(q) ||
          i.brand.toLowerCase().contains(q) ||
          i.colorTag.toLowerCase().contains(q) ||
          i.category.labelAr.toLowerCase().contains(q) ||
          i.category.labelEn.toLowerCase().contains(q);
    }).toList();
  }

  List<ClothingItem> get filteredItems {
    final base = _searchedItems;
    if (selectedCategory.value == null) return base;
    return base.where((i) => i.category == selectedCategory.value).toList();
  }

  Map<ClothingCategory, List<ClothingItem>> get groupedItems {
    final base = _searchedItems;
    final map = <ClothingCategory, List<ClothingItem>>{};
    for (final cat in ClothingCategory.values) {
      final catItems = base.where((i) => i.category == cat).toList();
      if (catItems.isNotEmpty) map[cat] = catItems;
    }
    return map;
  }

  int countByCategory(ClothingCategory cat) =>
      items.where((i) => i.category == cat).length;

  void selectCategory(ClothingCategory? cat) => selectedCategory.value = cat;

  Future<bool> pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 1440,
      maxHeight: 1440,
    );
    if (picked != null) {
      // Launch editor and AI background removal screen
      final editedPath = await Get.to<String?>(() => ItemImageEditorView(
        initialImagePath: picked.path,
      ));
      if (editedPath != null && editedPath.isNotEmpty) {
        newItemImagePath.value = editedPath;
        // Auto-detect garment dominant color like Acloset
        final colorHex = await BackgroundRemovalService.detectDominantColor(editedPath);
        newItemColor.value = colorHex;
        return true;
      }
    }
    return false;
  }

  Future<void> editCurrentImage() async {
    final currentPath = newItemImagePath.value;
    if (currentPath == null || currentPath.isEmpty) return;
    final editedPath = await Get.to<String?>(() => ItemImageEditorView(
      initialImagePath: currentPath,
    ));
    if (editedPath != null && editedPath.isNotEmpty) {
      newItemImagePath.value = editedPath;
      final colorHex = await BackgroundRemovalService.detectDominantColor(editedPath);
      newItemColor.value = colorHex;
    }
  }

  void addItem() {
    if (newItemName.value.trim().isEmpty) return;
    final item = ClothingItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: newItemName.value.trim(),
      category: newItemCategory.value,
      imagePath: newItemImagePath.value,
      colorTag: newItemColor.value.isEmpty ? '#888888' : newItemColor.value,
      brand: newItemBrand.value.trim().isEmpty ? '-' : newItemBrand.value.trim(),
      addedAt: DateTime.now(),
    );
    items.add(item);
    _saveItemsLocally();
    // Background cloud sync to Firebase
    WardrobeSyncService.syncItemToCloud(item);
    resetForm();
    Get.back();
  }

  void prepareFormForEdit(ClothingItem item) {
    newItemName.value = item.name;
    newItemBrand.value = item.brand == '-' ? '' : item.brand;
    newItemColor.value = item.colorTag;
    newItemCategory.value = item.category;
    newItemImagePath.value = item.imagePath;
  }

  void updateItem(String id) {
    if (newItemName.value.trim().isEmpty) return;
    final idx = items.indexWhere((i) => i.id == id);
    if (idx == -1) return;

    final existing = items[idx];
    final imageChanged = existing.imagePath != newItemImagePath.value;

    final updated = ClothingItem(
      id: existing.id,
      name: newItemName.value.trim(),
      category: newItemCategory.value,
      imagePath: newItemImagePath.value,
      cloudImageUrl: imageChanged ? null : existing.cloudImageUrl,
      colorTag: newItemColor.value.isEmpty ? '#888888' : newItemColor.value,
      brand: newItemBrand.value.trim().isEmpty ? '-' : newItemBrand.value.trim(),
      addedAt: existing.addedAt,
    );

    items[idx] = updated;
    items.refresh();
    _saveItemsLocally();
    WardrobeSyncService.syncItemToCloud(updated);
    resetForm();
    Get.back();
  }

  void resetForm() {
    newItemName.value = '';
    newItemBrand.value = '';
    newItemColor.value = '';
    newItemCategory.value = ClothingCategory.tops;
    newItemImagePath.value = null;
  }

  void deleteItem(String id) {
    items.removeWhere((i) => i.id == id);
    _saveItemsLocally();
    // Delete from Firebase
    WardrobeSyncService.deleteItemFromCloud(id);
  }
}
