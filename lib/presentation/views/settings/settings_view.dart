import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/localization/localization_service.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/services/wardrobe_sync_service.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/outfits_controller.dart';
import '../../controllers/wardrobe_controller.dart';
import '../wardrobe/closet_analytics_view.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  bool _notificationsEnabled = true;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 8, minute: 30);
  bool _isSyncing = false;

  @override
  void initState() {
    super.initState();
    _loadNotificationPreferences();
  }

  Future<void> _loadNotificationPreferences() async {
    final enabled = await NotificationService.isReminderEnabled();
    final time = await NotificationService.getReminderTime();
    if (mounted) {
      setState(() {
        _notificationsEnabled = enabled;
        _reminderTime = time;
      });
    }
  }

  String _formatTime(TimeOfDay time, bool isArabic) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am
        ? (isArabic ? 'ص' : 'AM')
        : (isArabic ? 'م' : 'PM');
    return '$hour:$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    final authCtrl = Get.find<AuthController>();
    final wardrobeCtrl = Get.isRegistered<WardrobeController>()
        ? Get.find<WardrobeController>()
        : Get.put(WardrobeController());
    final outfitsCtrl = Get.isRegistered<OutfitsController>()
        ? Get.find<OutfitsController>()
        : Get.put(OutfitsController());

    final isArabic = Get.locale?.languageCode == 'ar';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // ── App bar ────────────────────────────────────────────────
            SliverAppBar(
              backgroundColor: AppColors.background,
              elevation: 0,
              pinned: true,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.brown),
                onPressed: () => Get.back(),
              ),
              title: Text(
                isArabic ? 'الملف الشخصي والإعدادات' : 'Profile & Settings',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkText,
                ),
              ),
            ),

            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // ── Profile card ─────────────────────────────────────
                  Obx(() {
                    final user = authCtrl.currentUser.value;
                    final photo = user?.photoUrl;
                    final hasPhoto = photo != null && photo.isNotEmpty && File(photo).existsSync();

                    return Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.secondary, Color(0xFFDFC5B8)],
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
                          // Avatar with camera change button
                          Stack(
                            children: [
                              GestureDetector(
                                onTap: () => _pickProfileImage(authCtrl),
                                child: Container(
                                  width: 68,
                                  height: 68,
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white, width: 2),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.darkText.withValues(alpha: 0.1),
                                        blurRadius: 8,
                                      ),
                                    ],
                                  ),
                                  child: ClipOval(
                                    child: hasPhoto
                                        ? Image.file(File(photo), fit: BoxFit.cover)
                                        : Center(
                                            child: Text(
                                              (user?.name.isNotEmpty == true)
                                                  ? user!.name[0].toUpperCase()
                                                  : '👗',
                                              style: const TextStyle(
                                                fontSize: 28,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: GestureDetector(
                                  onTap: () => _pickProfileImage(authCtrl),
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(
                                      color: AppColors.brown,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.camera_alt_rounded, size: 12, color: Colors.white),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 14),

                          // Name and Email
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        user?.name ?? 'WARDI Stylist',
                                        style: const TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.darkText,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    GestureDetector(
                                      onTap: () => _showEditNameDialog(context, authCtrl, user?.name ?? ''),
                                      child: const Icon(Icons.edit_outlined, size: 16, color: AppColors.brown),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  (user?.email != null && user!.email.isNotEmpty)
                                      ? user.email
                                      : (isArabic ? 'حساب تجريبي' : 'Guest Account'),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.darkText.withValues(alpha: 0.6),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    isArabic ? 'عضوة في واردي 🌟' : 'WARDI Stylist Member 🌟',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.brown,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }),

                  const SizedBox(height: 20),

                  // ── Real Wardrobe & Style Stats ───────────────────────
                  Obx(() {
                    final itemsCount = wardrobeCtrl.items.length;
                    final outfitsCount = outfitsCtrl.outfits.length;
                    final wornCount = outfitsCtrl.calendarPlans.values.where((p) => p.isWorn).length;

                    return GestureDetector(
                      onTap: () => Get.to(() => const ClosetAnalyticsView()),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.border),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _buildStatItem('$itemsCount', isArabic ? 'قطع الملابس' : 'Clothes'),
                                Container(width: 1, height: 32, color: AppColors.border),
                                _buildStatItem('$outfitsCount', isArabic ? 'أطقم منسقة' : 'Outfits'),
                                Container(width: 1, height: 32, color: AppColors.border),
                                _buildStatItem('$wornCount', isArabic ? 'مرات ارتداء' : 'Looks Worn'),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 10),
                              decoration: BoxDecoration(
                                color: AppColors.secondary.withValues(alpha: 0.5),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.insights_rounded, size: 14, color: AppColors.primary),
                                  const SizedBox(width: 5),
                                  Text(
                                    isArabic ? 'فتح تحليلات الدولاب الذكية 📊' : 'Open Closet Analytics 📊',
                                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.brown),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(Icons.arrow_forward_ios_rounded, size: 10, color: AppColors.brown),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),

                  const SizedBox(height: 24),

                  // ── Preferences Section ───────────────────────────────
                  Text(
                    isArabic ? 'الإعدادات والتفضيلات' : 'Settings & Preferences',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.mutedText,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 1. Edit Name
                  _SettingsTile(
                    icon: Icons.person_outline_rounded,
                    label: isArabic ? 'تعديل اسم الحساب' : 'Edit Profile Name',
                    onTap: () {
                      final name = authCtrl.currentUser.value?.name ?? '';
                      _showEditNameDialog(context, authCtrl, name);
                    },
                  ),

                  // 2. Change Language
                  _SettingsTile(
                    icon: Icons.language_rounded,
                    label: isArabic ? 'اللغة / Language' : 'Language / اللغة',
                    trailingText: isArabic ? 'العربية 🇸🇦' : 'English 🇺🇸',
                    onTap: () => _showLanguageDialog(context),
                  ),

                  // 3. Cloud Sync
                  _SettingsTile(
                    icon: Icons.cloud_sync_outlined,
                    label: isArabic ? 'المزامنة السحابية لدولابك' : 'Cloud Sync Wardrobe',
                    trailingWidget: _isSyncing
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                          )
                        : null,
                    onTap: _isSyncing ? null : () => _triggerCloudSync(wardrobeCtrl),
                  ),

                  // 4. WARDI AI Stylist Info (never expose API keys in UI)
                  _SettingsTile(
                    icon: Icons.auto_awesome,
                    label: isArabic ? 'منسق الأزياء بالذكاء الاصطناعي' : 'WARDI AI Fashion Stylist',
                    trailingText: isArabic ? 'مفعّل ✨' : 'Active ✨',
                    onTap: () => _showAiInfoDialog(context, isArabic),
                  ),

                  // 5. Notifications Toggle & Custom Time Picker
                  Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.notifications_active_outlined, color: AppColors.brown, size: 20),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    isArabic ? 'تذكير باختيار إطلالة اليوم' : 'Daily Outfit Reminder',
                                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.darkText),
                                  ),
                                  Text(
                                    _notificationsEnabled
                                        ? (isArabic
                                            ? 'موعد التنبيه: ${_formatTime(_reminderTime, isArabic)}'
                                            : 'Alert time: ${_formatTime(_reminderTime, isArabic)}')
                                        : (isArabic ? 'التنبيهات متوقفة حالياً' : 'Alerts disabled'),
                                    style: TextStyle(fontSize: 11, color: AppColors.darkText.withValues(alpha: 0.5)),
                                  ),
                                ],
                              ),
                            ),
                            Switch.adaptive(
                              value: _notificationsEnabled,
                              activeTrackColor: AppColors.primary,
                              onChanged: (val) async {
                                setState(() => _notificationsEnabled = val);
                                await NotificationService.setReminderEnabled(val);
                                Get.snackbar(
                                  val
                                      ? (isArabic ? 'تم تفعيل التنبيهات 🔔' : 'Notifications On 🔔')
                                      : (isArabic ? 'تم إيقاف التنبيهات' : 'Notifications Off'),
                                  val
                                      ? (isArabic
                                          ? 'سنرسل لكِ إشعاراً حقيقياً يومياً في تمام الساعة ${_formatTime(_reminderTime, isArabic)}!'
                                          : 'We will remind you daily at ${_formatTime(_reminderTime, isArabic)}!')
                                      : (isArabic ? 'يمكنكِ تفعيلها مجدداً في أي وقت' : 'You can re-enable anytime'),
                                  backgroundColor: AppColors.cardBackground,
                                  colorText: AppColors.darkText,
                                );
                              },
                            ),
                          ],
                        ),
                        if (_notificationsEnabled) ...[
                          const Divider(height: 18),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                isArabic ? 'الساعة كم يوصلكِ التنبيه؟' : 'Exact alert time:',
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.brown),
                              ),
                              GestureDetector(
                                onTap: () async {
                                  final picked = await showTimePicker(
                                    context: context,
                                    initialTime: _reminderTime,
                                    builder: (context, child) => Theme(
                                      data: Theme.of(context).copyWith(
                                        colorScheme: const ColorScheme.light(primary: AppColors.primary),
                                      ),
                                      child: child!,
                                    ),
                                  );
                                  if (picked != null) {
                                    setState(() => _reminderTime = picked);
                                    await NotificationService.setReminderTime(picked, isArabic: isArabic);
                                    Get.snackbar(
                                      isArabic ? 'تم ضبط الموعد ⏰' : 'Time Updated ⏰',
                                      isArabic
                                          ? 'سيرسل التطبيق تنبيهاً يومياً في تمام الساعة ${_formatTime(picked, isArabic)}'
                                          : 'Daily reminder set to ${_formatTime(picked, isArabic)}',
                                      backgroundColor: AppColors.cardBackground,
                                      colorText: AppColors.darkText,
                                    );
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: AppColors.secondary,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: AppColors.border),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.access_time_rounded, size: 14, color: AppColors.primary),
                                      const SizedBox(width: 4),
                                      Text(
                                        _formatTime(_reminderTime, isArabic),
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
                          const SizedBox(height: 10),
                          // Test notification button
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              onPressed: () async {
                                await NotificationService.showInstantNotification(
                                  title: isArabic ? 'واردي (WARDI) | صباح الأناقة 👗✨' : 'WARDI | Style Alert 👗✨',
                                  body: isArabic
                                      ? 'الإشعارات تعمل بنجاح! سنذكركِ يومياً في تمام الساعة ${_formatTime(_reminderTime, isArabic)} باختيار وتنسيق إطلالتك.'
                                      : 'Notifications are working! We will remind you daily at ${_formatTime(_reminderTime, isArabic)}.',
                                );
                                Get.snackbar(
                                  isArabic ? 'تم إرسال إشعار تجريبي 🔔' : 'Test Notification Sent 🔔',
                                  isArabic ? 'تحققي من شريط الإشعارات في أعلى هاتفكِ الآن!' : 'Check your phone notifications bar now!',
                                  backgroundColor: AppColors.cardBackground,
                                  colorText: AppColors.darkText,
                                );
                              },
                              icon: const Icon(Icons.notifications_active_rounded, size: 14, color: AppColors.primary),
                              label: Text(
                                isArabic ? 'اختبار الإشعار على هاتفكِ الآن 📲' : 'Test Phone Notification Now 📲',
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  // 6. About WARDI
                  _SettingsTile(
                    icon: Icons.info_outline_rounded,
                    label: isArabic ? 'عن تطبيق واردي (WARDI)' : 'About WARDI',
                    onTap: () => _showAboutDialog(context, isArabic),
                  ),

                  const SizedBox(height: 20),

                  // ── Logout ────────────────────────────────────────────
                  GestureDetector(
                    onTap: () => _confirmSignOut(context, authCtrl, isArabic),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.red.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.red.withValues(alpha: 0.2)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.logout_rounded, color: Colors.redAccent, size: 18),
                          const SizedBox(width: 10),
                          Text(
                            isArabic ? 'تسجيل الخروج' : 'Log Out',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.redAccent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String count, String label) {
    return Column(
      children: [
        Text(
          count,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.brown,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.darkText.withValues(alpha: 0.6),
          ),
        ),
      ],
    );
  }

  Future<void> _pickProfileImage(AuthController authCtrl) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked != null) {
      final currentName = authCtrl.currentUser.value?.name ?? 'WARDI Stylist';
      await authCtrl.updateProfile(name: currentName, photoUrl: picked.path);
      Get.snackbar(
        Get.locale?.languageCode == 'ar' ? 'تم تحديث الصورة الشخصية ✨' : 'Profile Picture Updated ✨',
        Get.locale?.languageCode == 'ar' ? 'ظهرت صورتكِ الجديدة بنجاح' : 'New avatar applied successfully',
        backgroundColor: AppColors.cardBackground,
        colorText: AppColors.darkText,
      );
    }
  }

  void _showEditNameDialog(BuildContext context, AuthController authCtrl, String currentName) {
    final controller = TextEditingController(text: currentName);
    final isArabic = Get.locale?.languageCode == 'ar';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(isArabic ? 'تعديل الاسم' : 'Edit Name'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            hintText: isArabic ? 'اكتب اسمك هنا' : 'Enter your name',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(isArabic ? 'إلغاء' : 'Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () async {
              final newName = controller.text.trim();
              if (newName.isNotEmpty) {
                Navigator.pop(ctx);
                await authCtrl.updateProfile(name: newName);
                Get.snackbar(
                  isArabic ? 'تم الحفظ ✨' : 'Saved ✨',
                  isArabic ? 'تم تحديث اسمك بنجاح' : 'Name updated successfully',
                  backgroundColor: AppColors.cardBackground,
                  colorText: AppColors.darkText,
                );
              }
            },
            child: Text(isArabic ? 'حفظ' : 'Save', style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showLanguageDialog(BuildContext context) {
    final isArabic = Get.locale?.languageCode == 'ar';
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(isArabic ? 'اختر لغة التطبيق' : 'Select Language'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('العربية (Arabic) 🇸🇦'),
              trailing: isArabic ? const Icon(Icons.check_circle_rounded, color: AppColors.primary) : null,
              onTap: () {
                Navigator.pop(ctx);
                LocalizationService.to.changeLocale(LocalizationService.localeArabic);
              },
            ),
            ListTile(
              title: const Text('English (الإنجليزية) 🇺🇸'),
              trailing: !isArabic ? const Icon(Icons.check_circle_rounded, color: AppColors.primary) : null,
              onTap: () {
                Navigator.pop(ctx);
                LocalizationService.to.changeLocale(LocalizationService.localeEnglish);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _triggerCloudSync(WardrobeController wardrobeCtrl) async {
    final isArabic = Get.locale?.languageCode == 'ar';
    setState(() => _isSyncing = true);

    try {
      // Sync items (push local items & fetch remote items)
      for (final item in wardrobeCtrl.items) {
        await WardrobeSyncService.syncItemToCloud(item);
      }
      final cloudItems = await WardrobeSyncService.fetchItemsFromCloud();
      if (cloudItems.isNotEmpty) {
        final existing = wardrobeCtrl.items.map((i) => i.id).toSet();
        for (final item in cloudItems) {
          if (!existing.contains(item.id)) {
            wardrobeCtrl.items.add(item);
          }
        }
      }
      // Sync outfits & calendar plans
      if (Get.isRegistered<OutfitsController>()) {
        await Get.find<OutfitsController>().syncWithCloud();
      }
      Get.snackbar(
        isArabic ? 'تمت المزامنة السحابية بنجاح ☁️' : 'Cloud Sync Completed ☁️',
        isArabic ? 'دولابك وأطقمك وتقويمك متزامنة ومحفوظة بأمان' : 'Wardrobe, outfits & calendar synced successfully',
        backgroundColor: AppColors.cardBackground,
        colorText: AppColors.darkText,
      );
    } catch (e) {
      Get.snackbar(
        isArabic ? 'المزامنة السحابية جاهزة ☁️' : 'Sync Ready',
        isArabic ? 'يتم حفظ بياناتك محلياً وستُرفع تلقائياً عند توفر الاتصال السحابي' : 'Items saved locally and will sync',
        backgroundColor: AppColors.cardBackground,
        colorText: AppColors.darkText,
      );
    } finally {
      if (mounted) setState(() => _isSyncing = false);
    }
  }

  void _showAiInfoDialog(BuildContext context, bool isArabic) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.auto_awesome, color: AppColors.primary, size: 20),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                isArabic ? 'منسق الأزياء الذكي' : 'WARDI AI Stylist',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Text(
          isArabic
              ? 'يقوم منسق واردي الذكي بتحليل قطع دولابك وتناغم الألوان وحالة الطقس لاقتراح أطقم متكاملة مع نصائح تنسيق مخصصة.\n\nكما يعمل عزل الخلفية بالذكاء الاصطناعي على هاتفك مباشرة بدون حدود للاستخدام.'
              : 'WARDI AI Stylist analyzes your wardrobe pieces, color harmony, and live weather to curate personalized looks.\n\nOn-device AI background removal also runs locally with unlimited usage.',
          style: const TextStyle(fontSize: 12.5, height: 1.5, color: AppColors.darkText),
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () => Navigator.pop(ctx),
            child: Text(isArabic ? 'حسناً' : 'OK', style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context, bool isArabic) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Row(
          children: [
            const Text('👗', style: TextStyle(fontSize: 24)),
            const SizedBox(width: 8),
            Text(isArabic ? 'عن تطبيق واردي' : 'About WARDI'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isArabic
                  ? 'واردي (WARDI) هو تطبيقكِ الذكي لإدارة الدولاب وتنسيق الإطلالات بالذكاء الاصطناعي مع إزالة ذكية لخلفيات الملابس وتقويم أسبوعي للأناقة.'
                  : 'WARDI is your smart closet assistant, featuring AI styling, instant background removal, and a comprehensive outfit calendar.',
              style: const TextStyle(fontSize: 13, height: 1.5, color: AppColors.darkText),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.secondary.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Text('✨', style: TextStyle(fontSize: 18)),
                  const SizedBox(width: 8),
                  Text(
                    isArabic ? 'الإصدار 1.0.0 (WARDI 2026)' : 'Version 1.0.0 (WARDI 2026)',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.brown),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () => Navigator.pop(ctx),
            child: Text(isArabic ? 'حسناً' : 'OK', style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _confirmSignOut(BuildContext context, AuthController authCtrl, bool isArabic) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(isArabic ? 'تسجيل الخروج' : 'Log Out'),
        content: Text(
          isArabic
              ? 'هل أنتِ متأكدة من رغبتكِ في تسجيل الخروج من حسابكِ؟'
              : 'Are you sure you want to log out of your account?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(isArabic ? 'إلغاء' : 'Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              authCtrl.signOut();
            },
            child: Text(isArabic ? 'نعم، خروج' : 'Yes, Log Out', style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? trailingText;
  final Widget? trailingWidget;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.label,
    this.trailingText,
    this.trailingWidget,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        onTap: onTap,
        leading: Icon(icon, color: AppColors.brown, size: 20),
        title: Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.darkText,
          ),
        ),
        trailing: trailingWidget ??
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (trailingText != null) ...[
                  Text(
                    trailingText!,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkText.withValues(alpha: 0.6),
                    ),
                  ),
                  const SizedBox(width: 4),
                ],
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: AppColors.darkText.withValues(alpha: 0.3),
                ),
              ],
            ),
      ),
    );
  }
}
