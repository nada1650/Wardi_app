import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../controllers/outfits_controller.dart';
import '../../../controllers/wardrobe_controller.dart';

class OutfitCardWidget extends StatelessWidget {
  final OutfitModel outfit;
  final VoidCallback? onTap;
  final VoidCallback? onSchedule;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const OutfitCardWidget({
    super.key,
    required this.outfit,
    this.onTap,
    this.onSchedule,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isArabic = Get.locale?.languageCode == 'ar';
    final wardrobeCtrl = Get.isRegistered<WardrobeController>()
        ? Get.find<WardrobeController>()
        : Get.put(WardrobeController());

    // Resolve clothing items in this outfit
    final items = outfit.itemIds
        .map((id) => wardrobeCtrl.items.firstWhereOrNull((i) => i.id == id))
        .whereType<ClothingItem>()
        .toList();

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: AppColors.darkText.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            // ── Flexible Collage Preview ──────────────────────────────────────
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.35),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: items.isEmpty
                    ? const Center(child: Text('✨', style: TextStyle(fontSize: 36)))
                    : _buildCollage(items),
              ),
            ),

            // ── Info & Badges ────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          outfit.name,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.darkText,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (outfit.createdWithAi)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            '✨ AI',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      _tagChip(_getOccasionLabel(outfit.occasion, isArabic)),
                      const SizedBox(width: 6),
                      Text(
                        '${items.length} ${isArabic ? 'قطع' : 'items'}',
                        style: TextStyle(
                          fontSize: 10,
                          color: AppColors.darkText.withValues(alpha: 0.5),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Actions: Schedule in Calendar, Edit, or Delete
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: onSchedule,
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            decoration: BoxDecoration(
                              border: Border.all(color: AppColors.primary, width: 1.2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.calendar_month_rounded, size: 12, color: AppColors.primary),
                                const SizedBox(width: 4),
                                Text(
                                  isArabic ? 'جدولة' : 'Schedule',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 5),
                      // Edit Button
                      GestureDetector(
                        onTap: onEdit,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.edit_outlined,
                            size: 14,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 5),
                      // Delete Button
                      GestureDetector(
                        onTap: onDelete,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.redAccent.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.delete_outline_rounded,
                            size: 14,
                            color: Colors.redAccent,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

  Widget _buildCollage(List<ClothingItem> items) {
    if (items.length == 1) {
      return Center(child: _flexibleItemImage(items[0]));
    }
    if (items.length == 2) {
      return Row(
        children: [
          Expanded(child: _flexibleItemImage(items[0])),
          const SizedBox(width: 4),
          Expanded(child: _flexibleItemImage(items[1])),
        ],
      );
    }
    // 3 or 4 items: 2x2 grid
    return Column(
      children: [
        Expanded(
          child: Row(
            children: [
              Expanded(child: _flexibleItemImage(items[0])),
              const SizedBox(width: 4),
              Expanded(child: _flexibleItemImage(items[1])),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Expanded(
          child: Row(
            children: [
              Expanded(child: _flexibleItemImage(items[2])),
              const SizedBox(width: 4),
              if (items.length > 3)
                Expanded(child: _flexibleItemImage(items[3]))
              else
                const Expanded(child: SizedBox()),
            ],
          ),
        ),
      ],
    );
  }

  Widget _flexibleItemImage(ClothingItem item) {
    Widget content;
    if (item.imagePath != null && File(item.imagePath!).existsSync()) {
      content = Image.file(File(item.imagePath!), fit: BoxFit.contain);
    } else if (item.cloudImageUrl != null && item.cloudImageUrl!.isNotEmpty) {
      content = Image.network(item.cloudImageUrl!, fit: BoxFit.contain);
    } else {
      content = Center(
        child: Text(item.category.emoji, style: const TextStyle(fontSize: 26)),
      );
    }
    return Container(
      width: double.infinity,
      height: double.infinity,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Center(child: content),
    );
  }

  Widget _tagChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: AppColors.brown),
      ),
    );
  }

  String _getOccasionLabel(String occasion, bool isArabic) {
    switch (occasion) {
      case 'casual':
        return isArabic ? 'كاجوال' : 'Casual';
      case 'formal':
        return isArabic ? 'رسمي' : 'Formal';
      case 'work':
        return isArabic ? 'عمل' : 'Work';
      case 'university':
        return isArabic ? 'جامعة' : 'University';
      case 'event':
        return isArabic ? 'مناسبات' : 'Event';
      default:
        return occasion;
    }
  }
}
