import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../controllers/main_nav_controller.dart';
import '../../../controllers/wardrobe_controller.dart';
import '../../outfits/widgets/ai_stylist_sheet.dart';
import '../../outfits/widgets/custom_outfit_builder_sheet.dart';
import '../../wardrobe/wardrobe_view.dart';

class CreateBottomSheet extends StatelessWidget {
  const CreateBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),

          // Title
          Text(
            AppStrings.createActionTitle.tr,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.darkText,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            AppStrings.createActionSubtitle.tr,
            style: TextStyle(
              fontSize: 13,
              color: AppColors.darkText.withValues(alpha: 0.5),
            ),
          ),

          const SizedBox(height: 24),

          // Actions
          _ActionTile(
            emoji: '📸',
            title: AppStrings.scanItemTitle.tr,
            desc: AppStrings.scanItemDesc.tr,
            onTap: () async {
              Get.back();
              if (Get.isRegistered<MainNavController>()) {
                Get.find<MainNavController>().changeTab(1);
              }
              final wardrobeCtrl = Get.isRegistered<WardrobeController>()
                  ? Get.find<WardrobeController>()
                  : Get.put(WardrobeController());
              wardrobeCtrl.resetForm();
              final picked = await wardrobeCtrl.pickImage(ImageSource.camera);
              if (picked) {
                final isArabic = Get.locale?.languageCode == 'ar';
                Get.bottomSheet(
                  AddItemSheet(ctrl: wardrobeCtrl, isArabic: isArabic),
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                );
              }
            },
          ),
          const SizedBox(height: 10),
          _ActionTile(
            emoji: '✂️',
            title: AppStrings.buildOutfitTitle.tr,
            desc: AppStrings.buildOutfitDesc.tr,
            onTap: () {
              Get.back();
              if (Get.isRegistered<MainNavController>()) {
                Get.find<MainNavController>().changeTab(3); // Outfits tab
              }
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (_) => const CustomOutfitBuilderSheet(),
              );
            },
          ),
          const SizedBox(height: 10),
          _ActionTile(
            emoji: '✨',
            title: AppStrings.aiSessionTitle.tr,
            desc: AppStrings.aiSessionDesc.tr,
            onTap: () {
              Get.back();
              if (Get.isRegistered<MainNavController>()) {
                Get.find<MainNavController>().changeTab(3); // Outfits tab
              }
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (_) => const AiStylistSheet(),
              );
            },
            highlight: true,
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final String emoji;
  final String title;
  final String desc;
  final VoidCallback onTap;
  final bool highlight;

  const _ActionTile({
    required this.emoji,
    required this.title,
    required this.desc,
    required this.onTap,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: highlight
              ? AppColors.brown.withValues(alpha: 0.08)
              : AppColors.secondary.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: highlight ? AppColors.brown.withValues(alpha: 0.3) : AppColors.border,
          ),
        ),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: highlight ? AppColors.brown : AppColors.darkText,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    desc,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.darkText.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: AppColors.brown.withValues(alpha: 0.5),
            ),
          ],
        ),
      ),
    );
  }
}
