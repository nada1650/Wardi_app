import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';

class OnboardingArt extends StatelessWidget {
  final int stepIndex;

  const OnboardingArt({super.key, required this.stepIndex});

  @override
  Widget build(BuildContext context) {
    switch (stepIndex) {
      case 0:
        return const _ScanClosetArt();
      case 1:
        return const _DigitalWardrobeArt();
      case 2:
      default:
        return const _OutfitStylingArt();
    }
  }
}

/// Slide 1: Smart Closet Scan Art
class _ScanClosetArt extends StatelessWidget {
  const _ScanClosetArt();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 290,
      height: 310,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: AppColors.border, width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 24,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          // Background soft gradient circle
          Positioned(
            top: 25,
            child: Container(
              width: 190,
              height: 190,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.secondaryLight,
              ),
            ),
          ),

          // Central Hanger & Garment representation
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 10),
              Icon(Icons.dry_cleaning_rounded, size: 76, color: AppColors.brown.withValues(alpha: 0.9)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.secondary,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.auto_awesome, size: 14, color: AppColors.brown),
                    SizedBox(width: 6),
                    Text(
                      'AI Background Removed',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.brown,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Scanner Frame Overlays (Corner brackets)
          Positioned(
            top: 40,
            left: 45,
            child: _BracketCorner(isTop: true, isLeft: true),
          ),
          Positioned(
            top: 40,
            right: 45,
            child: _BracketCorner(isTop: true, isLeft: false),
          ),
          Positioned(
            bottom: 60,
            left: 45,
            child: _BracketCorner(isTop: false, isLeft: true),
          ),
          Positioned(
            bottom: 60,
            right: 45,
            child: _BracketCorner(isTop: false, isLeft: false),
          ),

          // Scanning laser line
          Positioned(
            top: 130,
            left: 55,
            right: 55,
            child: Container(
              height: 2.5,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Colors.transparent,
                    AppColors.primary,
                    AppColors.primary,
                    Colors.transparent,
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.5),
                    blurRadius: 8,
                    spreadRadius: 1,
                  ),
                ],
              ),
            ),
          ),

          // Floating Chip 1: Color / Tag
          Positioned(
            bottom: 24,
            left: -12,
            child: _FloatingBadge(
              icon: Icons.palette_outlined,
              label: 'Warm Beige • Tops',
              badgeColor: AppColors.white,
            ),
          ),

          // Floating Chip 2: Camera Scan status
          Positioned(
            top: 20,
            right: -10,
            child: _FloatingBadge(
              icon: Icons.camera_alt_outlined,
              label: '100% Cotton',
              badgeColor: AppColors.white,
            ),
          ),
        ],
      ),
    );
  }
}

/// Slide 2: Digital Wardrobe Art
class _DigitalWardrobeArt extends StatelessWidget {
  const _DigitalWardrobeArt();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 290,
      height: 310,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: AppColors.border, width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 24,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Bar in the closet UI
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.secondary,
                        borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.inventory_2_outlined, size: 14, color: AppColors.brown),
                          SizedBox(width: 4),
                          Text(
                            '64 Pieces',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.brown,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.tune_rounded, size: 20, color: AppColors.mutedText),
                  ],
                ),
                const SizedBox(height: 16),

                // Closet Grid (4 neat clothing tiles)
                Expanded(
                  child: GridView.count(
                    crossAxisCount: 2,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.95,
                    children: const [
                      _ClosetTile(
                        icon: Icons.checkroom_rounded,
                        name: 'Outerwear',
                        count: '12 items',
                        color: AppColors.secondaryLight,
                      ),
                      _ClosetTile(
                        icon: Icons.straighten_rounded,
                        name: 'Bottoms',
                        count: '18 items',
                        color: AppColors.background,
                      ),
                      _ClosetTile(
                        icon: Icons.shopping_bag_outlined,
                        name: 'Bags & Acc',
                        count: '14 items',
                        color: AppColors.background,
                      ),
                      _ClosetTile(
                        icon: Icons.roller_skating_outlined,
                        name: 'Footwear',
                        count: '20 pairs',
                        color: AppColors.secondaryLight,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Floating Smart Badge
          Positioned(
            bottom: -10,
            right: 20,
            child: _FloatingBadge(
              icon: Icons.cloud_done_rounded,
              label: 'Organized & Synced',
              badgeColor: AppColors.primary,
              textColor: AppColors.white,
              iconColor: AppColors.white,
            ),
          ),
        ],
      ),
    );
  }
}

