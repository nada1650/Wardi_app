import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/notification_service.dart';
import '../../controllers/outfits_controller.dart';
import '../../controllers/wardrobe_controller.dart';
import 'widgets/ai_stylist_sheet.dart';
import 'widgets/calendar_view_widget.dart';
import 'widgets/custom_outfit_builder_sheet.dart';
import 'widgets/outfit_card_widget.dart';

class OutfitsView extends StatelessWidget {
  const OutfitsView({super.key});

  @override
  Widget build(BuildContext context) {
    // Ensure controller is registered
    Get.isRegistered<OutfitsController>()
        ? Get.find<OutfitsController>()
        : Get.put(OutfitsController());

    final isArabic = Get.locale?.languageCode == 'ar';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // ── Top Title & Action Buttons ──────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isArabic ? 'الأطقم والإطلالات' : 'Outfits & Looks',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.darkText,
                        ),
                      ),
                      Text(
                        isArabic ? 'تنسيق وتقويم ملابسك اليومية' : 'Style & plan your daily looks',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.darkText.withValues(alpha: 0.5),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      // AI Stylist Button
                      GestureDetector(
                        onTap: () => showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (_) => const AiStylistSheet(),
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.primary, width: 1.2),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('✨', style: TextStyle(fontSize: 13)),
                              SizedBox(width: 4),
                              Text(
                                'AI Stylist',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Build Custom Outfit Button
                      GestureDetector(
                        onTap: () => showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (_) => const CustomOutfitBuilderSheet(),
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(7),
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.add_rounded, color: Colors.white, size: 20),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // ── Main Tabs: Outfits | Calendar ───────────────────────────────
            Expanded(child: _OutfitsTabBar()),
          ],
        ),
      ),
    );
  }
}

class _OutfitsTabBar extends StatefulWidget {
  @override
  State<_OutfitsTabBar> createState() => _OutfitsTabBarState();
}

class _OutfitsTabBarState extends State<_OutfitsTabBar> with SingleTickerProviderStateMixin {
  late TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Get.locale?.languageCode == 'ar';
    final outfitsCtrl = Get.find<OutfitsController>();

    return Column(
      children: [
        // Tab Bar Pills
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: AppColors.secondary.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(14),
          ),
          child: TabBar(
            controller: _tab,
            indicator: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(12),
            ),
            indicatorSize: TabBarIndicatorSize.tab,
            labelColor: AppColors.white,
            unselectedLabelColor: AppColors.brown,
            labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            dividerColor: Colors.transparent,
            tabs: [
              Tab(text: isArabic ? '👗 الأطقم الجاهزة' : '👗 Saved Outfits'),
              Tab(text: isArabic ? '📅 تقويم الإطلالات' : '📅 Look Calendar'),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Tab Views
        Expanded(
          child: TabBarView(
            controller: _tab,
            children: [
              // ── Tab 1: Saved Outfits List ────────────────────────────────
              _SavedOutfitsList(outfitsCtrl: outfitsCtrl, isArabic: isArabic),

              // ── Tab 2: Calendar View ─────────────────────────────────────
              const CalendarViewWidget(),
            ],
          ),
        ),
      ],
    );
  }
}

class _SavedOutfitsList extends StatelessWidget {
  final OutfitsController outfitsCtrl;
  final bool isArabic;

  const _SavedOutfitsList({
    required this.outfitsCtrl,
    required this.isArabic,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Occasion Filter Chips
        SizedBox(
          height: 38,
          child: Obx(() {
            final current = outfitsCtrl.selectedOccasionFilter.value;
            return ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                _filterChip('all', isArabic ? 'الكل' : 'All', current == 'all'),
                const SizedBox(width: 6),
                _filterChip('casual', isArabic ? 'كاجوال ☕' : 'Casual', current == 'casual'),
                const SizedBox(width: 6),
                _filterChip('work', isArabic ? 'عمل 💼' : 'Work', current == 'work'),
                const SizedBox(width: 6),
                _filterChip('formal', isArabic ? 'رسمي وسهرة 🌟' : 'Formal', current == 'formal'),
                const SizedBox(width: 6),
                _filterChip('university', isArabic ? 'جامعة 🎓' : 'University', current == 'university'),
              ],
            );
          }),
        ),
        const SizedBox(height: 10),

