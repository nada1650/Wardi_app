import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/services/notification_service.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/home_controller.dart';
import '../../controllers/outfits_controller.dart';
import '../outfits/widgets/ai_stylist_sheet.dart';
import '../outfits/widgets/custom_outfit_builder_sheet.dart';
import 'widgets/home_header_widget.dart';
import 'widgets/todays_look_card.dart';
import 'widgets/ai_stylist_callout_card.dart';
import 'widgets/weekly_planner_strip.dart';
import 'widgets/wardrobe_snapshot_widget.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  void _openAiStylist(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AiStylistSheet(),
    );
  }

  void _showPickTodayOutfitSheet(BuildContext context) {
    final outfitsCtrl = Get.isRegistered<OutfitsController>()
        ? Get.find<OutfitsController>()
        : Get.put(OutfitsController());
    final isArabic = Get.locale?.languageCode == 'ar';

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
                isArabic ? 'اختيار إطلالة اليوم' : "Select Today's Look",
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
                            const SizedBox(height: 14),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                              onPressed: () {
                                Navigator.pop(context);
                                showModalBottomSheet(
                                  context: context,
                                  isScrollControlled: true,
                                  backgroundColor: Colors.transparent,
                                  builder: (_) => const CustomOutfitBuilderSheet(),
                                );
                              },
                              icon: const Icon(Icons.add, color: Colors.white, size: 16),
                              label: Text(
                                isArabic ? 'تصميم طقم جديد' : 'Build Custom Outfit',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                              ),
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
                            trailing: const Icon(Icons.check_circle_outline_rounded, color: AppColors.primary),
                            onTap: () {
                              outfitsCtrl.scheduleOutfitOnDate(o.id, DateTime.now());
                              Navigator.pop(context);
                              _showOutfitReminderTimePicker(context, o);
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

  void _showOutfitReminderTimePicker(BuildContext context, OutfitModel outfit) async {
    final isArabic = Get.locale?.languageCode == 'ar';
    final initialTime = await NotificationService.getReminderTime();

    if (!context.mounted) return;

    final picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
      helpText: isArabic ? 'حددي موعد تنبيهكِ لإطلالة اليوم ⏰' : "Set Today's Look Alert Time ⏰",
      confirmText: isArabic ? 'تأكيد التنبيه' : 'Set Alert',
      cancelText: isArabic ? 'إلغاء' : 'Cancel',
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );

    if (picked != null) {
      await NotificationService.scheduleOutfitReminderOnDate(
        id: outfit.id.hashCode,
        date: DateTime.now(),
        time: picked,
        outfitName: outfit.name,
        isArabic: isArabic,
      );

      final hour = picked.hourOfPeriod == 0 ? 12 : picked.hourOfPeriod;
      final minute = picked.minute.toString().padLeft(2, '0');
      final period = picked.period == DayPeriod.am
          ? (isArabic ? 'ص' : 'AM')
          : (isArabic ? 'م' : 'PM');

      Get.snackbar(
        isArabic ? 'تم ضبط منبه الإطلالة 🔔✨' : 'Outfit Alert Set 🔔✨',
        isArabic
            ? 'سيرسل هاتفكِ تنبيهاً في تمام الساعة $hour:$minute $period لارتداء: "${outfit.name}"'
            : 'You will be alerted at $hour:$minute $period to wear "${outfit.name}"',
        backgroundColor: AppColors.cardBackground,
        colorText: AppColors.darkText,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final homeCtrl = Get.isRegistered<HomeController>()
        ? Get.find<HomeController>()
        : Get.put(HomeController());
    final authCtrl = Get.find<AuthController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // ── Header ──────────────────────────────────────────────────────
            SliverToBoxAdapter(
              child: HomeHeaderWidget(
                greeting: homeCtrl.greeting,
                userName: authCtrl.currentUser.value?.name ?? AppStrings.appName.tr,
              ),
            ),

            // ── Today's Look (100% Real from Outfits/Calendar) ───────────────
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              sliver: SliverToBoxAdapter(
                child: Obx(() => TodaysLookCard(
                      outfit: homeCtrl.todayOutfit,
                      items: homeCtrl.todayOutfitItems,
                      isWorn: homeCtrl.isTodayWorn,
                      onToggleWorn: homeCtrl.toggleTodayWorn,
                      onChangeLook: () => _showPickTodayOutfitSheet(context),
                      onAiStylist: () => _openAiStylist(context),
                      onSetReminder: homeCtrl.todayOutfit != null
                          ? () => _showOutfitReminderTimePicker(context, homeCtrl.todayOutfit!)
                          : null,
                    )),
              ),
            ),

            // ── AI Stylist Callout ───────────────────────────────────────────
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              sliver: const SliverToBoxAdapter(
                child: AiStylistCalloutCard(),
              ),
            ),

            // ── Weekly Planner (100% Real, Clickable Days) ───────────────────
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(0, 24, 0, 0),
              sliver: SliverToBoxAdapter(
                child: Obx(() => WeeklyPlannerStrip(
                      days: homeCtrl.weeklyPlan,
                    )),
              ),
            ),

            // ── Wardrobe Snapshot (100% Real, Clickable Categories) ──────────
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
              sliver: SliverToBoxAdapter(
                child: Obx(() => WardrobeSnapshotWidget(
                      tops: homeCtrl.tops,
                      bottoms: homeCtrl.bottoms,
                      outerwear: homeCtrl.outerwear,
                      hijab: homeCtrl.hijab,
                      shoes: homeCtrl.shoes,
                      accessories: homeCtrl.accessories,
                      savedLooks: homeCtrl.savedLooks,
                    )),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
