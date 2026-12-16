import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../controllers/outfits_controller.dart';
import '../../../controllers/wardrobe_controller.dart';

class CustomOutfitBuilderSheet extends StatefulWidget {
  final OutfitModel? existingOutfit;

  const CustomOutfitBuilderSheet({
    super.key,
    this.existingOutfit,
  });

  @override
  State<CustomOutfitBuilderSheet> createState() => _CustomOutfitBuilderSheetState();
}

class _CustomOutfitBuilderSheetState extends State<CustomOutfitBuilderSheet> {
  final _nameController = TextEditingController();
  String _occasion = 'casual';
  String _season = 'all';
  final Set<String> _selectedItemIds = {};

  @override
  void initState() {
    super.initState();
    if (widget.existingOutfit != null) {
      _nameController.text = widget.existingOutfit!.name;
      _occasion = widget.existingOutfit!.occasion;
      _season = widget.existingOutfit!.season;
      _selectedItemIds.addAll(widget.existingOutfit!.itemIds);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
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

    final grouped = wardrobeCtrl.groupedItems;
    final isEditing = widget.existingOutfit != null;

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
      child: Column(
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

          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isEditing
                    ? (isArabic ? 'تعديل الطقم' : 'Edit Outfit')
                    : (isArabic ? 'تنسيق طقم جديد' : 'Build Custom Outfit'),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.darkText),
              ),
              Text(
                '${_selectedItemIds.length} ${isArabic ? 'قطع مختارة' : 'selected'}',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Name Field
          TextField(
            controller: _nameController,
            decoration: InputDecoration(
              hintText: isArabic ? 'اسم الطقم (مثال: طقم الجامعة، عشاء خاص)' : 'Outfit name (e.g. Campus Look)',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.border)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            ),
          ),
          const SizedBox(height: 12),

          // Occasion Selector
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _chip('casual', isArabic ? 'كاجوال ☕' : 'Casual', _occasion == 'casual', (v) => setState(() => _occasion = v)),
                const SizedBox(width: 6),
                _chip('work', isArabic ? 'عمل 💼' : 'Work', _occasion == 'work', (v) => setState(() => _occasion = v)),
                const SizedBox(width: 6),
                _chip('formal', isArabic ? 'رسمي 🌟' : 'Formal', _occasion == 'formal', (v) => setState(() => _occasion = v)),
                const SizedBox(width: 6),
                _chip('university', isArabic ? 'جامعة 🎓' : 'University', _occasion == 'university', (v) => setState(() => _occasion = v)),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Clothing Items Picker by Category
          Expanded(
            child: grouped.isEmpty
                ? Center(
                    child: Text(
                      isArabic ? 'دولابك فارغ! أضف ملابس أولاً لتنسيقها' : 'Your closet is empty! Add clothes first.',
                      style: TextStyle(color: AppColors.darkText.withValues(alpha: 0.5)),
                    ),
                  )
                : ListView.builder(
                    itemCount: grouped.length,
                    itemBuilder: (context, idx) {
                      final cat = grouped.keys.elementAt(idx);
                      final catItems = grouped[cat]!;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              children: [
                                Text(cat.emoji, style: const TextStyle(fontSize: 16)),
                                const SizedBox(width: 6),
                                Text(
                                  isArabic ? cat.labelAr : cat.labelEn,
                                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.brown),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            height: 95,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: catItems.length,
                              itemBuilder: (context, i) {
                                final item = catItems[i];
                                final isSelected = _selectedItemIds.contains(item.id);
                                return GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      if (isSelected) {
                                        _selectedItemIds.remove(item.id);
                                      } else {
                                        _selectedItemIds.add(item.id);
                                      }
                                    });
                                  },
                                  child: Container(
                                    width: 78,
                                    margin: const EdgeInsets.only(right: 8),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: isSelected ? AppColors.primary : AppColors.border,
                                        width: isSelected ? 2 : 1,
                                      ),
                                      boxShadow: isSelected
                                          ? [
                                              BoxShadow(
                                                color: AppColors.primary.withValues(alpha: 0.2),
                                                blurRadius: 6,
                                                offset: const Offset(0, 2),
                                              )
                                            ]
                                          : null,
                                    ),
                                    padding: const EdgeInsets.all(6),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Stack(
                                          children: [
                                            SizedBox(
                                              width: 50,
                                              height: 50,
                                              child: (item.imagePath != null && File(item.imagePath!).existsSync())
                                                  ? Image.file(File(item.imagePath!), fit: BoxFit.contain)
                                                  : (item.cloudImageUrl != null && item.cloudImageUrl!.isNotEmpty)
                                                      ? Image.network(item.cloudImageUrl!, fit: BoxFit.contain)
                                                      : Center(child: Text(item.category.emoji, style: const TextStyle(fontSize: 26))),
                                            ),
                                            if (isSelected)
                                              Positioned(
                                                top: 0,
                                                right: 0,
                                                child: Container(
                                                  decoration: const BoxDecoration(
                                                    color: AppColors.primary,
                                                    shape: BoxShape.circle,
                                                  ),
                                                  padding: const EdgeInsets.all(2),
                                                  child: const Icon(Icons.check, size: 10, color: Colors.white),
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          item.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 9,
                                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                            color: isSelected ? AppColors.primary : AppColors.darkText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      );
                    },
                  ),
          ),
          const SizedBox(height: 12),

          // Submit Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: _selectedItemIds.isEmpty
                  ? null
                  : () {
                      final name = _nameController.text.trim().isEmpty
                          ? (isArabic ? 'طقم منسق' : 'Styled Look')
                          : _nameController.text.trim();

                      if (isEditing) {
                        outfitsCtrl.updateOutfit(
                          id: widget.existingOutfit!.id,
                          name: name,
                          occasion: _occasion,
                          season: _season,
                          itemIds: _selectedItemIds.toList(),
                        );
                        Get.back();
                        Get.snackbar(
                          isArabic ? 'تم تحديث الطقم بنجاح ✨' : 'Outfit Updated ✨',
                          name,
                          backgroundColor: AppColors.cardBackground,
                          colorText: AppColors.darkText,
                        );
                      } else {
                        outfitsCtrl.createOutfit(
                          name: name,
                          occasion: _occasion,
                          season: _season,
                          itemIds: _selectedItemIds.toList(),
                          createdWithAi: false,
                        );
                        Get.back();
                        Get.snackbar(
                          isArabic ? 'تم حفظ الطقم ✨' : 'Outfit Created ✨',
                          name,
                          backgroundColor: AppColors.cardBackground,
                          colorText: AppColors.darkText,
                        );
                      }
                    },
              child: Text(
                isEditing
                    ? (isArabic ? 'تحديث الطقم (${_selectedItemIds.length} قطع)' : 'Update Outfit (${_selectedItemIds.length} items)')
                    : (isArabic ? 'حفظ الطقم (${_selectedItemIds.length} قطع)' : 'Save Outfit (${_selectedItemIds.length} items)'),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String key, String label, bool isSelected, ValueChanged<String> onSelected) {
    return GestureDetector(
      onTap: () => onSelected(key),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.brown : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? AppColors.brown : AppColors.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? Colors.white : AppColors.darkText,
          ),
        ),
      ),
    );
  }
}
