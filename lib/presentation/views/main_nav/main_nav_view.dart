import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../controllers/main_nav_controller.dart';
import '../home/home_view.dart';
import '../wardrobe/wardrobe_view.dart';
import '../outfits/outfits_view.dart';
import '../community/community_view.dart';
import 'widgets/create_bottom_sheet.dart';

class MainNavView extends StatelessWidget {
  const MainNavView({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.isRegistered<MainNavController>()
        ? Get.find<MainNavController>()
        : Get.put(MainNavController());

    final pages = const [
      HomeView(),
      WardrobeView(),
      SizedBox.shrink(), // placeholder for center FAB slot
      OutfitsView(),
      CommunityView(),
    ];

    return Obx(() => Scaffold(
          backgroundColor: AppColors.background,
          body: IndexedStack(
            index: ctrl.currentIndex.value == 2 ? 0 : ctrl.currentIndex.value,
            children: pages,
          ),
          bottomNavigationBar: _WARDIBottomNav(ctrl: ctrl),
          floatingActionButton: _CreateFab(ctrl: ctrl),
          floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        ));
  }
}

// ─── Custom bottom nav ────────────────────────────────────────────────────────
class _WARDIBottomNav extends StatelessWidget {
  final MainNavController ctrl;

  const _WARDIBottomNav({required this.ctrl});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final idx = ctrl.currentIndex.value;
      return Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          border: const Border(top: BorderSide(color: AppColors.border, width: 1)),
          boxShadow: [
            BoxShadow(
              color: AppColors.darkText.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 64,
            child: Row(
              children: [
                // Home
                _NavItem(
                  icon: Icons.home_rounded,
                  label: AppStrings.tabHome.tr,
                  isActive: idx == 0,
                  onTap: () => ctrl.changeTab(0),
                ),
                // Wardrobe
                _NavItem(
                  icon: Icons.checkroom_rounded,
                  label: AppStrings.tabWardrobe.tr,
                  isActive: idx == 1,
                  onTap: () => ctrl.changeTab(1),
                ),
                // Center spacer for FAB
                const Expanded(child: SizedBox()),
                // Outfits
                _NavItem(
                  icon: Icons.style_rounded,
                  label: AppStrings.tabOutfits.tr,
                  isActive: idx == 3,
                  onTap: () => ctrl.changeTab(3),
                ),
                // Community
                _NavItem(
                  icon: Icons.people_rounded,
                  label: AppStrings.tabCommunity.tr,
                  isActive: idx == 4,
                  onTap: () => ctrl.changeTab(4),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 24,
              color: isActive ? AppColors.primary : AppColors.darkText.withValues(alpha: 0.35),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
                color: isActive ? AppColors.primary : AppColors.darkText.withValues(alpha: 0.35),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Center Create FAB ────────────────────────────────────────────────────────
class _CreateFab extends StatelessWidget {
  final MainNavController ctrl;

  const _CreateFab({required this.ctrl});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showCreateSheet(context),
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.primary, AppColors.brown],
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.brown.withValues(alpha: 0.4),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: const Icon(Icons.add_rounded, color: AppColors.white, size: 30),
      ),
    );
  }

  void _showCreateSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const CreateBottomSheet(),
    );
  }
}
