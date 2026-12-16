import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../controllers/main_nav_controller.dart';
import '../../../controllers/wardrobe_controller.dart';
import '../../wardrobe/closet_analytics_view.dart';

class WardrobeSnapshotWidget extends StatelessWidget {
  final int tops;
  final int bottoms;
  final int outerwear;
  final int hijab;
  final int shoes;
  final int accessories;
  final int savedLooks;

  const WardrobeSnapshotWidget({
    super.key,
    required this.tops,
    required this.bottoms,
    required this.outerwear,
    required this.hijab,
    required this.shoes,
    required this.accessories,
    required this.savedLooks,
  });

  void _navigateToCategory(ClothingCategory? category) {
    if (Get.isRegistered<WardrobeController>()) {
      Get.find<WardrobeController>().selectCategory(category);
    }
    if (Get.isRegistered<MainNavController>()) {
      Get.find<MainNavController>().changeTab(1); // 1 = Wardrobe Tab
    }
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Get.locale?.languageCode == 'ar';
    final categories = [
      (AppStrings.categoryTops.tr, '👕', tops, ClothingCategory.tops),
      (AppStrings.categoryBottoms.tr, '👖', bottoms, ClothingCategory.bottoms),
      (isArabic ? 'طرح وحجاب' : 'Hijab', '🧕', hijab, ClothingCategory.hijab),
      (AppStrings.categoryOuterwear.tr, '🧥', outerwear, ClothingCategory.outerwear),
      (AppStrings.categoryShoes.tr, '👟', shoes, ClothingCategory.shoes),
      (AppStrings.categoryAccessories.tr, '💍', accessories, ClothingCategory.accessories),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Header ──────────────────────────────────────────────────────
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppStrings.wardrobeOverview.tr,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.darkText,
              ),
            ),
            Row(
              children: [
                GestureDetector(
                  onTap: () => Get.to(() => const ClosetAnalyticsView()),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.secondary,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.insights_rounded, size: 13, color: AppColors.brown),
                        const SizedBox(width: 4),
                        Text(
                          isArabic ? 'التحليلات 📊' : 'Analytics 📊',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.brown),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => _navigateToCategory(null),
                  child: Text(
                    AppStrings.viewAllCloset.tr,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),

        const SizedBox(height: 14),

        // ── 2x3 grid ────────────────────────────────────────────────────
        GridView.count(
          crossAxisCount: 3,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.1,
          children: categories
              .map(
                (c) => _CategoryCard(
                  label: c.$1,
                  emoji: c.$2,
                  count: c.$3,
                  onTap: () => _navigateToCategory(c.$4),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final String label;
  final String emoji;
  final int count;
  final VoidCallback onTap;

  const _CategoryCard({
    required this.label,
    required this.emoji,
    required this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: AppColors.darkText.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.darkText,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 2),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: AppColors.secondary.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '$count',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.brown,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