/// Slide 3: Smart Outfit Coordinator Art
class _OutfitStylingArt extends StatelessWidget {
  const _OutfitStylingArt();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 290,
      height: 310,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: AppColors.border, width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 24,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
            child: Column(
              children: [
                // Outfit Header Tag
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.secondary,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.star_rounded, size: 16, color: AppColors.brown),
                      SizedBox(width: 4),
                      Text(
                        'Autumn Elegance Look #04',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.brown,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Top Piece Card
                _OutfitPieceRow(
                  icon: Icons.checkroom_outlined,
                  title: 'Cashmere Trench',
                  type: 'Outerwear • Camel',
                ),
                const SizedBox(height: 8),

                // Connector indicator
                Container(
                  width: 2,
                  height: 12,
                  color: AppColors.primaryLight,
                ),
                const SizedBox(height: 8),

                // Bottom Piece Card
                _OutfitPieceRow(
                  icon: Icons.airline_seat_legroom_extra_outlined,
                  title: 'Pleated Trousers',
                  type: 'Bottoms • Ivory',
                ),
                const SizedBox(height: 8),

                // Connector indicator
                Container(
                  width: 2,
                  height: 12,
                  color: AppColors.primaryLight,
                ),
                const SizedBox(height: 8),

                // Shoes / Bag Piece Card
                _OutfitPieceRow(
                  icon: Icons.shopping_bag_outlined,
                  title: 'Leather Loafers & Tote',
                  type: 'Accessories • Brown',
                ),
              ],
            ),
          ),

          // Match Percentage Badge
          Positioned(
            bottom: -12,
            left: 24,
            child: _FloatingBadge(
              icon: Icons.auto_awesome,
              label: '98% Style Harmony',
              badgeColor: AppColors.brown,
              textColor: AppColors.white,
              iconColor: AppColors.secondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _BracketCorner extends StatelessWidget {
  final bool isTop;
  final bool isLeft;

  const _BracketCorner({required this.isTop, required this.isLeft});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        border: Border(
          top: isTop ? const BorderSide(color: AppColors.primary, width: 3.5) : BorderSide.none,
          bottom: !isTop ? const BorderSide(color: AppColors.primary, width: 3.5) : BorderSide.none,
          left: isLeft ? const BorderSide(color: AppColors.primary, width: 3.5) : BorderSide.none,
          right: !isLeft ? const BorderSide(color: AppColors.primary, width: 3.5) : BorderSide.none,
        ),
      ),
    );
  }
}

class _FloatingBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color badgeColor;
  final Color textColor;
  final Color? iconColor;

  const _FloatingBadge({
    required this.icon,
    required this.label,
    required this.badgeColor,
    this.textColor = AppColors.darkText,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: badgeColor,
        borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
        border: Border.all(color: AppColors.border, width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: iconColor ?? AppColors.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _ClosetTile extends StatelessWidget {
  final IconData icon;
  final String name;
  final String count;
  final Color color;

  const _ClosetTile({
    required this.icon,
    required this.name,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.all(10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 28, color: AppColors.brown),
          const SizedBox(height: 6),
          Text(
            name,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.darkText,
            ),
          ),
          Text(
            count,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.mutedText,
            ),
          ),
        ],
      ),
    );
  }
}

class _OutfitPieceRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String type;

  const _OutfitPieceRow({
    required this.icon,
    required this.title,
    required this.type,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.secondaryLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 20, color: AppColors.brown),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkText,
                  ),
                ),
                Text(
                  type,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.mutedText,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.check_circle, size: 16, color: AppColors.primary),
        ],
      ),
    );
  }
}
