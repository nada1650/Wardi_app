<div align="center">

# WARDI (وردي)

**Wear More. Wonder Less**

A smart digital wardrobe & AI outfit styling Flutter application with on-device background removal, weather-aware outfit planning, closet analytics, cloud sync, and full Arabic / English bilingual support.

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-%5E3.13.5-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![State Management](https://img.shields.io/badge/State-GetX-8A2BE2)](https://pub.dev/packages/get)
[![Firebase](https://img.shields.io/badge/Backend-Firebase-FFCA28?logo=firebase&logoColor=black)](https://firebase.google.com)
[![Gemini AI](https://img.shields.io/badge/AI-Gemini%202.5%20Flash-4285F4?logo=googlegemini&logoColor=white)](https://ai.google.dev)

</div>

---

## Overview

**WARDI** helps you digitize your closet, remove photo backgrounds right on your device, coordinate outfits with an AI stylist, track what you wear on a weekly calendar, and get live weather-based styling hints.

The app is built with **Flutter** and **GetX**, combining a clean layered architecture with an **offline-first** approach (local persistence via `shared_preferences` plus optional cloud sync through Firebase).

---

## Screenshots

<table>
  <tr>
    <td align="center"><b>Home</b></td>
    <td align="center"><b>Wardrobe</b></td>
    <td align="center"><b>AI Stylist</b></td>
  </tr>
  <tr>
    <td align="center"><img src="screenshots/home.png" alt="Home Screen" width="220" /></td>
    <td align="center"><img src="screenshots/wardrobe.png" alt="Wardrobe Screen" width="220" /></td>
    <td align="center"><img src="screenshots/ai_stylist.png" alt="AI Stylist" width="220" /></td>
  </tr>
  <tr>
    <td align="center"><b>Background Editor</b></td>
    <td align="center"><b>Outfits & Calendar</b></td>
    <td align="center"><b>Closet Analytics</b></td>
  </tr>
  <tr>
    <td align="center"><img src="screenshots/editor.png" alt="Item Image Editor" width="220" /></td>
    <td align="center"><img src="screenshots/outfits.png" alt="Outfits & Calendar" width="220" /></td>
    <td align="center"><img src="screenshots/analytics.png" alt="Closet Analytics" width="220" /></td>
  </tr>
</table>

---

## Features

- **Digital Wardrobe Management**
  - Organize clothing items across 8 categories:
    - Tops & Shirts, Pants & Skirts, Suits & Blazers, Coats & Jackets, Hijabs & Scarves, Shoes, Accessories, and Bags.
  - Store item metadata including name, category, color tag, and brand.
- **On-Device AI Background Removal & Item Editor**
  - Automatic subject segmentation powered by `native_cutout` (Google ML Kit Subject Segmentation on Android / Apple Vision on iOS) — no cloud API key required.
  - Built-in manual image editor (`ItemImageEditorView`) with **Eraser** and **Restore** brush strokes, image rotation, and preview backdrops (`checker`, `white`, `neutral`).
- **AI Outfit Stylist (`gemini-2.5-flash`)**
  - Generates coordinated outfits tailored to occasion, season, live weather context, an optional pinned piece, and hijab-inclusive preferences.
  - Automatically falls back to a built-in local heuristic styling engine when offline or when no Gemini API key is configured.
- **Live Weather & Style Hints**
  - Uses `geolocator` and the OpenWeatherMap API to display local temperature, conditions, season, and clothing suggestions.
- **Outfit Builder & Weekly Calendar Planner**
  - Create custom outfits from your closet, explore **Today's Look** with a style harmony score, and schedule outfits onto your calendar.
- **Closet Analytics**
  - Tracks total pieces, saved outfits, and per-item wear counts across planned days.
- **Daily Outfit Reminders**
  - Configurable local daily notifications (`flutter_local_notifications` + `timezone`) tailored to your device's local timezone.
- **Authentication & Cloud Sync**
  - Email/Password and Google Sign-In via Firebase Auth, plus **Explore as Guest** mode.
  - Syncs wardrobe metadata and transparent cutout images to **Cloud Firestore** and **Firebase Storage**.
- **Bilingual (Arabic & English)**
  - Instant switching between Arabic (`ar_SA`, RTL) and English (`en_US`, LTR) powered by GetX Translations.
- **WARDI Community** *(Coming Soon)*
  - Dedicated community tab previewing upcoming outfit sharing and social discovery features.

---

## Tech Stack

| Layer | Technologies |
| :--- | :--- |
| **Framework** | Flutter (Dart `^3.13.5`) |
| **State, DI, Routing & i18n** | `get`, `google_fonts`, `flutter_svg` |
| **Authentication & Cloud** | `firebase_core`, `firebase_auth`, `google_sign_in`, `cloud_firestore`, `firebase_storage` |
| **AI & Image Processing** | Google Gemini API (`gemini-2.5-flash`), `native_cutout`, `image`, `image_picker`, `path_provider` |
| **Weather & Location** | `geolocator`, `http` (OpenWeatherMap API) |
| **Storage & Notifications** | `shared_preferences`, `flutter_local_notifications`, `timezone` |

---

## Project Structure

```text
lib/
├── core/
│   ├── constants/        # Colors, dimensions, string keys, asset refs, API keys (gitignored)
│   ├── localization/     # GetX translations (en_US / ar_SA) & localization service
│   ├── routes/           # AppRoutes & AppPages navigation setup
│   ├── services/         # Firebase, Gemini Stylist, Weather, BG Removal, Notifications, Sync, Storage
│   ├── theme/            # Light theme configuration
│   └── utils/            # Validators & custom snackbar helpers
├── data/
│   ├── datasources/      # Local & remote auth datasources
│   ├── models/           # UserModel
│   └── repositories/     # AuthRepositoryImpl
├── domain/
│   ├── entities/         # UserEntity
│   ├── repositories/     # AuthRepository contract
│   └── usecases/         # Login, Signup, Logout, ResetPassword, GetCurrentUser
├── presentation/
│   ├── bindings/         # GetX dependency bindings
│   ├── controllers/      # Splash, Onboarding, Auth, MainNav, Home, Wardrobe, Outfits
│   ├── views/            # Splash, Onboarding, Auth, MainNav, Home, Wardrobe, Outfits, Analytics, Community, Settings
│   └── widgets/          # Shared UI components (AppLogo, CustomButton)
├── firebase_options.dart # Generated via FlutterFire CLI (gitignored)
└── main.dart             # App entry point & service initialization
```

---

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (with Dart `^3.13.5`)
- Android Studio / Xcode (for mobile builds)
- A Firebase project (optional — the app gracefully runs locally if Firebase is not configured)

### 1. Clone the Repository

```bash
git clone https://github.com/nada1650/Wardi_app.git
cd Wardi_app
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Configure API Keys (Gitignored)

Create `lib/core/constants/api_keys.dart` (this file is excluded from version control via `.gitignore`):

```dart
class ApiKeys {
  ApiKeys._();

  // On-device AI (ML Kit / Apple Vision) is used automatically for background removal.
  static const String removeBgApiKey = '';

  // Optional: OpenWeatherMap API key (https://openweathermap.org/api)
  static const String openWeatherApiKey = 'YOUR_OPENWEATHERMAP_API_KEY';

  // Optional: Google Gemini API key (https://aistudio.google.com/app/apikey)
  // If left empty, WARDI uses its local styling engine automatically.
  static const String geminiApiKey = 'YOUR_GEMINI_API_KEY';
}
```

### 4. Configure Firebase (Optional for Cloud Auth & Sync)

1. Install and run the [FlutterFire CLI](https://firebase.flutter.dev/docs/cli/):
   ```bash
   flutterfire configure
   ```
   This generates `lib/firebase_options.dart` (also gitignored).
2. Place your platform config files where required (`android/app/google-services.json` for Android, `GoogleService-Info.plist` for iOS).
3. Enable **Email/Password** and **Google** sign-in in Firebase Authentication, along with **Cloud Firestore** and **Firebase Storage**.

### 5. Run the App

```bash
flutter run
```

---

## Testing

```bash
flutter test
```

---

## Author

Developed by **Nada** — [@nada1650](https://github.com/nada1650)
