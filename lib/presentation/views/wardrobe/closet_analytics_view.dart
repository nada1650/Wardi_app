import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../controllers/outfits_controller.dart';
import '../../controllers/wardrobe_controller.dart';
import '../outfits/widgets/ai_stylist_sheet.dart';

class ClosetAnalyticsView extends StatelessWidget {
  const ClosetAnalyticsView({super.key});

  @override
  Widget build(BuildContext context) {
    final wardrobeCtrl = Get.isRegistered<WardrobeController>()
        ? Get.find<WardrobeController>()
        : Get.put(WardrobeController());
    final outfitsCtrl = Get.isRegistered<OutfitsController>()
        ? Get.find<OutfitsController>()
        : Get.put(OutfitsController());

    final isArabic = Get.locale?.languageCode == 'ar';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.brown),
          onPressed: () => Get.back(),
        ),
        title: Text(
          isArabic ? 'تحليلات دولابك الذكية' : 'Closet Analytics',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.darkText,
          ),
        ),
      ),
      body: Obx(() {
        final items = wardrobeCtrl.items;
        final outfits = outfitsCtrl.outfits;
        final plans = outfitsCtrl.calendarPlans.values;

        if (items.isEmpty) {
          return _buildEmptyState(isArabic);
        }

        // ── Metrics Calculation ──────────────────────────────────────────────
        final totalItems = items.length;
        final totalOutfits = outfits.length;

        // Calculate wear counts per item
        final Map<String, int> itemWearCounts = {};
        for (final item in items) {
          itemWearCounts[item.id] = 0;
        }

        for (final plan in plans) {
          if (plan.isWorn) {
            final outfit = outfitsCtrl.getOutfitById(plan.outfitId);
            if (outfit != null) {
              for (final itemId in outfit.itemIds) {
                if (itemWearCounts.containsKey(itemId)) {
                  itemWearCounts[itemId] = (itemWearCounts[itemId] ?? 0) + 1;
                }
              }
            }
          }
        }

        final wornItemsCount = itemWearCounts.values.where((c) => c > 0).length;
        final unwornItemsCount = totalItems - wornItemsCount;
        final wearRate = totalItems > 0 ? (wornItemsCount / totalItems * 100).round() : 0;

        // Category breakdown
        final Map<ClothingCategory, int> categoryCounts = {};
        for (final cat in ClothingCategory.values) {
          categoryCounts[cat] = 0;
        }
        for (final item in items) {
          categoryCounts[item.category] = (categoryCounts[item.category] ?? 0) + 1;
        }

        // Color breakdown
        final Map<String, int> colorCounts = {};
        for (final item in items) {
          final color = item.colorTag.trim().isEmpty
              ? (isArabic ? 'متنوع' : 'Multi')
              : item.colorTag.trim();
          colorCounts[color] = (colorCounts[color] ?? 0) + 1;
        }

        // Most worn items
        final sortedByWear = [...items]..sort((a, b) =>
            (itemWearCounts[b.id] ?? 0).compareTo(itemWearCounts[a.id] ?? 0));
        final mostWornItems = sortedByWear
            .where((item) => (itemWearCounts[item.id] ?? 0) > 0)
            .take(5)
            .toList();

        // Never worn items
        final neverWornItems = items
            .where((item) => (itemWearCounts[item.id] ?? 0) == 0)
            .toList();

        // Versatility / Closet Health Score
        final healthScore = _calculateClosetScore(
          totalItems: totalItems,
          totalOutfits: totalOutfits,
          categoriesCount: categoryCounts.values.where((c) => c > 0).length,
          wearRate: wearRate,
        );

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── 1. Closet Health Score Card ───────────────────────────────
              _buildHealthScoreCard(healthScore, isArabic),
              const SizedBox(height: 20),

              // ── 2. Top Metric Tiles ───────────────────────────────────────
              _buildMetricTiles(
                totalItems: totalItems,
                totalOutfits: totalOutfits,
                wearRate: wearRate,
                unwornCount: unwornItemsCount,
                isArabic: isArabic,
              ),
              const SizedBox(height: 24),

              // ── 3. Category Breakdown ─────────────────────────────────────
              _buildSectionTitle(isArabic ? 'توزيع أقسام الدولاب' : 'Closet Category Breakdown'),
              const SizedBox(height: 12),
              _buildCategoryBreakdown(categoryCounts, totalItems, isArabic),
              const SizedBox(height: 24),

              // ── 4. Dominant Colors Palette ────────────────────────────────
              _buildSectionTitle(isArabic ? 'لوحة ألوان دولابك المفضلة' : 'Wardrobe Color Palette'),
              const SizedBox(height: 12),
              _buildColorPalette(colorCounts, totalItems, isArabic),
              const SizedBox(height: 24),

              // ── 5. Most Worn Clothes ──────────────────────────────────────
              if (mostWornItems.isNotEmpty) ...[
                _buildSectionTitle(isArabic ? 'القطع الأكثر ارتداءً 🌟' : 'Most Worn Pieces 🌟'),
                const SizedBox(height: 12),
                _buildWearItemsList(mostWornItems, itemWearCounts, isArabic, isMostWorn: true),
                const SizedBox(height: 24),
              ],

              // ── 6. Underutilized Clothes (Call to Action) ─────────────────
              if (neverWornItems.isNotEmpty) ...[
                _buildSectionTitle(isArabic ? 'قطع تنتظر إطلالتك (لم تُرتد بعد) ⏳' : 'Hidden Gems (Never Worn) ⏳'),
                const SizedBox(height: 6),
                Text(
                  isArabic
                      ? 'انقري على أي قطعة لطلب تنسيق طقم متكامل حولها بالذكاء الاصطناعي!'
                      : 'Tap any piece to generate a smart AI look around it!',
                  style: TextStyle(fontSize: 12, color: AppColors.darkText.withValues(alpha: 0.6)),
                ),
                const SizedBox(height: 12),
                _buildUnwornItemsList(context, neverWornItems, isArabic),
                const SizedBox(height: 24),
              ],

              // ── 7. Smart AI Wardrobe Insights ─────────────────────────────
              _buildSectionTitle(isArabic ? 'نصائح الستايلست الذكي لدولابك ✨' : 'AI Stylist Recommendations ✨'),
              const SizedBox(height: 12),
              _buildAiInsightsCard(
                categoryCounts: categoryCounts,
                wearRate: wearRate,
                totalItems: totalItems,
                isArabic: isArabic,
              ),
            ],
          ),
        );
      }),
    );
  }

  // ─── Score Calculation ──────────────────────────────────────────────────────
  int _calculateClosetScore({
    required int totalItems,
    required int totalOutfits,
    required int categoriesCount,
    required int wearRate,
  }) {
    if (totalItems == 0) return 0;
    int score = 40; // Base score
    if (categoriesCount >= 4) {
      score += 20;
    } else if (categoriesCount >= 2) {
      score += 10;
    }

    if (totalOutfits >= 5) {
      score += 20;
    } else if (totalOutfits >= 1) {
      score += 10;
    }

    if (wearRate >= 50) {
      score += 20;
    } else if (wearRate >= 20) {
      score += 10;
    }

    return score.clamp(10, 98);
  }

  // ─── Health Score Widget ────────────────────────────────────────────────────
  Widget _buildHealthScoreCard(int score, bool isArabic) {
    String rankTitle;
    String rankSubtitle;

    if (score >= 85) {
      rankTitle = isArabic ? 'دولاب متوازن ومرن جداً ✨' : 'Highly Versatile & Balanced ✨';
      rankSubtitle = isArabic
          ? 'لديكِ تنوع ممتاز يمنحكِ خيارات واسعة وإطلالات متجددة كل أسبوع!'
          : 'Excellent balance giving you endless outfit combinations!';
    } else if (score >= 65) {
      rankTitle = isArabic ? 'دولاب واعد وجيد 👗' : 'Good & Growing Wardrobe 👗';
      rankSubtitle = isArabic
          ? 'يمكنكِ مضاعفة أناقتكِ بتنسيق أطقم أكثر عبر منسق الذكاء الاصطناعي.'
          : 'Create more outfits with AI Stylist to unlock its full potential.';
    } else {
      rankTitle = isArabic ? 'في بداية بناء الدولاب 🌸' : 'Wardrobe in Progress 🌸';
      rankSubtitle = isArabic
          ? 'أضيفي المزيد من القطع الأساسية المتنوعة لتسهيل التنسيق اليومي.'
          : 'Add more essentials and variety to maximize daily styling.';
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFF3E7E0), Color(0xFFE9D5C9)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          // Circular Score Ring
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 76,
                height: 76,
                child: CircularProgressIndicator(
                  value: score / 100,
                  strokeWidth: 7,
                  backgroundColor: Colors.white.withValues(alpha: 0.6),
                  valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$score%',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: AppColors.brown,
                    ),
                  ),
                  Text(
                    isArabic ? 'كفاءة' : 'Score',
                    style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppColors.brown),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  rankTitle,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.darkText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  rankSubtitle,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: AppColors.darkText.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Metric Tiles ───────────────────────────────────────────────────────────
  Widget _buildMetricTiles({
    required int totalItems,
    required int totalOutfits,
    required int wearRate,
    required int unwornCount,
    required bool isArabic,
  }) {
    return Row(
      children: [
        Expanded(
          child: _metricBox(
            icon: Icons.checkroom_rounded,
            value: '$totalItems',
            label: isArabic ? 'إجمالي القطع' : 'Total Items',
            accent: AppColors.primary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _metricBox(
            icon: Icons.auto_awesome,
            value: '$totalOutfits',
            label: isArabic ? 'أطقم منسقة' : 'Curated Outfits',
            accent: const Color(0xFFC77D5E),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _metricBox(
            icon: Icons.repeat_rounded,
            value: '$wearRate%',
            label: isArabic ? 'معدل الارتداء' : 'Wear Rate',
            accent: const Color(0xFF5B8C5A),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _metricBox(
            icon: Icons.hourglass_empty_rounded,
            value: '$unwornCount',
            label: isArabic ? 'قطع تنتظر' : 'Waiting',
            accent: const Color(0xFFB57062),
          ),
        ),
      ],
    );
  }

  Widget _metricBox({
    required IconData icon,
    required String value,
    required String label,
    required Color accent,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(icon, color: accent, size: 20),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.brown,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: AppColors.darkText.withValues(alpha: 0.6),
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // ─── Category Breakdown Widget ──────────────────────────────────────────────
  Widget _buildCategoryBreakdown(
    Map<ClothingCategory, int> counts,
    int totalItems,
    bool isArabic,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: ClothingCategory.values.map((cat) {
          final count = counts[cat] ?? 0;
          final pct = totalItems > 0 ? (count / totalItems) : 0.0;
          final pctString = (pct * 100).toStringAsFixed(0);

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Text(cat.emoji, style: const TextStyle(fontSize: 18)),
                const SizedBox(width: 10),
                SizedBox(
                  width: 95,
                  child: Text(
                    isArabic ? cat.labelAr : cat.labelEn,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.darkText,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: pct,
                      minHeight: 8,
                      backgroundColor: AppColors.secondary.withValues(alpha: 0.6),
                      valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 50,
                  child: Text(
                    '$count ($pctString%)',
                    textAlign: TextAlign.end,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppColors.brown,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  // ─── Color Palette Widget ───────────────────────────────────────────────────
  Widget _buildColorPalette(
    Map<String, int> colors,
    int totalItems,
    bool isArabic,
  ) {
    final sortedColors = colors.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: sortedColors.map((entry) {
          final pct = totalItems > 0 ? (entry.value / totalItems * 100).round() : 0;
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.secondary.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _colorCircle(entry.key),
                const SizedBox(width: 8),
                Text(
                  entry.key,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.darkText),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${entry.value} ($pct%)',
                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _colorCircle(String colorName) {
    Color c = Colors.brown;
    final lower = colorName.toLowerCase();
    if (lower.contains('أسود') || lower.contains('black')) {
      c = Colors.black87;
    } else if (lower.contains('أبيض') || lower.contains('white')) {
      c = const Color(0xFFF0F0F0);
    } else if (lower.contains('أزرق') || lower.contains('blue') || lower.contains('جينز')) {
      c = Colors.blueGrey;
    } else if (lower.contains('بيج') || lower.contains('beige') || lower.contains('نيود')) {
      c = const Color(0xFFD8C4B6);
    } else if (lower.contains('وردي') || lower.contains('pink')) {
      c = const Color(0xFFE8A598);
    } else if (lower.contains('أخضر') || lower.contains('green')) {
      c = const Color(0xFF6B8E23);
    } else if (lower.contains('رمادي') || lower.contains('grey')) {
      c = Colors.grey;
    } else if (lower.contains('أحمر') || lower.contains('red')) {
      c = const Color(0xFFB22222);
    }

    return Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        color: c,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.black26, width: 1),
      ),
    );
  }

  // ─── Wear Items List ────────────────────────────────────────────────────────
  Widget _buildWearItemsList(
    List<ClothingItem> items,
    Map<String, int> wearCounts,
    bool isArabic, {
    required bool isMostWorn,
  }) {
    return SizedBox(
      height: 124,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final item = items[i];
          final wears = wearCounts[item.id] ?? 0;

          return Container(
            width: 95,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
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
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '$wears ${isArabic ? "مرات" : "wears"}',
                    style: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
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

  // ─── Unworn Items List with AI Style Trigger ───────────────────────────────
  Widget _buildUnwornItemsList(
    BuildContext context,
    List<ClothingItem> items,
    bool isArabic,
  ) {
    return SizedBox(
      height: 130,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final item = items[i];

          return GestureDetector(
            onTap: () {
              // Open AI Stylist Sheet starting with this specific piece
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (_) => AiStylistSheet(initialFixedItemId: item.id),
              );
            },
            child: Container(
              width: 105,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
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
                  Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.secondary,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.auto_awesome, color: AppColors.primary, size: 10),
                        const SizedBox(width: 3),
                        Text(
                          isArabic ? 'تنسيق الآن' : 'Style Me',
                          style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppColors.brown),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ─── Smart AI Insights Card ─────────────────────────────────────────────────
  Widget _buildAiInsightsCard({
    required Map<ClothingCategory, int> categoryCounts,
    required int wearRate,
    required int totalItems,
    required bool isArabic,
  }) {
    final List<String> tips = [];

    final topsCount = categoryCounts[ClothingCategory.tops] ?? 0;
    final bottomsCount = categoryCounts[ClothingCategory.bottoms] ?? 0;
    final hijabsCount = categoryCounts[ClothingCategory.hijab] ?? 0;
    final shoesCount = categoryCounts[ClothingCategory.shoes] ?? 0;

    if (topsCount > bottomsCount * 2 && bottomsCount > 0) {
      tips.add(
        isArabic
            ? '💡 لديكِ عدد توبات وقمصان ضعف البناطيل، إضافة بنطال بلون كلاسيكي محايد (مثل البيج أو الأسود) ستضاعف عدد الأطقم الممكنة فوراً.'
            : '💡 You have significantly more tops than bottoms. Adding one neutral pant will double your styling options!',
      );
    }

    if (hijabsCount == 0) {
      tips.add(
        isArabic
            ? '🧕 أضيفي بعض الطرح والشيلان إلى دولابك لكي يقترحها لكِ منسق الأزياء الذكي بتناغم لوني مع أطقمك المحتشمة.'
            : '🧕 Add some scarves/hijabs to your closet for coordinated modest styling.',
      );
    }

    if (shoesCount < 2) {
      tips.add(
        isArabic
            ? '👟 الأحذية المتنوعة (حذاء كاجوال خفيف + سنيكرز أنيق) تحول نفس الطقم من إطلالة دوام إلى إطلالة سهرة.'
            : '👟 Adding versatile shoes can easily elevate your everyday outfits.',
      );
    }

    if (wearRate < 40) {
      tips.add(
        isArabic
            ? '✨ أكثر من نصف دولابك لم يُسجل في التقويم بعد! جربي زر "منسق الأزياء الذكي" لابتكار إطلالات جديدة من هذه القطع.'
            : '✨ Over half your closet is waiting to be worn. Try the AI Stylist to rediscover hidden looks.',
      );
    }

    if (tips.isEmpty) {
      tips.add(
        isArabic
            ? '🌟 دولابك يتمتع بتوازن رائع وتناغم عالٍ بين القطع الأساسية والإكسسوارات!'
            : '🌟 Your wardrobe is exceptionally balanced with great versatility!',
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: tips.map((tip) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    tip,
                    style: const TextStyle(
                      fontSize: 12.5,
                      height: 1.45,
                      color: AppColors.darkText,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: AppColors.brown,
      ),
    );
  }

  Widget _buildEmptyState(bool isArabic) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('📊', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            Text(
              isArabic ? 'لا توجد بيانات كافية للتحليل بعد' : 'Not enough closet data yet',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.darkText),
            ),
            const SizedBox(height: 6),
            Text(
              isArabic
                  ? 'أضيفي بعض قطع الملابس وأنشئي أطقمكِ الأولى لتبدأ التحليلات الذكية بالظهور هنا!'
                  : 'Add clothes and create outfits to unlock your wardrobe analytics!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.5, color: AppColors.darkText.withValues(alpha: 0.6)),
            ),
          ],
        ),
      ),
    );
  }
}
