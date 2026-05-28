# LokálPro 🔧

Foodora-szerű helyi szakemberkereső applikáció — **UI prototípus**, kattintható demóra optimalizálva.
Minden adat in-memory mock, nincs valódi backend.

---

## ⚡ Gyors start

### Előfeltételek

- [Flutter 3.24+](https://docs.flutter.dev/get-started/install) (stabil channel)
- Dart 3.5+
- Android Studio / Xcode (platform buildekhez)

### 1. Függőségek telepítése

```bash
cd lokalpro
flutter pub get
```

### 2. Futtatás (fejlesztés)

```bash
flutter run
```

---

## 🗺 Google Maps API Key beállítása

A térkép funkciókhoz saját API key szükséges. Mock key-jel az app fut, de a térkép nem jelenik meg.

### API key beszerzése

1. Menj a [Google Cloud Console](https://console.cloud.google.com/)-ra
2. Hozz létre új projektet (vagy válassz meglévőt)
3. Engedélyezd: **Maps SDK for Android** + **Maps SDK for iOS**
4. Credentials → Create Credentials → API Key
5. (Opcionális) Korlátozd az API key-t az app bundle ID-jára

### Beállítás 3 helyen

**1. `lib/config/api_keys.dart`**
```dart
static const String googleMaps = 'AIzaSy...'; // ide írd a kulcsodat
```

**2. `android/app/build.gradle`** — a `defaultConfig` blokkban:
```groovy
manifestPlaceholders['MAPS_API_KEY'] = 'AIzaSy...'
```

**3. `ios/Runner/AppDelegate.swift`:**
```swift
GMSServices.provideAPIKey("AIzaSy...")
```

---

## 📱 Demo flow (3-4 perces bemutató)

### Ügyfél nézet

1. **Indítás** → „Szakembert keresek" kártya
2. **Lokáció** → „Engedélyezem" gomb
3. **Home** → Kategóriák, közelben lévő szakemberek
4. **„Most kell segítség"** → Leírás írása → „Szakember keresése"
5. **~5 mp** → Automatikusan: „Kovács Béla elfogadta!" ✅
6. **Tracking** → A szakember pin valóban mozog a térképen ⬅ **demo wow-pillanat**
7. **Chat** → Üzenet küldése → automatikus válasz érkezik

### Szakember nézet

1. **Profil váltás** → Profil fül → „Szerep váltása"
2. **„Szakember vagyok"** → Szakember home
3. **Demo FAB** (🎭 ikon) → Bejövő kérés bottom sheet jelenik meg
4. **Visszaszámláló** (30 mp) → 3 opció: Elfogad / Másik idő / Elutasít
5. **„Elfogadom most"** → Aktív munka képernyő térképpel
6. **Státusz gombok** → Megérkezett → Folyamatban → Kész

> ℹ️ A demo FAB csak **debug módban** látható (`kDebugMode`).

---

## 🏗 Build — Google Play (`.aab`)

### 1. Keystore generálás (egyszeri lépés)

```bash
keytool -genkey -v \
  -keystore ~/lokalpro-release.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias lokalpro
```

### 2. `android/key.properties` létrehozása

```properties
storePassword=<a keystore jelszavad>
keyPassword=<a key jelszavad>
keyAlias=lokalpro
storeFile=<teljes elérési út>/lokalpro-release.jks
```

### 3. `android/app/build.gradle` frissítése

A fájlban lévő kommentelt `signingConfigs` blokkot kommenteld vissza és töltsd ki.

### 4. Build

```bash
flutter build appbundle --release
# Output: build/app/outputs/bundle/release/app-release.aab
```

Töltsd fel a [Google Play Console](https://play.google.com/console)-ra.

---

## 🍎 Build — App Store (`.ipa`)

### 1. Bundle ID beállítása

Xcode-ban: `Runner` target → General → Bundle Identifier: `com.lokalpro.app`

### 2. Signing beállítása

Xcode → Signing & Capabilities → Team kiválasztása (Apple Developer Program szükséges)

### 3. Release build

```bash
flutter build ios --release
```

Majd Xcode-ban: **Product → Archive → Distribute App → App Store Connect**

---

## 📁 Projekt struktúra

```
lib/
  main.dart                     # Belépési pont
  config/api_keys.dart          # API kulcsok
  theme/                        # Színek, tipográfia, téma
  router/app_router.dart        # go_router konfiguráció
  models/                       # Adatmodellek
  data/                         # Mock adatok (20+ szakember, stb.)
  providers/                    # Riverpod state management
  features/
    onboarding/                 # Role select, location permission
    customer/                   # Ügyfél flow (home, kérés, tracking)
    professional/               # Szakember flow (home, foglalások)
    shared/                     # Chat, profil, értesítések
  widgets/                      # Újrafelhasználható komponensek
```

---

## 🔧 Tech Stack

| Csomag | Verzió | Használat |
|--------|--------|-----------|
| `flutter_riverpod` | ^2.5.1 | State management |
| `go_router` | ^14.2.0 | Navigáció |
| `google_maps_flutter` | ^2.7.0 | Térkép |
| `google_fonts` | ^6.2.1 | Inter font |
| `flutter_animate` | ^4.5.0 | Animációk |
| `shimmer` | ^3.0.0 | Loading skeleton |
| `table_calendar` | ^3.1.0 | Naptár nézet |
| `fl_chart` | ^0.68.0 | Bevételi grafikon |
| `cached_network_image` | ^3.3.1 | Képek cache-elése |
| `lottie` | ^3.1.2 | Animált illusztrációk |

---

## ⚙️ Hibaelhárítás

**`flutter pub get` hibák:**
```bash
flutter clean
flutter pub get
```

**Android build hiba (Gradle):**
```bash
cd android && ./gradlew clean
```

**iOS CocoaPods hiba:**
```bash
cd ios && pod install --repo-update
```

**Google Maps nem jelenik meg:**
→ Ellenőrizd a 3 helyen beállított API key-t (lásd fent)

---

## 📄 Licenc

MIT — szabad felhasználás, módosítás, demo céljára.

<!-- test push: 2026-05-28 -->
