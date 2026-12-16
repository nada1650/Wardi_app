import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../controllers/home_controller.dart';
import '../../../controllers/outfits_controller.dart';
import '../../../controllers/wardrobe_controller.dart';
import 'ai_stylist_sheet.dart';

class CalendarViewWidget extends StatefulWidget {
  const CalendarViewWidget({super.key});

  @override
  State<CalendarViewWidget> createState() => _CalendarViewWidgetState();
}

class _CalendarViewWidgetState extends State<CalendarViewWidget> {
  late DateTime _selectedDay;
  late DateTime _baseMonth;

  @override
  void initState() {
    super.initState();
    _selectedDay = DateTime.now();
    _baseMonth = DateTime(_selectedDay.year, _selectedDay.month, 1);
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Get.locale?.languageCode == 'ar';
    final outfitsCtrl = Get.isRegistered<OutfitsController>()
        ? Get.find<OutfitsController>()
        : Get.put(OutfitsController());
    final wardrobeCtrl = Get.isRegistered<WardrobeController>()
        ? Get.find<WardrobeController>()
        : Get.put(WardrobeController());
    final homeCtrl = Get.isRegistered<HomeController>()
        ? Get.find<HomeController>()
        : Get.put(HomeController());

    return Obx(() {
      final currentPlan = outfitsCtrl.getPlanForDate(_selectedDay);
      final assignedOutfit = currentPlan != null ? outfitsCtrl.getOutfitById(currentPlan.outfitId) : null;

      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        physics: const BouncingScrollPhysics(),
        children: [
          // ── Month Header & Quick Today Button ──────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left_rounded, color: AppColors.brown),
                    onPressed: () {
                      setState(() {
                        _baseMonth = DateTime(_baseMonth.year, _baseMonth.month - 1, 1);
                      });
                    },
                  ),
                  Text(
                    _formatMonthYear(_baseMonth, isArabic),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.darkText),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right_rounded, color: AppColors.brown),
                    onPressed: () {
                      setState(() {
                        _baseMonth = DateTime(_baseMonth.year, _baseMonth.month + 1, 1);
                      });
                    },
                  ),
                ],
              ),
              GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedDay = DateTime.now();
                    _baseMonth = DateTime(_selectedDay.year, _selectedDay.month, 1);
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    isArabic ? 'اليوم' : 'Today',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // ── Horizontal Days Strip ──────────────────────────────────────────
          SizedBox(
            height: 80,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _daysInMonth(_baseMonth),
              itemBuilder: (context, i) {
                final dayDate = DateTime(_baseMonth.year, _baseMonth.month, i + 1);
                final isSelected = _isSameDay(dayDate, _selectedDay);
                final isToday = _isSameDay(dayDate, DateTime.now());
                final hasPlan = outfitsCtrl.getPlanForDate(dayDate) != null;

                return GestureDetector(
                  onTap: () => setState(() => _selectedDay = dayDate),
                  child: Container(
                    width: 52,
                    margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary
                          : isToday
                              ? AppColors.secondary.withValues(alpha: 0.8)
                              : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primary
                            : isToday
                                ? AppColors.primary.withValues(alpha: 0.5)
                                : AppColors.border,
                        width: isSelected || isToday ? 1.5 : 1,
                      ),
                      boxShadow: isSelected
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
                          _weekdayName(dayDate, isArabic),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: isSelected ? Colors.white70 : AppColors.brown.withValues(alpha: 0.7),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${dayDate.day}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: isSelected ? Colors.white : AppColors.darkText,
                          ),
                        ),
                        const SizedBox(height: 4),
                        // Indicator dot
                        Container(
                          width: 5,
                          height: 5,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: hasPlan
                                ? (isSelected ? Colors.white : AppColors.primary)
                                : Colors.transparent,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),

          // ── Selected Date Title & Weather Line ─────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  _formatFullDate(_selectedDay, isArabic),
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.darkText),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (_isSameDay(_selectedDay, DateTime.now())) ...[
                const SizedBox(width: 8),
                Text(
                  homeCtrl.weatherLine,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary),
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),

          // ── Assigned Outfit or Empty State for this Day ───────────────────
          if (assignedOutfit != null && currentPlan != null) ...[
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.border),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.darkText.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          assignedOutfit.name,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.darkText),
                        ),
                      ),
                      // Worn Status Chip
                      GestureDetector(
                        onTap: () => outfitsCtrl.toggleWornForDate(_selectedDay),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: currentPlan.isWorn
                                ? const Color(0xFFE8F5E9)
                                : AppColors.secondary.withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: currentPlan.isWorn ? Colors.green : AppColors.border,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                currentPlan.isWorn ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
                                size: 14,
                                color: currentPlan.isWorn ? Colors.green : AppColors.brown,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                currentPlan.isWorn
                                    ? (isArabic ? 'لبسته ✅' : 'Worn ✅')
                                    : (isArabic ? 'لم أرتده بعد' : 'Not worn yet'),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: currentPlan.isWorn ? Colors.green : AppColors.brown,
                                ),
                              ),
                            ],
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
                    children: assignedOutfit.itemIds.map((id) {
                      final item = wardrobeCtrl.items.firstWhereOrNull((i) => i.id == id);
                      if (item == null) return const SizedBox.shrink();
                      return Container(
                        width: 70,
                        height: 70,
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.secondary.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Expanded(
                              child: (item.imagePath != null && File(item.imagePath!).existsSync())
                                  ? Image.file(File(item.imagePath!), fit: BoxFit.contain)
                                  : Text(item.category.emoji, style: const TextStyle(fontSize: 24)),
                            ),
                            Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 8)),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),

                  // Note if any
                  if (currentPlan.note.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          const Icon(Icons.sticky_note_2_outlined, size: 14, color: AppColors.primary),
                          const SizedBox(width: 6),
                          Text(currentPlan.note, style: const TextStyle(fontSize: 12, color: AppColors.brown)),
                        ],
                      ),
                    ),

                  // Action Buttons (Change / Remove)
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: () => _showPickOutfitSheet(context, outfitsCtrl, isArabic),
                          child: Text(
                            isArabic ? 'تغيير الطقم' : 'Change Outfit',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      TextButton(
                        onPressed: () => outfitsCtrl.removeOutfitFromDate(_selectedDay),
                        child: Text(
                          isArabic ? 'إزالة' : 'Remove',
                          style: const TextStyle(color: Colors.redAccent, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ] else ...[
            // Empty State for Day
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  const Text('🗓️', style: TextStyle(fontSize: 48)),
                  const SizedBox(height: 12),
                  Text(
                    isArabic ? 'لم تحدد طقماً لهذا اليوم بعد!' : 'No outfit planned for this day yet!',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.darkText),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isArabic ? 'وفر وقت الصباح ونسق إطلالتك مسبقاً' : 'Save morning time and plan ahead',
                    style: TextStyle(fontSize: 12, color: AppColors.darkText.withValues(alpha: 0.5)),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          onPressed: () => _showPickOutfitSheet(context, outfitsCtrl, isArabic),
                          icon: const Icon(Icons.style_rounded, size: 16),
                          label: Text(
                            isArabic ? 'اختر طقماً جاهزاً' : 'Pick Saved Look',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          onPressed: () => showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (_) => const AiStylistSheet(),
                          ),
                          icon: const Icon(Icons.auto_awesome, color: Colors.white, size: 16),
                          label: Text(
                            isArabic ? 'نسق لي بالـ AI ✨' : 'AI Stylist ✨',
                            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      );
    });
  }

  void _showPickOutfitSheet(BuildContext ctx, OutfitsController outfitsCtrl, bool isArabic) {
    showModalBottomSheet(
      context: ctx,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) {
        if (outfitsCtrl.outfits.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('👗', style: TextStyle(fontSize: 48)),
                const SizedBox(height: 12),
                Text(
                  isArabic ? 'لا توجد أطقم محفوظة بعد!' : 'No saved outfits yet!',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  isArabic ? 'أنشئ طقماً جديداً من تبويب الأطقم أولاً' : 'Create an outfit first',
                  style: TextStyle(color: AppColors.darkText.withValues(alpha: 0.5), fontSize: 12),
                ),
              ],
            ),
          );
        }
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isArabic ? 'اختر طقماً لهذا اليوم:' : 'Assign outfit to this day:',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 250,
                child: ListView.builder(
                  itemCount: outfitsCtrl.outfits.length,
                  itemBuilder: (_, i) {
                    final o = outfitsCtrl.outfits[i];
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      leading: const CircleAvatar(
                        backgroundColor: AppColors.primary,
                        child: Text('✨', style: TextStyle(fontSize: 16)),
                      ),
                      title: Text(o.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      subtitle: Text('${o.itemIds.length} ${isArabic ? 'قطع' : 'items'} • ${o.occasion}'),
                      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                      onTap: () {
                        outfitsCtrl.assignOutfitToDate(_selectedDay, o.id);
                        Get.back();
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

  int _daysInMonth(DateTime date) {
    final nextMonth = DateTime(date.year, date.month + 1, 1);
    final lastDay = nextMonth.subtract(const Duration(days: 1));
    return lastDay.day;
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _formatMonthYear(DateTime dt, bool isArabic) {
    const arabicMonths = [
      'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
      'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'
    ];
    const englishMonths = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    final m = isArabic ? arabicMonths[dt.month - 1] : englishMonths[dt.month - 1];
    return '$m ${dt.year}';
  }

  String _weekdayName(DateTime dt, bool isArabic) {
    const arabicDays = ['إثنين', 'ثلاثاء', 'أربعاء', 'خميس', 'جمعة', 'سبت', 'أحد'];
    const englishDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return isArabic ? arabicDays[dt.weekday - 1] : englishDays[dt.weekday - 1];
  }

  String _formatFullDate(DateTime dt, bool isArabic) {
    if (_isSameDay(dt, DateTime.now())) {
      return isArabic ? 'اليوم، ${_weekdayName(dt, true)} ${dt.day} ${_formatMonthYear(dt, true)}' : 'Today, ${dt.day} ${_formatMonthYear(dt, false)}';
    }
    return isArabic ? '${_weekdayName(dt, true)}، ${dt.day} ${_formatMonthYear(dt, true)}' : '${_weekdayName(dt, false)}, ${dt.day} ${_formatMonthYear(dt, false)}';
  }
}