        // Outfits Grid / Empty State
        Expanded(
          child: Obx(() {
            final list = outfitsCtrl.filteredOutfits;

            if (list.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('👗', style: TextStyle(fontSize: 54)),
                      const SizedBox(height: 14),
                      Text(
                        isArabic ? 'لا توجد أطقم منسقة بعد!' : 'No outfits created yet!',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.darkText),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        isArabic
                            ? 'ابتكر طقماً جديداً بنفسك أو دع الذكاء الاصطناعي ينسق لك من دولابك!'
                            : 'Build your look or let AI Stylist coordinate one from your closet!',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, color: AppColors.darkText.withValues(alpha: 0.5)),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                minimumSize: const Size(0, 44),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              ),
                              onPressed: () => showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                backgroundColor: Colors.transparent,
                                builder: (_) => const AiStylistSheet(),
                              ),
                              icon: const Icon(Icons.auto_awesome, color: Colors.white, size: 16),
                              label: Text(
                                isArabic ? 'تنسيق بالـ AI' : 'AI Stylist',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(0, 44),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              ),
                              onPressed: () => showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                backgroundColor: Colors.transparent,
                                builder: (_) => const CustomOutfitBuilderSheet(),
                              ),
                              icon: const Icon(Icons.tune_rounded, size: 16),
                              label: Text(
                                isArabic ? 'تنسيق يدوي' : 'Manual',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }

