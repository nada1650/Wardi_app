import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../controllers/home_controller.dart';
import '../../../controllers/main_nav_controller.dart';
import '../../../controllers/outfits_controller.dart';
import '../../../controllers/wardrobe_controller.dart';
import '../../outfits/widgets/ai_stylist_sheet.dart';
import '../../outfits/widgets/custom_outfit_builder_sheet.dart';

class WeeklyPlannerStrip extends StatelessWidget {
  final List<DayPlanModel> days;

  const WeeklyPlannerStrip({super.key, required this.days});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Section header ─────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.weeklyPlannerTitle.tr,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkText,
                    ),
                  ),
                  Text(
                    AppStrings.weeklyPlannerSubtitle.tr,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.darkText.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () {
                  if (Get.isRegistered<MainNavController>()) {
                    Get.find<MainNavController>().changeTab(3);
                  }
                },
                child: Text(
                  AppStrings.viewCalendar.tr,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // ── Horizontal day chips ───────────────────────────────────────
        SizedBox(
          height: 96,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            physics: const BouncingScrollPhysics(),
            itemCount: days.length,
            itemBuilder: (ctx, i) => _DayChip(
              day: days[i],
              onTap: () => _showDayOutfitDetails(ctx, days[i]),
            ),
          ),
        ),
      ],
    );
  }

  // ─── Modal Sheet Showing Day Outfit ──────────────────────────────────────────
  void _showDayOutfitDetails(BuildContext context, DayPlanModel day) {
    final isArabic = Get.locale?.languageCode == 'ar';
    final wardrobeCtrl = Get.isRegistered<WardrobeController>()
        ? Get.find<WardrobeController>()
        : Get.put(WardrobeController());
    final outfitsCtrl = Get.isRegistered<OutfitsController>()
        ? Get.find<OutfitsController>()
        : Get.put(OutfitsController());

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final outfit = day.outfit;
        final hasOutfit = outfit != null;

        // Resolve pieces
        final items = hasOutfit
            ? outfit.itemIds
                .map((id) => wardrobeCtrl.items.firstWhereOrNull((i) => i.id == id))
                .whereType<ClothingItem>()
                .toList()
            : <ClothingItem>[];

        return Container(
          decoration: const BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Title: Date
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(
                        '${day.dayLabel} • ${_formatDate(day.date, isArabic)}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkText,
                        ),
                      ),
                      if (day.isToday) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            isArabic ? 'اليوم' : 'Today',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 20),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              if (hasOutfit) ...[
                // Scheduled Outfit Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              outfit.name,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: AppColors.darkText,
                              ),
                            ),
                          ),
                          if (outfit.createdWithAi)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                '✨ AI',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Pieces Grid
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: items.map((item) {
                          Widget img;
                          if (item.imagePath != null && File(item.imagePath!).existsSync()) {
                            img = Image.file(File(item.imagePath!), fit: BoxFit.contain);
                          } else if (item.cloudImageUrl != null && item.cloudImageUrl!.isNotEmpty) {
                            img = Image.network(item.cloudImageUrl!, fit: BoxFit.contain);
                          } else {
                            img = Text(item.category.emoji, style: const TextStyle(fontSize: 24));
                          }
                          return Container(
                            width: 65,
                            height: 65,
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: AppColors.secondary.withValues(alpha: 0.35),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Expanded(child: Center(child: img)),
                                Text(
                                  item.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 8, fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 14),

                      // Worn Toggle & Remove buttons
                      Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                outfitsCtrl.toggleWornForDate(day.date);
                                Navigator.pop(ctx);
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                decoration: BoxDecoration(
                                  color: day.calendarPlan?.isWorn == true
                                      ? const Color(0xFF2E7D32)
                                      : AppColors.secondary,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: day.calendarPlan?.isWorn == true
                                        ? Colors.green
                                        : AppColors.border,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    day.calendarPlan?.isWorn == true
                                        ? (isArabic ? '✓ تم الارتداء' : '✓ Worn')
                                        : (isArabic ? 'تعليم كـ تم ارتداؤه' : 'Mark as Worn'),
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: day.calendarPlan?.isWorn == true
                                          ? Colors.white
                                          : AppColors.brown,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          TextButton(
                            onPressed: () {
                              outfitsCtrl.removeOutfitFromDate(day.date);
                              Navigator.pop(ctx);
                            },
                            child: Text(
                              isArabic ? 'إزالة الطقم' : 'Remove',
                              style: const TextStyle(color: Colors.redAccent, fontSize: 11),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ] else ...[
                // Empty state for this day
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      const Text('🗓️', style: TextStyle(fontSize: 38)),
                      const SizedBox(height: 8),
                      Text(
                        isArabic ? 'لم تحدد طقماً لهذا اليوم' : 'No outfit planned for this day',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkText,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              onPressed: () {
                                Navigator.pop(ctx);
                                _showPickOutfitSheet(context, outfitsCtrl, day.date, isArabic);
                              },
                              icon: const Icon(Icons.checkroom_rounded, size: 15, color: Colors.white),
                              label: Text(
                                isArabic ? 'اختر طقماً' : 'Pick Look',
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              onPressed: () {
                                Navigator.pop(ctx);
                                showModalBottomSheet(
                                  context: context,
                                  isScrollControlled: true,
                                  backgroundColor: Colors.transparent,
                                  builder: (_) => const AiStylistSheet(),
                                );
                              },
                              icon: const Icon(Icons.auto_awesome, size: 15, color: AppColors.primary),
                              label: Text(
                                isArabic ? 'ستايلست AI' : 'AI Stylist',
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 14),
              // Open full calendar link
              Center(
                child: TextButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    if (Get.isRegistered<MainNavController>()) {
                      Get.find<MainNavController>().changeTab(3);
                    }
                  },
                  icon: const Icon(Icons.calendar_month_rounded, size: 16, color: AppColors.primary),
                  label: Text(
                    isArabic ? 'فتح التقويم الكامل والتخطيط للأيام 🗓️' : 'Open Full Calendar 🗓️',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showPickOutfitSheet(
    BuildContext context,
    OutfitsController outfitsCtrl,
    DateTime date,
    bool isArabic,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        final list = outfitsCtrl.savedOutfits;
        return Container(
          height: MediaQuery.of(context).size.height * 0.65,
          decoration: const BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                isArabic ? 'اختر طقماً لهذا اليوم' : 'Select an Outfit for this day',
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.darkText),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: list.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('👗', style: TextStyle(fontSize: 40)),
                            const SizedBox(height: 8),
                            Text(
                              isArabic ? 'لا توجد أطقم محفوظة بعد!' : 'No saved outfits yet!',
                              style: const TextStyle(fontSize: 13, color: AppColors.mutedText),
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                              onPressed: () {
                                Navigator.pop(context);
                                showModalBottomSheet(
                                  context: context,
                                  isScrollControlled: true,
                                  backgroundColor: Colors.transparent,
                                  builder: (_) => const CustomOutfitBuilderSheet(),
                                );
                              },
                              child: Text(isArabic ? 'تصميم طقم جديد' : 'Build Outfit', style: const TextStyle(color: Colors.white)),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        itemCount: list.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, i) {
                          final o = list[i];
                          return ListTile(
                            tileColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                              side: const BorderSide(color: AppColors.border),
                            ),
                            leading: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppColors.secondary.withValues(alpha: 0.5),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Center(
                                child: Text(o.createdWithAi ? '✨' : '👗', style: const TextStyle(fontSize: 20)),
                              ),
                            ),
                            title: Text(o.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                            subtitle: Text('${o.itemIds.length} ${isArabic ? 'قطع' : 'items'} • ${o.occasion}', style: const TextStyle(fontSize: 10)),
                            trailing: const Icon(Icons.add_circle_outline_rounded, color: AppColors.primary),
                            onTap: () {
                              outfitsCtrl.scheduleOutfitOnDate(o.id, date);
                              Navigator.pop(context);
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatDate(DateTime d, bool isArabic) {
    const monthsAr = ['يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', 'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'];
    if (isArabic) {
      return '${d.day} ${monthsAr[d.month - 1]}';
    }
    return '${d.day}/${d.month}';
  }
}

class _DayChip extends StatelessWidget {
  final DayPlanModel day;
  final VoidCallback onTap;

  const _DayChip({required this.day, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 68,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: day.isToday
              ? AppColors.primary
              : (day.hasOutfit
                  ? AppColors.secondary.withValues(alpha: 0.8)
                  : AppColors.secondary.withValues(alpha: 0.4)),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: day.isToday
                ? AppColors.primary
                : (day.hasOutfit ? AppColors.primary.withValues(alpha: 0.4) : AppColors.border),
            width: day.isToday ? 2 : 1,
          ),
          boxShadow: day.isToday
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  )
                ]
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              day.dayLabel,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: day.isToday ? AppColors.white : AppColors.brown,
              ),
            ),
            const SizedBox(height: 6),
            if (day.hasOutfit && day.outfitEmoji != null)
              Text(day.outfitEmoji!, style: const TextStyle(fontSize: 20))
            else
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: day.isToday
                      ? AppColors.white.withValues(alpha: 0.25)
                      : AppColors.border,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.add_rounded,
                  size: 15,
                  color: day.isToday ? AppColors.white : AppColors.brown.withValues(alpha: 0.6),
                ),
              ),
            const SizedBox(height: 2),
            Text(
              '${day.date.day}',
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.bold,
                color: day.isToday ? Colors.white70 : AppColors.darkText.withValues(alpha: 0.4),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
