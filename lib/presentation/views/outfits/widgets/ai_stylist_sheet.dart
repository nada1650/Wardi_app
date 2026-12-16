import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../controllers/home_controller.dart';
import '../../../controllers/outfits_controller.dart';
import '../../../controllers/wardrobe_controller.dart';

class AiStylistSheet extends StatefulWidget {
  final String? initialFixedItemId;

  const AiStylistSheet({super.key, this.initialFixedItemId});

  @override
  State<AiStylistSheet> createState() => _AiStylistSheetState();
}

class _AiStylistSheetState extends State<AiStylistSheet> {
  String _selectedOccasion = 'casual';
  String _selectedSeason = 'winter';
  bool _includeHijab = true;
  String? _selectedPieceId;

  OutfitModel? _generatedPreview;
  bool _isGenerating = false;

  @override
  void initState() {
    super.initState();
    _selectedPieceId = widget.initialFixedItemId;
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Get.locale?.languageCode == 'ar';
    final wardrobeCtrl = Get.isRegistered<WardrobeController>()
        ? Get.find<WardrobeController>()
        : Get.put(WardrobeController());
    final outfitsCtrl = Get.isRegistered<OutfitsController>()
        ? Get.find<OutfitsController>()
        : Get.put(OutfitsController());

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar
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

            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Text('✨', style: TextStyle(fontSize: 22)),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isArabic ? 'منسق الأزياء الذكي (AI Stylist)' : 'AI Personal Stylist',
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.darkText),
                    ),
                    Text(
                      isArabic ? 'ينشئ لك أطقماً متناسقة من دولابك الحقيقي' : 'Curates harmonic looks from your closet',
                      style: TextStyle(fontSize: 12, color: AppColors.darkText.withValues(alpha: 0.5)),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),

            if (_generatedPreview == null) ...[
              // Question 1: Occasion
              Text(
                isArabic ? '1. ما هي المناسبة؟' : '1. What is the occasion?',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.brown),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _choiceChip('casual', isArabic ? 'كاجوال ☕' : 'Casual ☕', _selectedOccasion == 'casual', (v) => setState(() => _selectedOccasion = v)),
                  _choiceChip('work', isArabic ? 'عمل ودوام 💼' : 'Work 💼', _selectedOccasion == 'work', (v) => setState(() => _selectedOccasion = v)),
                  _choiceChip('formal', isArabic ? 'رسمي وسهرة 🌟' : 'Formal 🌟', _selectedOccasion == 'formal', (v) => setState(() => _selectedOccasion = v)),
                  _choiceChip('university', isArabic ? 'جامعة 🎓' : 'University 🎓', _selectedOccasion == 'university', (v) => setState(() => _selectedOccasion = v)),
                ],
              ),
              const SizedBox(height: 16),

              // Question 2: Season / Weather
              Text(
                isArabic ? '2. ما هو الموسم أو الطقس؟' : '2. What is the season?',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.brown),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _choiceChip('winter', isArabic ? 'شتاء دافئ ❄️' : 'Winter ❄️', _selectedSeason == 'winter', (v) => setState(() => _selectedSeason = v)),
                  _choiceChip('summer', isArabic ? 'صيف خفيف ☀️' : 'Summer ☀️', _selectedSeason == 'summer', (v) => setState(() => _selectedSeason = v)),
                  _choiceChip('autumn', isArabic ? 'خريف 🍂' : 'Autumn 🍂', _selectedSeason == 'autumn', (v) => setState(() => _selectedSeason = v)),
                  _choiceChip('spring', isArabic ? 'ربيع 🌸' : 'Spring 🌸', _selectedSeason == 'spring', (v) => setState(() => _selectedSeason = v)),
                ],
              ),
              const SizedBox(height: 16),

              // Question 3: Hijab / Scarf toggle
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Text('🧕', style: TextStyle(fontSize: 18)),
                      const SizedBox(width: 8),
                      Text(
                        isArabic ? 'تنسيق طرحة / حجاب متناسق؟' : 'Include matching Hijab / Scarf?',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.darkText),
                      ),
                    ],
                  ),
                  Switch.adaptive(
                    value: _includeHijab,
                    activeTrackColor: AppColors.primary,
                    onChanged: (v) => setState(() => _includeHijab = v),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Question 4: Base Piece from Closet (Optional)
              if (wardrobeCtrl.items.isNotEmpty) ...[
                Text(
                  isArabic ? 'هل تريد تثبيت قطعة معينة يبدأ منها التنسيق؟ (اختياري)' : 'Start with a specific piece? (Optional)',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.brown),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 70,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: wardrobeCtrl.items.length + 1,
                    itemBuilder: (context, idx) {
                      if (idx == 0) {
                        final isNone = _selectedPieceId == null;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedPieceId = null),
                          child: Container(
                            width: 60,
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              color: isNone ? AppColors.primary.withValues(alpha: 0.15) : Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: isNone ? AppColors.primary : AppColors.border, width: 1.5),
                            ),
                            child: Center(
                              child: Text(
                                isArabic ? 'تنسيق حر' : 'Any',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: isNone ? AppColors.primary : AppColors.brown,
                                ),
                              ),
                            ),
                          ),
                        );
                      }
                      final item = wardrobeCtrl.items[idx - 1];
                      final isSelected = _selectedPieceId == item.id;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedPieceId = isSelected ? null : item.id),
                        child: Container(
                          width: 60,
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.primary.withValues(alpha: 0.15) : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: isSelected ? AppColors.primary : AppColors.border, width: 1.5),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (item.imagePath != null && File(item.imagePath!).existsSync())
                                Expanded(child: Image.file(File(item.imagePath!), fit: BoxFit.contain))
                              else
                                Text(item.category.emoji, style: const TextStyle(fontSize: 22)),
                              Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 9)),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // Generating Loading Indicator
              if (_isGenerating) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(
                        width: 36,
                        height: 36,
                        child: CircularProgressIndicator(strokeWidth: 3, color: AppColors.primary),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        isArabic
                            ? 'جاري استشارة منسق الأزياء الذكي (Gemini AI)... ✨'
                            : 'Consulting Gemini AI Fashion Stylist... ✨',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.brown),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isArabic
                            ? 'تحليل تناغم الألوان وموازنة الإطلالة من دولابك'
                            : 'Balancing silhouettes and color harmony from your closet',
                        style: TextStyle(fontSize: 11, color: AppColors.darkText.withValues(alpha: 0.6)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Generate Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: _isGenerating
                      ? null
                      : () async {
                          if (wardrobeCtrl.items.isEmpty) {
                            Get.snackbar(
                              isArabic ? 'الدولاب فارغ' : 'Closet is empty',
                              isArabic
                                  ? 'أضف بعض قطع الملابس في دولابك أولاً لكي ينسقها لك الذكاء الاصطناعي!'
                                  : 'Add some clothes first!',
                              backgroundColor: AppColors.cardBackground,
                              colorText: AppColors.darkText,
                            );
                            return;
                          }
                          setState(() => _isGenerating = true);
                          final homeCtrl = Get.isRegistered<HomeController>() ? Get.find<HomeController>() : null;
                          final weatherStr = homeCtrl?.weather.value != null
                              ? '${homeCtrl!.weather.value!.description}, ${homeCtrl.weather.value!.temperature}°C'
                              : null;

                          final generated = await outfitsCtrl.generateAiOutfitAsync(
                            occasion: _selectedOccasion,
                            season: _selectedSeason,
                            fixedItemId: _selectedPieceId,
                            includeHijab: _includeHijab,
                            weatherContext: weatherStr,
                          );

                          setState(() {
                            _generatedPreview = generated;
                            _isGenerating = false;
                          });
                        },
                  icon: const Icon(Icons.auto_awesome, color: Colors.white, size: 18),
                  label: Text(
                    isArabic ? 'ابتكر لي طقماً بالذكاء الاصطناعي ✨' : 'Generate Outfit with AI ✨',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ),
              ),
            ] else ...[
              // ── Preview of Generated Outfit ──────────────────────────────
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header: Outfit Name & Match Score Badge
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _generatedPreview!.name,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.darkText),
                          ),
                        ),
                        if (_generatedPreview!.matchScore != null)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withValues(alpha: 0.25),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.auto_awesome, color: Colors.white, size: 12),
                                const SizedBox(width: 4),
                                Text(
                                  '${_generatedPreview!.matchScore}% ${isArabic ? 'تناغم' : 'Match'}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),

                    // Tags
                    if (_generatedPreview!.tags.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: _generatedPreview!.tags.map((tag) => Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '#$tag',
                            style: const TextStyle(fontSize: 10, color: AppColors.primary, fontWeight: FontWeight.w600),
                          ),
                        )).toList(),
                      ),
                    ],

                    const SizedBox(height: 14),

                    // Item Collage
                    Center(
                      child: Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        alignment: WrapAlignment.center,
                        children: _generatedPreview!.itemIds.map((id) {
                          final item = wardrobeCtrl.items.firstWhereOrNull((i) => i.id == id);
                          if (item == null) return const SizedBox.shrink();
                          return Container(
                            width: 80,
                            height: 80,
                            padding: const EdgeInsets.all(6),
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
                                      : Text(item.category.emoji, style: const TextStyle(fontSize: 28)),
                                ),
                                Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 9)),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                    // Stylist Advice Box
                    if (_generatedPreview!.stylistAdvice != null && _generatedPreview!.stylistAdvice!.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.05),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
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
                                    isArabic ? 'نصيحة الستايلست وتنسيق الإطلالة:' : 'Stylist Fashion Advice:',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.brown,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _generatedPreview!.stylistAdvice!,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      height: 1.45,
                                      color: AppColors.darkText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: _isGenerating
                          ? null
                          : () async {
                              setState(() => _isGenerating = true);
                              final homeCtrl = Get.isRegistered<HomeController>() ? Get.find<HomeController>() : null;
                              final weatherStr = homeCtrl?.weather.value != null
                                  ? '${homeCtrl!.weather.value!.description}, ${homeCtrl.weather.value!.temperature}°C'
                                  : null;

                              final generated = await outfitsCtrl.generateAiOutfitAsync(
                                occasion: _selectedOccasion,
                                season: _selectedSeason,
                                fixedItemId: _selectedPieceId,
                                includeHijab: _includeHijab,
                                weatherContext: weatherStr,
                              );

                              setState(() {
                                _generatedPreview = generated;
                                _isGenerating = false;
                              });
                            },
                      icon: const Icon(Icons.refresh_rounded, size: 16),
                      label: Text(isArabic ? 'اقتراح آخر 🔄' : 'Shuffle 🔄'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: () {
                        outfitsCtrl.createOutfit(
                          name: _generatedPreview!.name,
                          occasion: _generatedPreview!.occasion,
                          season: _generatedPreview!.season,
                          itemIds: _generatedPreview!.itemIds,
                          createdWithAi: true,
                          stylistAdvice: _generatedPreview!.stylistAdvice,
                          matchScore: _generatedPreview!.matchScore,
                          tags: _generatedPreview!.tags,
                        );
                        Get.back();
                        Get.snackbar(
                          isArabic ? 'تم حفظ الطقم ✨' : 'Outfit Saved ✨',
                          isArabic ? 'تمت إضافة الطقم إلى قائمة أطقمك الجاهزة' : 'Added to your saved outfits',
                          backgroundColor: AppColors.cardBackground,
                          colorText: AppColors.darkText,
                        );
                      },
                      icon: const Icon(Icons.check_rounded, color: Colors.white, size: 18),
                      label: Text(
                        isArabic ? 'حفظ الطقم في دولابي' : 'Save Look to Closet',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _choiceChip(String value, String label, bool isSelected, Function(String) onSelect) {
    return GestureDetector(
      onTap: () => onSelect(value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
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
}
