import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';

class CommunityView extends StatefulWidget {
  const CommunityView({super.key});

  @override
  State<CommunityView> createState() => _CommunityViewState();
}

class _CommunityViewState extends State<CommunityView> {
  bool _isNotified = false;

  @override
  Widget build(BuildContext context) {
    final isArabic = Get.locale?.languageCode == 'ar';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
          child: Column(
            children: [
              // ── Header ──────────────────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isArabic ? 'مجتمع واردي' : 'WARDI Community',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.darkText,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      isArabic ? 'قريباً ✨' : 'Coming Soon ✨',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // ── Main Hero Card ──────────────────────────────────────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF2C2420),
                      Color(0xFF4A3B32),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.brown.withValues(alpha: 0.35),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Floating glowing icon circle
                    Container(
                      width: 84,
                      height: 84,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.1),
                        border: Border.all(color: AppColors.primary.withValues(alpha: 0.5), width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.25),
                            blurRadius: 20,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Text('🌟', style: TextStyle(fontSize: 42)),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        isArabic ? 'ميزة حصرية قادمة' : 'EXCLUSIVE FEATURE',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Title
                    Text(
                      isArabic
                          ? 'مجتمع واردي للأناقة والإلهام'
                          : 'WARDI Fashion & Style Club',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Subtitle
                    Text(
                      isArabic
                          ? 'نعمل بكل حب على تجهيز مساحة تفاعلية خاصة لعشاق الموضة لمشاركة أحدث تنسيقاتهم اليومية، واستلهام أفكار مبتكرة لدواليبهم، والتفاعل مع مجتمع يهتم بالأناقة.'
                          : 'We are crafting an inspiring space where style enthusiasts can share daily looks, discover fresh outfit pairings, and connect with a passionate fashion community.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white.withValues(alpha: 0.8),
                        height: 1.55,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Notify Button
                    GestureDetector(
                      onTap: () {
                        setState(() => _isNotified = !_isNotified);
                        Get.snackbar(
                          _isNotified
                              ? (isArabic ? 'تم تفعيل التنبيه 🔔' : 'Notification Enabled 🔔')
                              : (isArabic ? 'تم إلغاء التنبيه' : 'Notification Disabled'),
                          _isNotified
                              ? (isArabic
                                  ? 'سنرسل لكِ إشعاراً فور إطلاق مجتمع واردي الرسمي!'
                                  : 'We will notify you immediately when Community launches!')
                              : (isArabic ? 'يمكنكِ تفعيله في أي وقت' : 'You can enable it anytime'),
                          backgroundColor: AppColors.cardBackground,
                          colorText: AppColors.darkText,
                        );
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        decoration: BoxDecoration(
                          color: _isNotified ? const Color(0xFF2E7D32) : AppColors.primary,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: (_isNotified ? Colors.green : AppColors.primary).withValues(alpha: 0.4),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _isNotified ? Icons.check_circle_rounded : Icons.notifications_active_rounded,
                              size: 16,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _isNotified
                                  ? (isArabic ? '✓ سنعلمكِ فور الإطلاق' : '✓ You will be notified')
                                  : (isArabic ? 'أعلمني عند الإطلاق 🔔' : 'Notify Me at Launch 🔔'),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 26),

              // ── What's Coming Section ──────────────────────────────────────
              Align(
                alignment: isArabic ? Alignment.centerRight : Alignment.centerLeft,
                child: Text(
                  isArabic ? 'ماذا ينتظركِ في مجتمع واردي؟' : "What's Coming in Community?",
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkText,
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Feature Cards
              _buildFeatureTile(
                icon: '📸',
                title: isArabic ? 'مشاركة الإطلالات والتنسيقات' : 'Share Your Styled Looks',
                desc: isArabic
                    ? 'التقطي صوراً لأطقمكِ المنظمة وشاركيها مع صديقاتك ومجتمع واردي.'
                    : 'Showcase your curated outfits and gather creative feedback.',
              ),
              const SizedBox(height: 10),
              _buildFeatureTile(
                icon: '💡',
                title: isArabic ? 'استلهام أفكار جديدة لدولابك' : 'Discover Closet Inspo',
                desc: isArabic
                    ? 'شاهدي كيف ينسق الآخرون قطعاً مشابهة لملابسك للحصول على إطلالات جديدة.'
                    : 'See how others style similar garments to unlock new daily outfit combinations.',
              ),
              const SizedBox(height: 10),
              _buildFeatureTile(
                icon: '🏆',
                title: isArabic ? 'تحديات الأناقة الأسبوعية' : 'Weekly Style Challenges',
                desc: isArabic
                    ? 'شاركي في تحديات التنسيق الموسمي والعملي واربحي شارات مميزة لملفكِ.'
                    : 'Participate in seasonal styling themes and earn exclusive community badges.',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureTile({required String icon, required String title, required String desc}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkText.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.secondary.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(child: Text(icon, style: const TextStyle(fontSize: 22))),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkText,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  desc,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.darkText.withValues(alpha: 0.6),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
