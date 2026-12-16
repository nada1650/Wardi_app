import 'package:get/get.dart';
import '../constants/app_strings.dart';

class AppTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
        'en_US': _enUS,
        'ar_SA': _arSA,
      };

  static final Map<String, String> _enUS = {
    // Brand
    AppStrings.appName: 'WARDI',
    AppStrings.appTagline: 'Wear More. Wonder Less',

    // Navigation & Common
    AppStrings.next: 'Next',
    AppStrings.skip: 'Skip',
    AppStrings.getStarted: 'Get Started',
    AppStrings.continueText: 'Continue',
    AppStrings.back: 'Back',
    AppStrings.cancel: 'Cancel',
    AppStrings.save: 'Save',
    AppStrings.exploreAsGuest: 'Explore as Guest',

    // Tabs
    AppStrings.tabHome: 'Home',
    AppStrings.tabWardrobe: 'Closet',
    AppStrings.tabCreate: 'Create',
    AppStrings.tabOutfits: 'Outfits',
    AppStrings.tabAiStylist: 'AI Stylist',
    AppStrings.tabSettings: 'Settings',

    // Language
    AppStrings.language: 'Language',
    AppStrings.arabic: 'العربية',
    AppStrings.english: 'English',
    AppStrings.switchLanguage: 'Switch to العربية',

    // Onboarding
    AppStrings.onboardingTitle1: 'Scan Your Closet',
    AppStrings.onboardingBody1:
        'Snap photos of your clothes. WARDI automatically removes backgrounds and categorizes every piece into your digital wardrobe.',
    AppStrings.onboardingTitle2: 'Your Digital Wardrobe',
    AppStrings.onboardingBody2:
        'Organize tops, bottoms, shoes, and accessories in one beautiful place. Always remember what you own without digging through your closet.',
    AppStrings.onboardingTitle3: 'Smart Outfit Styling',
    AppStrings.onboardingBody3:
        'Effortlessly mix, match, and curate stunning outfits for work, events, or everyday casual. Dress with confidence in seconds.',

    // Login
    AppStrings.loginTitle: 'Welcome Back',
    AppStrings.loginSubtitle: 'Sign in to access your wardrobe & curated looks',
    AppStrings.loginBtn: 'Sign In',
    AppStrings.dontHaveAccount: "Don't have an account?",
    AppStrings.forgotPassword: 'Forgot Password?',
    AppStrings.forgotPasswordSubtitle:
        'Enter your email address and we will send you a link to reset your password.',
    AppStrings.resetPasswordBtn: 'Send Reset Link',
    AppStrings.backToLogin: 'Back to Sign In',
    AppStrings.resetLinkSent: 'Reset link has been sent to your email',

    // Sign Up
    AppStrings.signUpTitle: 'Create Account',
    AppStrings.signUpSubtitle: 'Join WARDI and start building your smart wardrobe',
    AppStrings.signUpBtn: 'Create Account',
    AppStrings.alreadyHaveAccount: 'Already have an account?',
    AppStrings.termsNotice:
        'By signing up, you agree to our Terms of Service & Privacy Policy.',

    // Form Fields
    AppStrings.fullName: 'Full Name',
    AppStrings.fullNameHint: 'e.g. Sarah Mitchell',
    AppStrings.email: 'Email Address',
    AppStrings.emailHint: 'name@example.com',
    AppStrings.password: 'Password',
    AppStrings.passwordHint: 'At least 6 characters',
    AppStrings.confirmPassword: 'Confirm Password',
    AppStrings.confirmPasswordHint: 'Re-enter your password',
    AppStrings.rememberMe: 'Remember me',
    AppStrings.orContinueWith: 'Or continue with',
    AppStrings.googleLogin: 'Continue with Google',
    AppStrings.appleLogin: 'Continue with Apple',

    // Validations & Alerts
    AppStrings.emailRequired: 'Please enter your email',
    AppStrings.invalidEmail: 'Please enter a valid email address',
    AppStrings.passwordRequired: 'Please enter your password',
    AppStrings.passwordTooShort: 'Password must be at least 6 characters',
    AppStrings.passwordsDoNotMatch: 'Passwords do not match',
    AppStrings.nameRequired: 'Please enter your name',
    AppStrings.loginSuccess: 'Welcome back to WARDI!',
    AppStrings.signUpSuccess: 'Account created successfully! Welcome to WARDI.',
    AppStrings.logoutSuccess: 'Logged out successfully',
    AppStrings.guestLoginNotice: 'Exploring as guest. Your closet items will be saved locally.',
    AppStrings.errorOccurred: 'An unexpected error occurred. Please try again.',

    // Home Screen
    AppStrings.homeTitle: 'Home',
    AppStrings.welcomeUser: 'Hello',
    AppStrings.greetingMorning: 'Good morning',
    AppStrings.greetingAfternoon: 'Good afternoon',
    AppStrings.greetingEvening: 'Good evening',
    AppStrings.weatherSunnyWarm: 'Cairo, 22°C • Sunny Autumn',
    AppStrings.todaysLook: "Today's Curated Look",
    AppStrings.todaysLookSubtitle: 'Tailored for pleasant autumn weather',
    AppStrings.wearThisLook: 'I Am Wearing This',
    AppStrings.shuffleLook: 'Shuffle Look',
    AppStrings.styleHarmonyScore: '96% Style Harmony',

    // AI Stylist Callout
    AppStrings.aiStylistCardTitle: 'WARDI AI Stylist',
    AppStrings.aiStylistCardSubtitle: 'Wondering what to wear for an event? Let AI craft your outfit.',
    AppStrings.askAiStylistBtn: 'Style Me for an Event',
    AppStrings.aiStylingPrompt: 'Ask AI Stylist',

    // Weekly Planner
    AppStrings.weeklyPlannerTitle: 'Weekly Outfit Planner',
    AppStrings.weeklyPlannerSubtitle: 'Plan your looks ahead of time',
    AppStrings.viewCalendar: 'Full Calendar',
    AppStrings.planTomorrow: 'Plan Tomorrow',
    AppStrings.noOutfitPlanned: 'No outfit set',
    AppStrings.setOutfit: 'Plan Look',

    // Wardrobe Overview
    AppStrings.wardrobeOverview: 'Wardrobe Snapshot',
    AppStrings.totalPieces: 'Total Pieces',
    AppStrings.categoryTops: 'Tops',
    AppStrings.categoryBottoms: 'Bottoms',
    AppStrings.categoryOuterwear: 'Outerwear',
    AppStrings.categoryShoes: 'Shoes',
    AppStrings.categoryAccessories: 'Accessories',
    AppStrings.totalOutfits: 'Saved Looks',
    AppStrings.viewAllCloset: 'View All Pieces',

    // Create Modal Sheet
    AppStrings.createActionTitle: 'What would you like to create?',
    AppStrings.createActionSubtitle: 'Add clothes or curate new fashion combinations',
    AppStrings.scanItemTitle: 'Scan Closet Item',
    AppStrings.scanItemDesc: 'Take a photo with AI background remover',
    AppStrings.buildOutfitTitle: 'Custom Outfit Builder',
    AppStrings.buildOutfitDesc: 'Mix and match tops, bottoms & shoes freely',
    AppStrings.aiSessionTitle: 'AI Stylist Consultation',
    AppStrings.aiSessionDesc: 'Answer quick questions for the perfect event look',

    // Settings
    AppStrings.profileAndSettings: 'Profile & Settings',
    AppStrings.editProfile: 'Edit Profile',
    AppStrings.notifications: 'Notifications',
    AppStrings.appearance: 'Appearance',
    AppStrings.helpSupport: 'Help & FAQ',
    AppStrings.aboutWARDI: 'About WARDI',
    AppStrings.logout: 'Sign Out',

    // Community
    AppStrings.tabCommunity: 'Community',
    AppStrings.communityTitle: 'Style Community',
    AppStrings.communitySubtitle: 'Share your best looks & get inspired',
    AppStrings.communityPost: 'Post',
    AppStrings.communityLike: 'Love',
    AppStrings.communityComment: 'Comment',
    AppStrings.communityShare: 'Share',
    AppStrings.communityNewPost: 'Share Your Look',
    AppStrings.communityPostHint: 'Tell us about this outfit & occasion...',
    AppStrings.communityNoPostsYet: 'No posts yet',
    AppStrings.communityBeFirst: 'Be the first to share an outfit!',
    AppStrings.communityPostLooks: 'Post Your Look',
    AppStrings.communityOccasionTag: 'Occasion',
    AppStrings.communityTrending: 'Trending',
    AppStrings.communityFollowing: 'Following',
    AppStrings.communityForYou: 'For You',
  };

  static final Map<String, String> _arSA = {
    // Brand
    AppStrings.appName: 'WARDI',
    AppStrings.appTagline: 'لبس أكتر.. حيرة أقل',

    // Navigation & Common
    AppStrings.next: 'التالي',
    AppStrings.skip: 'تخطي',
    AppStrings.getStarted: 'ابدأ الآن',
    AppStrings.continueText: 'متابعة',
    AppStrings.back: 'رجوع',
    AppStrings.cancel: 'إلغاء',
    AppStrings.save: 'حفظ',
    AppStrings.exploreAsGuest: 'الدخول كزائر',

    // Tabs
    AppStrings.tabHome: 'الرئيسية',
    AppStrings.tabWardrobe: 'الدولاب',
    AppStrings.tabCreate: 'إنشاء',
    AppStrings.tabOutfits: 'الأطقم',
    AppStrings.tabAiStylist: 'الستايلست',
    AppStrings.tabSettings: 'الإعدادات',

    // Language
    AppStrings.language: 'اللغة',
    AppStrings.arabic: 'العربية',
    AppStrings.english: 'English',
    AppStrings.switchLanguage: 'التحويل إلى English',

    // Onboarding
    AppStrings.onboardingTitle1: 'امسح دولابك بذكاء',
    AppStrings.onboardingBody1:
        'التقط صوراً لقطع ملابسك وسيقوم WARDI بإزالة الخلفية وتصنيف كل قطعة تلقائياً في دولابك الرقمي.',
    AppStrings.onboardingTitle2: 'دولابك الرقمي في جيبك',
    AppStrings.onboardingBody2:
        'نظّم ملابسك وأحذيتك وإكسسواراتك في مكان واحد أنيق، ولن تنسى أي قطعة تمتلكها بعد اليوم.',
    AppStrings.onboardingTitle3: 'تنسيق أطقم بدون حيرة',
    AppStrings.onboardingBody3:
        'نسّق القطع المتناسقة بسهولة واصنع أطقم جاهزة لكل مناسبة، واختَر إطلالتك اليومية في ثوانٍ.',

    // Login
    AppStrings.loginTitle: 'مرحباً بك مجدداً',
    AppStrings.loginSubtitle: 'سجّل دخولك للوصول إلى دولابك وأطقمك المنسقة',
    AppStrings.loginBtn: 'تسجيل الدخول',
    AppStrings.dontHaveAccount: 'ليس لديك حساب؟',
    AppStrings.forgotPassword: 'نسيت كلمة المرور؟',
    AppStrings.forgotPasswordSubtitle:
        'أدخل بريدك الإلكتروني وسنرسل لك رابطاً لإعادة تعيين كلمة المرور.',
    AppStrings.resetPasswordBtn: 'إرسال رابط التعيين',
    AppStrings.backToLogin: 'العودة لتسجيل الدخول',
    AppStrings.resetLinkSent: 'تم إرسال رابط إعادة التعيين إلى بريدك الإلكتروني',

    // Sign Up
    AppStrings.signUpTitle: 'إنشاء حساب جديد',
    AppStrings.signUpSubtitle: 'انضم إلى WARDI وابدأ بناء دولابك الذكي',
    AppStrings.signUpBtn: 'إنشاء الحساب',
    AppStrings.alreadyHaveAccount: 'لديك حساب بالفعل؟',
    AppStrings.termsNotice:
        'بإنشائك للحساب، فإنك توافق على شروط الخدمة وسياسة الخصوصية الخاصة بنا.',

    // Form Fields
    AppStrings.fullName: 'الاسم بالكامل',
    AppStrings.fullNameHint: 'مثال: سارة أحمد',
    AppStrings.email: 'البريد الإلكتروني',
    AppStrings.emailHint: 'name@example.com',
    AppStrings.password: 'كلمة المرور',
    AppStrings.passwordHint: '6 خانات على الأقل',
    AppStrings.confirmPassword: 'تأكيد كلمة المرور',
    AppStrings.confirmPasswordHint: 'أعد كتابة كلمة المرور',
    AppStrings.rememberMe: 'تذكرني',
    AppStrings.orContinueWith: 'أو المتابعة من خلال',
    AppStrings.googleLogin: 'المتابعة عبر Google',
    AppStrings.appleLogin: 'المتابعة عبر Apple',

    // Validations & Alerts
    AppStrings.emailRequired: 'يرجى إدخال البريد الإلكتروني',
    AppStrings.invalidEmail: 'يرجى إدخال بريد إلكتروني صحيح',
    AppStrings.passwordRequired: 'يرجى إدخال كلمة المرور',
    AppStrings.passwordTooShort: 'كلمة المرور يجب أن لا تقل عن 6 خانات',
    AppStrings.passwordsDoNotMatch: 'كلمتا المرور غير متطابقتين',
    AppStrings.nameRequired: 'يرجى إدخال الاسم',
    AppStrings.loginSuccess: 'أهلاً بك مجدداً في WARDI!',
    AppStrings.signUpSuccess: 'تم إنشاء الحساب بنجاح! أهلاً بك في WARDI.',
    AppStrings.logoutSuccess: 'تم تسجيل الخروج بنجاح',
    AppStrings.guestLoginNotice: 'تم الدخول كزائر، سيتم حفظ القطع محلياً على جهازك.',
    AppStrings.errorOccurred: 'حدث خطأ غير متوقع، يرجى المحاولة مرة أخرى.',

    // Home Screen
    AppStrings.homeTitle: 'الرئيسية',
    AppStrings.welcomeUser: 'أهلاً بك',
    AppStrings.greetingMorning: 'صباح الخير',
    AppStrings.greetingAfternoon: 'مساء الخير',
    AppStrings.greetingEvening: 'مساء النور',
    AppStrings.weatherSunnyWarm: 'القاهرة، 22°م • خريف مشمس ولطيف',
    AppStrings.todaysLook: 'إطلالة اليوم المقترحة',
    AppStrings.todaysLookSubtitle: 'منسقة خصيصاً لطقس خريفي معتدل',
    AppStrings.wearThisLook: 'سأرتدي هذا الطقم',
    AppStrings.shuffleLook: 'اقتراح طقم آخر',
    AppStrings.styleHarmonyScore: 'توافق أنيق 96%',

    // AI Stylist Callout
    AppStrings.aiStylistCardTitle: 'منسق أزياء WARDI الذكي',
    AppStrings.aiStylistCardSubtitle: 'عندك مناسبة ومحتار تلبس إيه؟ دع الـ AI ينسق لك طقماً مثالياً.',
    AppStrings.askAiStylistBtn: 'نسّق لي طقم لمناسبة',
    AppStrings.aiStylingPrompt: 'اسأل الستايلست الذكي',

    // Weekly Planner
    AppStrings.weeklyPlannerTitle: 'مخطط إطلالات الأسبوع',
    AppStrings.weeklyPlannerSubtitle: 'جهّز إطلالاتك للأيام القادمة بدون تفكير',
    AppStrings.viewCalendar: 'التقويم الكامل',
    AppStrings.planTomorrow: 'تخطيط طقم الغد',
    AppStrings.noOutfitPlanned: 'لم يُحدد طقم بعد',
    AppStrings.setOutfit: 'تحديد طقم',

    // Wardrobe Overview
    AppStrings.wardrobeOverview: 'ملخص دولابك',
    AppStrings.totalPieces: 'إجمالي القطع',
    AppStrings.categoryTops: 'علوي',
    AppStrings.categoryBottoms: 'سفلي',
    AppStrings.categoryOuterwear: 'معاطف',
    AppStrings.categoryShoes: 'أحذية',
    AppStrings.categoryAccessories: 'إكسسوارات',
    AppStrings.totalOutfits: 'أطقم جاهزة',
    AppStrings.viewAllCloset: 'عرض كل القطع',

    // Create Modal Sheet
    AppStrings.createActionTitle: 'ماذا تريد أن تفعل اليوم؟',
    AppStrings.createActionSubtitle: 'أضف ملابس جديدة أو صمم إطلالات مبتكرة',
    AppStrings.scanItemTitle: 'مسح قطعة جديدة في الدولاب',
    AppStrings.scanItemDesc: 'التقاط صورة مع إزالة الخلفية والتصنيف التلقائي',
    AppStrings.buildOutfitTitle: 'تنسيق طقم يدوي حر',
    AppStrings.buildOutfitDesc: 'اختر القطع من دولابك وركب طقمك بنفسك',
    AppStrings.aiSessionTitle: 'استشارة الستايلست الذكي AI',
    AppStrings.aiSessionDesc: 'أجب على أسئلة سريعة لاقتراح طقم مناسب لحدث معين',

    // Settings
    AppStrings.profileAndSettings: 'الملف الشخصي والإعدادات',
    AppStrings.editProfile: 'تعديل البيانات',
    AppStrings.notifications: 'الإشعارات والتذكيرات',
    AppStrings.appearance: 'المظهر والسمة',
    AppStrings.helpSupport: 'المساعدة والأسئلة الشائعة',
    AppStrings.aboutWARDI: 'عن WARDI',
    AppStrings.logout: 'تسجيل الخروج',

    // Community
    AppStrings.tabCommunity: 'المجتمع',
    AppStrings.communityTitle: 'مجتمع الستايل',
    AppStrings.communitySubtitle: 'شارك أحلى إطلالاتك وخذ إلهامك من الآخرين',
    AppStrings.communityPost: 'نشر',
    AppStrings.communityLike: 'إعجاب',
    AppStrings.communityComment: 'تعليق',
    AppStrings.communityShare: 'مشاركة',
    AppStrings.communityNewPost: 'شارك إطلالتك',
    AppStrings.communityPostHint: 'احكيلنا عن الطقم ده والمناسبة...',
    AppStrings.communityNoPostsYet: 'لا يوجد منشورات بعد',
    AppStrings.communityBeFirst: 'كن أول من يشارك إطلالته!',
    AppStrings.communityPostLooks: 'انشر إطلالتك',
    AppStrings.communityOccasionTag: 'المناسبة',
    AppStrings.communityTrending: 'الأكثر تفاعلاً',
    AppStrings.communityFollowing: 'المتابَعون',
    AppStrings.communityForYou: 'مقترح لك',
  };
}
