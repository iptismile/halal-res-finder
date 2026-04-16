# HalalFinder — Setup Guide

## Prerequisites
- Flutter 3.x SDK
- Firebase account
- Google Maps API key
- Android Studio / Xcode

---

## 1. Firebase Setup

### Create Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com)
2. Create project: `halalfinder-ethiopia`
3. Enable **Authentication** → Email/Password + Google
4. Enable **Firestore Database** (production mode)
5. Enable **Firebase Storage**

### Connect Flutter to Firebase
```bash
dart pub global activate flutterfire_cli
flutterfire configure --project=halalfinder-ethiopia
```
This generates `lib/firebase_options.dart` automatically.

### Deploy Firestore Rules & Indexes
```bash
firebase deploy --only firestore:rules
firebase deploy --only firestore:indexes
```

---

## 2. Google Maps Setup

### Android
1. Go to [Google Cloud Console](https://console.cloud.google.com)
2. Enable **Maps SDK for Android** and **Maps SDK for iOS**
3. Create API key with restrictions
4. Replace `YOUR_GOOGLE_MAPS_API_KEY` in `android/app/src/main/AndroidManifest.xml`

### iOS
Add to `ios/Runner/AppDelegate.swift`:
```swift
import GoogleMaps
GMSServices.provideAPIKey("YOUR_GOOGLE_MAPS_API_KEY")
```

---

## 3. Install Dependencies
```bash
cd halalfinder
flutter pub get
```

---

## 4. Seed Initial Data

Run this script to populate Firestore with initial restaurants:
```bash
# From Firebase Console > Firestore > Import/Export
# Or use the seed data in RestaurantModel.seedData
```

To seed via code, add this to `main.dart` temporarily:
```dart
// One-time seed
await FirebaseFirestore.instance.runTransaction((tx) async {
  for (final r in RestaurantModel.seedData) {
    final data = r.toFirestore();
    data['isApproved'] = true;
    data['nameLower'] = r.name.toLowerCase();
    await FirebaseFirestore.instance
        .collection('restaurants')
        .doc(r.id)
        .set(data);
  }
});
```

---

## 5. Android Build
```bash
flutter build apk --release
# or
flutter build appbundle --release
```

## 6. iOS Build
```bash
flutter build ios --release
```

---

## 7. Admin Panel

The admin panel is a separate web app. Build it with:
- Firebase Console (manual management)
- Or build a Flutter Web admin dashboard

Admin users: Set `role: 'admin'` in Firestore `users/{uid}` document.

---

## Architecture

```
lib/
├── core/
│   ├── constants/     # App constants, cities
│   ├── di/            # Dependency injection (GetIt)
│   ├── error/         # Failure types
│   ├── localization/  # EN/AM/OM translations
│   ├── router/        # GoRouter navigation
│   └── theme/         # Islamic green + gold theme
│
├── features/
│   ├── auth/          # Firebase Auth (email + Google)
│   ├── restaurants/   # Core restaurant feature
│   ├── map/           # Google Maps integration
│   ├── reviews/       # Ratings & reviews
│   ├── favorites/     # Offline favorites (Hive)
│   ├── search/        # Search & filters
│   ├── profile/       # User profile
│   └── scanner/       # Barcode halal checker
│
└── main.dart
```

Each feature follows **Clean Architecture**:
- `domain/` — entities, repositories (abstract), use cases
- `data/` — models, datasources, repository implementations
- `presentation/` — BLoC, pages, widgets

---

## Cities Focus
- 🏙️ **Dire Dawa** (primary) — lat: 9.5931, lng: 41.8661
- 🌆 **Addis Ababa** — lat: 9.0320, lng: 38.7469
- 🕌 **Harar** — lat: 9.3119, lng: 42.1197

---

## Monetization Setup
- **Sponsored listings**: Set `isSponsored: true` in Firestore
- **Premium subscriptions**: Integrate RevenueCat or in-app purchases
- **Islamic ads**: Integrate AdMob with category filtering

---

## Support
Built for the Muslim community in Ethiopia 🇪🇹
بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ
