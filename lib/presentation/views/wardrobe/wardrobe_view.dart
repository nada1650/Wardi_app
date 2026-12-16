import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../../core/constants/app_colors.dart';
import '../../controllers/wardrobe_controller.dart';
import 'closet_analytics_view.dart';

class WardrobeView extends StatelessWidget {
  const WardrobeView({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.isRegistered<WardrobeController>()
        ? Get.find<WardrobeController>()
        : Get.put(WardrobeController());
    final isArabic = Get.locale?.languageCode == 'ar';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ────────────────────────────────────────────────
            _WardrobeHeader(ctrl: ctrl, isArabic: isArabic),

            // ── Search Bar ────────────────────────────────────────────
            _SearchBar(ctrl: ctrl, isArabic: isArabic),

            // ── Category filter chips ─────────────────────────────────
            _CategoryChips(ctrl: ctrl, isArabic: isArabic),

            // ── Items list ────────────────────────────────────────────
            Expanded(
              child: Obx(() {
                final grouped = ctrl.groupedItems;
                final selectedCat = ctrl.selectedCategory.value;

                if (selectedCat != null) {
                  // Show single category
                  final catItems = ctrl.filteredItems;
                  return _ItemsGrid(items: catItems, ctrl: ctrl, isArabic: isArabic);
                }

                // Show all categories grouped
                if (grouped.isEmpty) {
                  return _EmptyWardrobe(isArabic: isArabic);
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(0, 8, 0, 100),
                  physics: const BouncingScrollPhysics(),
                  itemCount: grouped.length,
                  itemBuilder: (_, i) {
                    final cat = grouped.keys.elementAt(i);
                    final catItems = grouped[cat]!;
                    return _CategorySection(
                      category: cat,
                      items: catItems,
                      ctrl: ctrl,
                      isArabic: isArabic,
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),

      // ── FAB: Add item ─────────────────────────────────────────────
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          ctrl.resetForm();
          _showAddItemSheet(context, ctrl, isArabic);
        },
        backgroundColor: AppColors.brown,
        icon: const Icon(Icons.add_rounded, color: AppColors.white),
        label: Text(
          isArabic ? 'إضافة قطعة' : 'Add Item',
          style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  void _showAddItemSheet(BuildContext ctx, WardrobeController ctrl, bool isArabic, {ClothingItem? existingItem}) {
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddItemSheet(ctrl: ctrl, isArabic: isArabic, existingItem: existingItem),
    );
  }
}

// ─── Search Bar ───────────────────────────────────────────────────────────────
class _SearchBar extends StatefulWidget {
  final WardrobeController ctrl;
  final bool isArabic;

  const _SearchBar({required this.ctrl, required this.isArabic});

  @override
  State<_SearchBar> createState() => _SearchBarState();
}

class _SearchBarState extends State<_SearchBar> {
  late final TextEditingController _textCtrl;

  @override
  void initState() {
    super.initState();
    _textCtrl = TextEditingController(text: widget.ctrl.searchQuery.value);
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Obx(() {
        final hasQuery = widget.ctrl.searchQuery.value.isNotEmpty;
        return TextField(
          controller: _textCtrl,
          onChanged: (v) => widget.ctrl.searchQuery.value = v,
          style: const TextStyle(fontSize: 13, color: AppColors.darkText),
          decoration: InputDecoration(
            hintText: widget.isArabic
                ? 'ابحثي بالاسم أو الماركة أو اللون...'
                : 'Search by name, brand or color...',
            hintStyle: TextStyle(fontSize: 12, color: AppColors.darkText.withValues(alpha: 0.45)),
            prefixIcon: const Icon(Icons.search_rounded, size: 20, color: AppColors.brown),
            suffixIcon: hasQuery
                ? IconButton(
                    icon: const Icon(Icons.close_rounded, size: 18, color: AppColors.brown),
                    onPressed: () {
                      _textCtrl.clear();
                      widget.ctrl.searchQuery.value = '';
                    },
                  )
                : null,
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.primary, width: 1.4),
            ),
          ),
        );
      }),
    );
  }
}

// ─── Header ───────────────────────────────────────────────────────────────────
class _WardrobeHeader extends StatelessWidget {
  final WardrobeController ctrl;
  final bool isArabic;
  const _WardrobeHeader({required this.ctrl, required this.isArabic});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isArabic ? 'دولابي' : 'My Wardrobe',
                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: AppColors.darkText),
              ),
              Obx(() => Text(
                    isArabic
                        ? '${ctrl.items.length} قطعة في دولابك'
                        : '${ctrl.items.length} pieces in your closet',
                    style: TextStyle(fontSize: 13, color: AppColors.darkText.withValues(alpha: 0.5)),
                  )),
            ],
          ),
          Row(
            children: [
              // Analytics button
              GestureDetector(
                onTap: () => Get.to(() => const ClosetAnalyticsView()),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.secondary,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.insights_rounded, color: AppColors.brown, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        isArabic ? 'التحليلات' : 'Analytics',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.brown),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Stats badge
              Obx(() => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                    ),
                    child: Text(
                      '${ctrl.items.length} ${isArabic ? "قطعة" : "Items"}',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.brown),
                    ),
                  )),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Category filter chips ─────────────────────────────────────────────────────
class _CategoryChips extends StatelessWidget {
  final WardrobeController ctrl;
  final bool isArabic;
  const _CategoryChips({required this.ctrl, required this.isArabic});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: Obx(() {
        final selected = ctrl.selectedCategory.value;
        return ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          physics: const BouncingScrollPhysics(),
          children: [
            // All chip
            _Chip(
              label: isArabic ? 'الكل' : 'All',
              emoji: '✨',
              isSelected: selected == null,
              onTap: () => ctrl.selectCategory(null),
            ),
            ...ClothingCategory.values.map((cat) => _Chip(
                  label: isArabic ? cat.labelAr : cat.labelEn,
                  emoji: cat.emoji,
                  isSelected: selected == cat,
                  onTap: () => ctrl.selectCategory(cat),
                  count: ctrl.countByCategory(cat),
                )),
          ],
        );
      }),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final String emoji;
  final bool isSelected;
  final VoidCallback onTap;
  final int count;

  const _Chip({
    required this.label,
    required this.emoji,
    required this.isSelected,
    required this.onTap,
    this.count = 0,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.secondary.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? AppColors.primary : AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 14)),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? AppColors.white : AppColors.brown,
              ),
            ),
            if (count > 0) ...[
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.white.withValues(alpha: 0.3) : AppColors.primary.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: isSelected ? AppColors.white : AppColors.brown,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ─── Category section ─────────────────────────────────────────────────────────
class _CategorySection extends StatelessWidget {
  final ClothingCategory category;
  final List<ClothingItem> items;
  final WardrobeController ctrl;
  final bool isArabic;

  const _CategorySection({
    required this.category,
    required this.items,
    required this.ctrl,
    required this.isArabic,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section title
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
          child: Row(
            children: [
              Text(category.emoji, style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 8),
              Text(
                isArabic ? category.labelAr : category.labelEn,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.darkText),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${items.length}',
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.brown),
                ),
              ),
            ],
          ),
        ),
        // Horizontal scroll of items
        SizedBox(
          height: 160,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            physics: const BouncingScrollPhysics(),
            itemCount: items.length,
            itemBuilder: (_, i) => _ClothingCard(item: items[i], ctrl: ctrl),
          ),
        ),
      ],
    );
  }
}

// ─── Items grid (when category selected) ──────────────────────────────────────
class _ItemsGrid extends StatelessWidget {
  final List<ClothingItem> items;
  final WardrobeController ctrl;
  final bool isArabic;

  const _ItemsGrid({required this.items, required this.ctrl, required this.isArabic});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return _EmptyWardrobe(isArabic: isArabic);
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      physics: const BouncingScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.75,
      ),
      itemCount: items.length,
      itemBuilder: (_, i) => _ClothingCard(item: items[i], ctrl: ctrl, isGrid: true),
    );
  }
}

// ─── Single clothing card ─────────────────────────────────────────────────────
class _ClothingCard extends StatelessWidget {
  final ClothingItem item;
  final WardrobeController ctrl;
  final bool isGrid;

  const _ClothingCard({required this.item, required this.ctrl, this.isGrid = false});

  @override
  Widget build(BuildContext context) {
    final colorHex = item.colorTag.replaceAll('#', '');
    Color dotColor = Colors.grey;
    try {
      dotColor = Color(int.parse('FF$colorHex', radix: 16));
    } catch (_) {}

    return GestureDetector(
      onTap: () {
        final isArabic = Get.locale?.languageCode == 'ar';
        ctrl.prepareFormForEdit(item);
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => AddItemSheet(ctrl: ctrl, isArabic: isArabic, existingItem: item),
        );
      },
      onLongPress: () => _confirmDelete(context),
      child: Container(
        width: isGrid ? null : 120,
        margin: isGrid ? null : const EdgeInsets.only(right: 10),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: AppColors.darkText.withValues(alpha: 0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            // Image or emoji placeholder
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.4),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                ),
                child: (item.imagePath != null && File(item.imagePath!).existsSync())
                    ? ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                        child: Padding(
                          padding: const EdgeInsets.all(6.0),
                          child: Image.file(
                            File(item.imagePath!),
                            fit: BoxFit.contain,
                            width: double.infinity,
                          ),
                        ),
                      )
                    : (item.cloudImageUrl != null && item.cloudImageUrl!.isNotEmpty)
                        ? ClipRRect(
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                            child: Padding(
                              padding: const EdgeInsets.all(6.0),
                              child: Image.network(
                                item.cloudImageUrl!,
                                fit: BoxFit.contain,
                                width: double.infinity,
                                errorBuilder: (_, _, _) => Center(
                                  child: Text(item.category.emoji, style: const TextStyle(fontSize: 36)),
                                ),
                              ),
                            ),
                          )
                        : Center(
                            child: Text(item.category.emoji, style: const TextStyle(fontSize: 36)),
                          ),
              ),
            ),
            // Info
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.darkText),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          item.brand,
                          style: TextStyle(fontSize: 10, color: AppColors.darkText.withValues(alpha: 0.5)),
                          overflow: TextOverflow.ellipsis,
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
    );
  }

  void _confirmDelete(BuildContext ctx) {
    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.background,
        title: const Text('حذف القطعة؟', style: TextStyle(color: AppColors.darkText)),
        content: Text('هل تريد حذف "${item.name}"؟'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('إلغاء')),
          TextButton(
            onPressed: () {
              ctrl.deleteItem(item.id);
              Get.back();
            },
            child: const Text('حذف', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

// ─── Empty state ──────────────────────────────────────────────────────────────
class _EmptyWardrobe extends StatelessWidget {
  final bool isArabic;
  const _EmptyWardrobe({required this.isArabic});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('👕', style: TextStyle(fontSize: 60)),
          const SizedBox(height: 16),
          Text(
            isArabic ? 'دولابك فاضي!' : 'Your wardrobe is empty!',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.brown),
          ),
          const SizedBox(height: 8),
          Text(
            isArabic ? 'ابدأ بإضافة قطعك المفضلة 👆' : 'Start adding your favorite pieces 👆',
            style: TextStyle(fontSize: 13, color: AppColors.darkText.withValues(alpha: 0.5)),
          ),
        ],
      ),
    );
  }
}

// ─── Add / Edit Item Bottom Sheet ─────────────────────────────────────────────
class AddItemSheet extends StatefulWidget {
  final WardrobeController ctrl;
  final bool isArabic;
  final ClothingItem? existingItem;

  const AddItemSheet({
    super.key,
    required this.ctrl,
    required this.isArabic,
    this.existingItem,
  });

  @override
  State<AddItemSheet> createState() => _AddItemSheetState();
}

class _AddItemSheetState extends State<AddItemSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _brandCtrl;
  late final TextEditingController _colorCtrl;
  Worker? _colorWorker;

  bool get _isEditing => widget.existingItem != null;
  WardrobeController get ctrl => widget.ctrl;
  bool get isArabic => widget.isArabic;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingItem;
    if (existing != null) {
      ctrl.prepareFormForEdit(existing);
    }
    _nameCtrl = TextEditingController(text: ctrl.newItemName.value);
    _brandCtrl = TextEditingController(text: ctrl.newItemBrand.value);
    _colorCtrl = TextEditingController(text: ctrl.newItemColor.value);

    _colorWorker = ever<String>(ctrl.newItemColor, (val) {
      if (mounted && val != _colorCtrl.text && (_colorCtrl.text.isEmpty || _colorCtrl.text.startsWith('#'))) {
        _colorCtrl.text = val;
      }
    });
  }

  @override
  void dispose() {
    _colorWorker?.dispose();
    _nameCtrl.dispose();
    _brandCtrl.dispose();
    _colorCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle
              Center(
                child: Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: 16),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _isEditing
                        ? (isArabic ? 'تعديل بيانات القطعة ✏️' : 'Edit Item ✏️')
                        : (isArabic ? 'إضافة قطعة جديدة' : 'Add New Item'),
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.darkText),
                  ),
                  if (_isEditing)
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                      onPressed: () {
                        Get.back();
                        ctrl.deleteItem(widget.existingItem!.id);
                      },
                    ),
                ],
              ),
              const SizedBox(height: 16),

              // ── Image picker ───────────────────────────────────────
              Obx(() {
                final imgPath = ctrl.newItemImagePath.value;
                final hasLocal = imgPath != null && imgPath.isNotEmpty && File(imgPath).existsSync();
                final cloudUrl = widget.existingItem?.cloudImageUrl;
                final hasCloud = !hasLocal && cloudUrl != null && cloudUrl.isNotEmpty;

                return GestureDetector(
                  onTap: () => _showImageOptions(context),
                  child: Container(
                    height: 140,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border, width: 1.5),
                    ),
                    child: (hasLocal || hasCloud)
                        ? Stack(
                            alignment: Alignment.center,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: hasLocal
                                      ? Image.file(File(imgPath), fit: BoxFit.contain)
                                      : Image.network(cloudUrl!, fit: BoxFit.contain),
                                ),
                              ),
                              Positioned(
                                bottom: 8,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.65),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.auto_fix_high_rounded, size: 14, color: Colors.white),
                                      const SizedBox(width: 4),
                                      Text(
                                        isArabic ? 'تعديل الصورة / الخلفية' : 'Edit Photo / BG',
                                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.add_a_photo_rounded, size: 32, color: AppColors.primary),
                              const SizedBox(height: 8),
                              Text(
                                isArabic ? 'تصوير القطعة وإزالة خلفيتها تلقائياً ✨' : 'Photograph item & auto-remove BG ✨',
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.brown),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                isArabic ? 'اضغط للالتقاط أو الاختيار من المعرض' : 'Tap to capture or choose from gallery',
                                style: TextStyle(fontSize: 11, color: AppColors.brown.withValues(alpha: 0.6)),
                              ),
                            ],
                          ),
                  ),
                );
              }),

              const SizedBox(height: 16),

              // ── Item name ──────────────────────────────────────────
              _InputField(
                controller: _nameCtrl,
                hint: isArabic ? 'اسم القطعة (مثال: قميص أبيض)' : 'Item name (e.g. White Shirt)',
                onChanged: (v) => ctrl.newItemName.value = v,
              ),
              const SizedBox(height: 10),

              // ── Brand ──────────────────────────────────────────────
              _InputField(
                controller: _brandCtrl,
                hint: isArabic ? 'الماركة (اختياري)' : 'Brand (optional)',
                onChanged: (v) => ctrl.newItemBrand.value = v,
              ),
              const SizedBox(height: 10),

              // ── Color ──────────────────────────────────────────────
              _InputField(
                controller: _colorCtrl,
                hint: isArabic ? 'اللون (مثال: أزرق، أحمر...)' : 'Color (e.g. Blue, Red...)',
                onChanged: (v) => ctrl.newItemColor.value = v,
              ),
              const SizedBox(height: 14),

              // ── Category selector ──────────────────────────────────
              Text(
                isArabic ? 'الفئة:' : 'Category:',
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.darkText),
              ),
              const SizedBox(height: 8),
              Obx(() => Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ClothingCategory.values.map((cat) {
                      final isSelected = ctrl.newItemCategory.value == cat;
                      return GestureDetector(
                        onTap: () => ctrl.newItemCategory.value = cat,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.primary : AppColors.secondary.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: isSelected ? AppColors.primary : AppColors.border),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(cat.emoji, style: const TextStyle(fontSize: 14)),
                              const SizedBox(width: 4),
                              Text(
                                isArabic ? cat.labelAr : cat.labelEn,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected ? AppColors.white : AppColors.brown,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  )),

              const SizedBox(height: 20),

              // ── Save button ────────────────────────────────────────
              Obx(() => SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: ctrl.newItemName.value.trim().isEmpty
                          ? null
                          : () {
                              if (_isEditing) {
                                ctrl.updateItem(widget.existingItem!.id);
                              } else {
                                ctrl.addItem();
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brown,
                        disabledBackgroundColor: AppColors.border,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: Text(
                        _isEditing
                            ? (isArabic ? 'حفظ التعديلات ✨' : 'Save Changes ✨')
                            : (isArabic ? 'إضافة للدولاب' : 'Add to Wardrobe'),
                        style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w700, fontSize: 16),
                      ),
                    ),
                  )),
            ],
          ),
        ),
      ),
    );
  }

  void _showImageOptions(BuildContext ctx) {
    showModalBottomSheet(
      context: ctx,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (ctrl.newItemImagePath.value != null && ctrl.newItemImagePath.value!.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.auto_fix_high_rounded, color: AppColors.primary),
                title: Text(isArabic ? 'تعديل الصورة الحالية وإزالة الخلفية' : 'Edit photo & remove background'),
                onTap: () {
                  Get.back();
                  ctrl.editCurrentImage();
                },
              ),
            ListTile(
              leading: const Icon(Icons.camera_alt_rounded, color: AppColors.brown),
              title: Text(isArabic ? 'التقاط صورة جديدة بالكاميرا' : 'Take Photo with Camera'),
              onTap: () {
                Get.back();
                ctrl.pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded, color: AppColors.brown),
              title: Text(isArabic ? 'اختيار من المعرض' : 'Choose from Gallery'),
              onTap: () {
                Get.back();
                ctrl.pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _InputField extends StatelessWidget {
  final TextEditingController? controller;
  final String hint;
  final void Function(String) onChanged;

  const _InputField({this.controller, required this.hint, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      style: const TextStyle(fontSize: 14, color: AppColors.darkText),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(fontSize: 13, color: AppColors.darkText.withValues(alpha: 0.4)),
        filled: true,
        fillColor: AppColors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
    );
  }
}
