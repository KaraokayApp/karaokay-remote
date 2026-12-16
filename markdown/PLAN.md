# Application Architecture & Development Plan

## 📌 Project Overview
A responsive cross-platform Karaoke Remote app built using Flutter with MVVM architecture, Firebase Firestore backend, and support for multi-device form factors (iOS, Android, Tablets, Foldables).

---

## 🏗️ Architecture & Folder Structure (MVVM)

```
lib/
├── core/
│   ├── constants/       # App constants (strings, assets, colors, keys)
│   ├── theme/           # App colors, typography, Material 3 themes
│   └── utils/           # Responsive breakpoints, helpers, formatters
├── data/
│   ├── models/          # Data models (e.g., QueueItem, UserProfile)
│   ├── repositories/    # Firebase & Local data repositories
│   └── services/        # Firebase Auth, Firestore, AdMob services
├── viewmodels/          # MVVM ViewModels / Notifiers (State management)
│   ├── queue_viewmodel.dart
│   ├── browse_viewmodel.dart
│   ├── settings_viewmodel.dart
│   └── auth_viewmodel.dart
├── views/               # UI Screens
│   ├── main_navigation_view.dart  # Root scaffold with bottom nav bar
│   ├── queue/           # Queue screen & list items
│   ├── browse/          # Browse screen (Empty placeholder)
│   └── settings/        # Settings screen
└── widgets/             # Reusable UI Components
    ├── responsive_layout.dart
    ├── custom_bottom_nav_bar.dart
    ├── queue_item_card.dart
    └── native_ad_placeholder.dart
```

---

## 📱 Navigation & Bottom Navigation Bar Specification

The navigation bar consists of **3 items**:

1. **Queue Page** (Left item - `Icons.queue_music`)
   - **UI**: Interactive list of karaoke queue items.
   - **Item Details**: Video Thumbnail, Song Title, Channel Title, Duration.
   - **Floating Action Button (FAB)**: Default position at the **bottom-right corner**.
   - **State**: Mock dummy items initially, hooked up to Firestore ViewModel.

2. **Browse Page** (Center item - **Logo** from `assets/images/logo.png`)
   - **UI**: Displayed as a custom prominent center action/icon in the bottom navigation bar.
   - **Content**: Empty state page placeholder for future browse capabilities.

3. **Settings Page** (Right item - `Icons.settings`)
   - **UI**: List of app settings and user account actions.
   - **Features**:
     - Optional Google Sign-In / Account Status.
     - Share App (`share_plus`).
     - Review App (`in_app_review`).
     - Privacy Policy (Webview/URL launcher).
     - Logout (for signed-in users).
     - Delete Account option.

---

## 🔐 Authentication & Database Architecture

- **Optional Auth**: Guest/Anonymous access allowed by default via Firebase Anonymous Auth.
- **Google Sign-In**: Optional upgrade path for user profiles.
- **Firestore Schema**:
  - `queues/{queueId}/items`:
    - `id`: String
    - `title`: String
    - `channelTitle`: String
    - `thumbnailUrl`: String
    - `duration`: String / Int (seconds)
    - `addedAt`: Timestamp
    - `addedBy`: String (User ID)

---

## 📐 Responsive & Multi-Device Strategy

- **Breakpoints**:
  - **Mobile / Folded**: Width < 600dp
  - **Tablet / Unfolded Foldable / iPad**: Width >= 600dp
- **Adaptive Layout**:
  - Center constraints on wide screens (`ConstrainedBox` / max width bounds).
  - Flexible grid / list view scaling for video thumbnails.
  - Safe area & hinge-aware layout adjustments for foldable devices.

---

## 🎨 Modern Design & Animations

- **Material 3 UI System**: Custom dark & light theme palettes.
- **Animations**:
  - Animated PageSwitcher between bottom nav tabs.
  - Smooth list item slide/fade animations.
  - Custom splash animation or scaled logo transition.

---

## 📢 AdMob Preparation (Native Advanced Ads)

- Modular `NativeAdPlaceholder` widget structure in list streams to seamlessly inject native ads without breaking list scrolling or ViewModel state.

---

## 🗓️ Implementation Roadmap

- [ ] **Phase 1: Project Setup & MVVM Architecture**
  - Add required Flutter dependencies (`provider`/`flutter_bloc`, `firebase_core`, `cloud_firestore`, `firebase_auth`, `google_sign_in`, `share_plus`, `url_launcher`).
  - Configure `assets/images/logo.png` in `pubspec.yaml`.
  - Set up base theme, color schemes, and responsive utilities.

- [ ] **Phase 2: Navigation & Core Screens**
  - Implement `MainNavigationView` with custom 3-item bottom bar & central logo button (`assets/images/logo.png`).
  - Implement `QueueView` with dummy list data (Thumbnail, Title, Channel, Duration) and FAB at bottom-right.
  - Implement `BrowseView` (empty state UI).
  - Implement `SettingsView` (Share, Review, Privacy Policy, Optional Sign-In/Logout, Delete Account).

- [ ] **Phase 3: MVVM State & Dummy Data Integration**
  - Create `QueueViewModel` with dummy data and state stream.
  - Create `SettingsViewModel` and `AuthViewModel`.

- [ ] **Phase 4: Responsive Design & Polish**
  - Test and adjust layouts for phones, tablets (iPad/Android), and foldables.
  - Add list load animations, page transition effects, and tab selection feedback.

- [ ] **Phase 5: Firebase & Auth Integration**
  - Connect Firestore to `QueueViewModel`.
  - Implement Anonymous Auth & optional Google Sign-In.

- [ ] **Phase 6: AdMob Native Advanced Preparation**
  - Add AdMob placeholder slots and unit hooks.
