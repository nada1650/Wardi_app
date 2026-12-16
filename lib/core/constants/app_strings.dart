/// String keys used across the app and localized via GetX Translations.
class AppStrings {
  AppStrings._();

  // General & Brand
  static const String appName = 'app_name';
  static const String appTagline = 'app_tagline';

  // Navigation & Common
  static const String next = 'next';
  static const String skip = 'skip';
  static const String getStarted = 'get_started';
  static const String continueText = 'continue_text';
  static const String back = 'back';
  static const String cancel = 'cancel';
  static const String save = 'save';
  static const String exploreAsGuest = 'explore_as_guest';

  // Navigation Tabs
  static const String tabHome = 'tab_home';
  static const String tabWardrobe = 'tab_wardrobe';
  static const String tabCreate = 'tab_create';
  static const String tabOutfits = 'tab_outfits';
  static const String tabAiStylist = 'tab_ai_stylist';
  static const String tabSettings = 'tab_settings';

  // Language
  static const String language = 'language';
  static const String arabic = 'arabic';
  static const String english = 'english';
  static const String switchLanguage = 'switch_language';

  // Onboarding
  static const String onboardingTitle1 = 'onboarding_title_1';
  static const String onboardingBody1 = 'onboarding_body_1';
  static const String onboardingTitle2 = 'onboarding_title_2';
  static const String onboardingBody2 = 'onboarding_body_2';
  static const String onboardingTitle3 = 'onboarding_title_3';
  static const String onboardingBody3 = 'onboarding_body_3';

  // Auth - Login
  static const String loginTitle = 'login_title';
  static const String loginSubtitle = 'login_subtitle';
  static const String loginBtn = 'login_btn';
  static const String dontHaveAccount = 'dont_have_account';
  static const String forgotPassword = 'forgot_password';
  static const String forgotPasswordSubtitle = 'forgot_password_subtitle';
  static const String resetPasswordBtn = 'reset_password_btn';
  static const String backToLogin = 'back_to_login';
  static const String resetLinkSent = 'reset_link_sent';

  // Auth - Sign Up
  static const String signUpTitle = 'sign_up_title';
  static const String signUpSubtitle = 'sign_up_subtitle';
  static const String signUpBtn = 'sign_up_btn';
  static const String alreadyHaveAccount = 'already_have_account';
  static const String termsNotice = 'terms_notice';

  // Form Fields & Labels
  static const String fullName = 'full_name';
  static const String fullNameHint = 'full_name_hint';
  static const String email = 'email';
  static const String emailHint = 'email_hint';
  static const String password = 'password';
  static const String passwordHint = 'password_hint';
  static const String confirmPassword = 'confirm_password';
  static const String confirmPasswordHint = 'confirm_password_hint';
  static const String rememberMe = 'remember_me';
  static const String orContinueWith = 'or_continue_with';
  static const String googleLogin = 'google_login';
  static const String appleLogin = 'apple_login';

  // Validations & Errors
  static const String emailRequired = 'email_required';
  static const String invalidEmail = 'invalid_email';
  static const String passwordRequired = 'password_required';
  static const String passwordTooShort = 'password_too_short';
  static const String passwordsDoNotMatch = 'passwords_do_not_match';
  static const String nameRequired = 'name_required';
  static const String loginSuccess = 'login_success';
  static const String signUpSuccess = 'sign_up_success';
  static const String logoutSuccess = 'logout_success';
  static const String guestLoginNotice = 'guest_login_notice';
  static const String errorOccurred = 'error_occurred';

  // Home Screen Elements
  static const String homeTitle = 'home_title';
  static const String welcomeUser = 'welcome_user';
  static const String greetingMorning = 'greeting_morning';
  static const String greetingAfternoon = 'greeting_afternoon';
  static const String greetingEvening = 'greeting_evening';
  static const String weatherSunnyWarm = 'weather_sunny_warm';
  static const String todaysLook = 'todays_look';
  static const String todaysLookSubtitle = 'todays_look_subtitle';
  static const String wearThisLook = 'wear_this_look';
  static const String shuffleLook = 'shuffle_look';
  static const String styleHarmonyScore = 'style_harmony_score';

  // AI Stylist Callout
  static const String aiStylistCardTitle = 'ai_stylist_card_title';
  static const String aiStylistCardSubtitle = 'ai_stylist_card_subtitle';
  static const String askAiStylistBtn = 'ask_ai_stylist_btn';
  static const String aiStylingPrompt = 'ai_styling_prompt';

  // Weekly Planner
  static const String weeklyPlannerTitle = 'weekly_planner_title';
  static const String weeklyPlannerSubtitle = 'weekly_planner_subtitle';
  static const String viewCalendar = 'view_calendar';
  static const String planTomorrow = 'plan_tomorrow';
  static const String noOutfitPlanned = 'no_outfit_planned';
  static const String setOutfit = 'set_outfit';

  // Wardrobe Overview
  static const String wardrobeOverview = 'wardrobe_overview';
  static const String totalPieces = 'total_pieces';
  static const String categoryTops = 'category_tops';
  static const String categoryBottoms = 'category_bottoms';
  static const String categoryOuterwear = 'category_outerwear';
  static const String categoryShoes = 'category_shoes';
  static const String categoryAccessories = 'category_accessories';
  static const String totalOutfits = 'total_outfits';
  static const String viewAllCloset = 'view_all_closet';

  // Create Modal Sheet
  static const String createActionTitle = 'create_action_title';
  static const String createActionSubtitle = 'create_action_subtitle';
  static const String scanItemTitle = 'scan_item_title';
  static const String scanItemDesc = 'scan_item_desc';
  static const String buildOutfitTitle = 'build_outfit_title';
  static const String buildOutfitDesc = 'build_outfit_desc';
  static const String aiSessionTitle = 'ai_session_title';
  static const String aiSessionDesc = 'ai_session_desc';

  // Profile & Settings
  static const String profileAndSettings = 'profile_and_settings';
  static const String editProfile = 'edit_profile';
  static const String notifications = 'notifications';
  static const String appearance = 'appearance';
  static const String helpSupport = 'help_support';
  static const String aboutWARDI = 'about_WARDI';
  static const String logout = 'logout';

  // Community Tab
  static const String tabCommunity = 'tab_community';
  static const String communityTitle = 'community_title';
  static const String communitySubtitle = 'community_subtitle';
  static const String communityPost = 'community_post';
  static const String communityLike = 'community_like';
  static const String communityComment = 'community_comment';
  static const String communityShare = 'community_share';
  static const String communityNewPost = 'community_new_post';
  static const String communityPostHint = 'community_post_hint';
  static const String communityNoPostsYet = 'community_no_posts_yet';
  static const String communityBeFirst = 'community_be_first';
  static const String communityPostLooks = 'community_post_looks';
  static const String communityOccasionTag = 'community_occasion_tag';
  static const String communityTrending = 'community_trending';
  static const String communityFollowing = 'community_following';
  static const String communityForYou = 'community_for_you';
}