            return GridView.builder(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
              physics: const BouncingScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.65,
                crossAxisSpacing: 12,
                mainAxisSpacing: 14,
              ),
              itemCount: list.length,
              itemBuilder: (context, i) {
                final outfit = list[i];
                return OutfitCardWidget(
                  outfit: outfit,
                  onTap: () => _showOutfitDetailsSheet(context, outfit),
                  onSchedule: () => _showScheduleDialog(context, outfit),
                  onEdit: () => _openEditOutfit(context, outfit),
                  onDelete: () => _confirmDelete(context, outfit),
                );
              },
            );
          }),
        ),
      ],
    );
  }

  Widget _filterChip(String key, String label, bool isSelected) {
    return GestureDetector(
      onTap: () => outfitsCtrl.selectedOccasionFilter.value = key,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? AppColors.primary : AppColors.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? Colors.white : AppColors.brown,
          ),
        ),
      ),
    );
  }

  String _formatTime(TimeOfDay time, bool isArabic) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am
        ? (isArabic ? 'ص' : 'AM')
        : (isArabic ? 'م' : 'PM');
    return '$hour:$minute $period';
  }

  void _showScheduleDialog(BuildContext context, OutfitModel outfit) async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now.subtract(const Duration(days: 30)),
      lastDate: now.add(const Duration(days: 90)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );

    if (pickedDate == null || !context.mounted) return;

    TimeOfDay selectedTime = await NotificationService.getReminderTime();
    bool enableReminder = true;

    if (!context.mounted) return;

    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            decoration: const BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  isArabic ? 'جدولة وتنبيه الإطلالة ⏰' : 'Schedule & Outfit Alert ⏰',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.darkText),
                ),
                const SizedBox(height: 4),
                Text(
                  '${outfit.name} — ${pickedDate.day}/${pickedDate.month}/${pickedDate.year}',
                  style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.notifications_active_outlined, color: AppColors.brown, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                isArabic ? 'تنبيهي على الهاتف في هذا اليوم' : 'Alert me on this day',
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.darkText),
                              ),
                            ],
                          ),
                          Switch.adaptive(
                            value: enableReminder,
                            activeTrackColor: AppColors.primary,
                            onChanged: (v) => setSheetState(() => enableReminder = v),
                          ),
                        ],
                      ),
                      if (enableReminder) ...[
                        const Divider(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              isArabic ? 'الساعة كم بالضبط؟' : 'Exact alert time:',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.brown),
                            ),
                            GestureDetector(
                              onTap: () async {
                                final t = await showTimePicker(
                                  context: ctx,
                                  initialTime: selectedTime,
                                );
                                if (t != null) {
                                  setSheetState(() => selectedTime = t);
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppColors.secondary,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.access_time_rounded, size: 14, color: AppColors.primary),
                                    const SizedBox(width: 4),
                                    Text(
                                      _formatTime(selectedTime, isArabic),
                                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.brown),
                                    ),
                                    const SizedBox(width: 4),
                                    const Icon(Icons.edit_outlined, size: 12, color: AppColors.brown),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () {
                      Navigator.pop(ctx);
                      outfitsCtrl.assignOutfitToDate(pickedDate, outfit.id);
                      if (enableReminder) {
                        NotificationService.scheduleOutfitReminderOnDate(
                          id: '${outfit.id}_${pickedDate.millisecondsSinceEpoch}'.hashCode,
                          date: pickedDate,
                          time: selectedTime,
                          outfitName: outfit.name,
                          isArabic: isArabic,
                        );
                      }
                      Get.snackbar(
                        isArabic ? 'تمت الجدولة بنجاح 📅' : 'Scheduled Successfully 📅',
                        enableReminder
                            ? (isArabic
                                ? 'تم ضبط منبه الإطلالة في تمام الساعة ${_formatTime(selectedTime, isArabic)}'
                                : 'Alert set for ${_formatTime(selectedTime, isArabic)}')
                            : '${outfit.name} — ${pickedDate.day}/${pickedDate.month}/${pickedDate.year}',
                        backgroundColor: AppColors.cardBackground,
                        colorText: AppColors.darkText,
                      );
                    },
                    child: Text(
                      isArabic ? 'تأكيد الجدولة والتنبيه' : 'Confirm Schedule & Alert',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _openEditOutfit(BuildContext context, OutfitModel outfit) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CustomOutfitBuilderSheet(existingOutfit: outfit),
    );
  }

  void _confirmDelete(BuildContext context, OutfitModel outfit) {
    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.background,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(isArabic ? 'حذف الطقم؟' : 'Delete Outfit?'),
        content: Text(
          isArabic ? 'هل تريد حذف "${outfit.name}" نهائياً من أطقمك؟' : 'Delete "${outfit.name}"?',
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text(isArabic ? 'إلغاء' : 'Cancel')),
          TextButton(
            onPressed: () {
              outfitsCtrl.deleteOutfit(outfit.id);
              Get.back();
            },
            child: Text(isArabic ? 'حذف' : 'Delete', style: const TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  void _showOutfitDetailsSheet(BuildContext context, OutfitModel outfit) {
    final wardrobeCtrl = Get.isRegistered<WardrobeController>()
        ? Get.find<WardrobeController>()
        : Get.put(WardrobeController());

    final items = outfit.itemIds
        .map((id) => wardrobeCtrl.items.firstWhereOrNull((i) => i.id == id))
        .whereType<ClothingItem>()
        .toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
        decoration: const BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: 16),

              // Title & AI / Match Score
              Row(
                children: [
                  Expanded(
                    child: Text(
                      outfit.name,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.darkText),
                    ),
                  ),
                  if (outfit.matchScore != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.auto_awesome, color: Colors.white, size: 12),
                          const SizedBox(width: 4),
                          Text(
                            '${outfit.matchScore}% ${isArabic ? 'تناغم' : 'Match'}',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),

              // Badges
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  if (outfit.createdWithAi)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text('✨ AI Stylist', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary)),
                    ),
                  ...outfit.tags.map((t) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.secondary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text('#$t', style: const TextStyle(fontSize: 10, color: AppColors.brown, fontWeight: FontWeight.w600)),
                  )),
                ],
              ),
              const SizedBox(height: 16),

              // Stylist Advice Box if present
              if (outfit.stylistAdvice != null && outfit.stylistAdvice!.isNotEmpty) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.tips_and_updates_rounded, color: AppColors.primary, size: 18),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isArabic ? 'نصيحة منسق الأزياء (Gemini AI):' : 'Gemini AI Stylist Advice:',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.brown),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              outfit.stylistAdvice!,
                              style: const TextStyle(fontSize: 12, height: 1.45, color: AppColors.darkText),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Included Pieces
              Text(
                isArabic ? 'قطع الطقم (${items.length}):' : 'Outfit Pieces (${items.length}):',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.brown),
              ),
              const SizedBox(height: 8),

              SizedBox(
                height: 100,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: items.length,
                  separatorBuilder: (context, index) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return Container(
                      width: 85,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: (item.imagePath != null && File(item.imagePath!).existsSync())
                                ? Image.file(File(item.imagePath!), fit: BoxFit.contain)
                                : Text(item.category.emoji, style: const TextStyle(fontSize: 32)),
                          ),
                          const SizedBox(height: 4),
                          Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        _showScheduleDialog(context, outfit);
                      },
                      icon: const Icon(Icons.calendar_month_rounded, size: 16),
                      label: Text(isArabic ? 'جدولة' : 'Schedule'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        _openEditOutfit(context, outfit);
                      },
                      icon: const Icon(Icons.edit_rounded, color: Colors.white, size: 16),
                      label: Text(isArabic ? 'تعديل الطقم' : 'Edit Look', style: const TextStyle(color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
