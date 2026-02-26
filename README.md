# 📍 Favourite Places

A clean Flutter app to save memorable places with a photo and exact location,  
backed by on-device persistence and Google Maps integrations.

The project combines **camera input + location services + reverse geocoding + SQLite**,  
so each saved place includes title, image, coordinates, and a readable address.

---

## ✨ Features

- 📸 Capture place photos using device camera (`image_picker`)  
- 🧭 Pick location from current GPS or directly on an interactive map  
- 🗺️ Show static map preview for selected location  
- 🏷️ Convert coordinates to address via Google Geocoding API  
- 💾 Persist places locally with SQLite (`sqflite`)  
- 🗂️ Store copied image files in app documents directory  
- 🧠 State management with Riverpod `StateNotifier`  
- 🧹 Remove places with swipe-to-delete (`Dismissible`)  
- ⏳ Load saved places on app start with loading state handling  
- 🌙 Dark-themed Material 3 UI with Google Fonts  

---

## 🧠 Architecture & Design Decisions

- **🗃️ Typed domain model**
  - `Place` stores `id`, `title`, `image`, and `PlaceLocation`  
  - `PlaceLocation` encapsulates `latitude`, `longitude`, and `address`  

- **🧭 Riverpod-driven state management**
  - `UserPlacesNotifier` owns app state (`List<Place>`)  
  - Exposes focused actions: `loadPlaces()`, `addPlace()`, `removePlace()`  

- **💽 Local-first persistence**
  - SQLite DB: `places.db`  
  - Table: `user_places(id, title, image, lat, lng, address)`  
  - Persisted place rows are mapped back into typed `Place` objects  

- **🖼️ Safe image persistence flow**
  - Camera image is copied into app documents directory (`path_provider`)  
  - SQLite stores only the image path, not binary blobs  

- **🌍 Location and map flow**
  - `LocationInput` supports:
    - current GPS via `location`
    - manual pick via `MapScreen` + `GoogleMap` tap  
  - Selected coordinates are reverse-geocoded using HTTP API call  
  - Static map URL is rendered for preview and detail avatar  

- **⚙️ Async startup pattern**
  - `PlacesScreen` triggers `loadPlaces()` in `initState`  
  - `FutureBuilder` cleanly handles loading vs loaded UI  

---

## 🛠️ Tech Stack

- 📱 Flutter (Material 3)
- 🎯 Dart
- 🌊 Riverpod (`flutter_riverpod`)
- 🗺️ Google Maps Flutter (`google_maps_flutter`)
- 📍 Location (`location`)
- 🌐 HTTP (`http`)
- 📸 Camera/Image Picker (`image_picker`)
- 💾 SQLite (`sqflite`)
- 📂 File/path utilities (`path`, `path_provider`)
- 🔑 UUID (`uuid`)

---

## 🔐 Maps API Setup

This app uses Google APIs for map rendering and reverse geocoding.

1. Create an API key in Google Cloud Console and enable:
   - Maps SDK for Android  
   - Maps Static API  
   - Geocoding API  

2. Add your Dart-side API key in `android/local.properties`:

```properties
MAPS_API_KEY=YOUR_GOOGLE_MAPS_API_KEY
```

3. Pass the key at runtime:

```bash
flutter run --dart-define=MAPS_API_KEY=YOUR_GOOGLE_MAPS_API_KEY
```

4. Ensure `local.properties` stays ignored by git.

---

## ▶️ Run Locally

```bash
flutter pub get
flutter run --dart-define=MAPS_API_KEY=YOUR_GOOGLE_MAPS_API_KEY
```

---

## 🖼️ Screenshots

| Home Screen | Add Place Screen |
|---|---|
| ![](screenshots/screenshot-1.jpg) | ![](screenshots/screenshot-2.jpg) |

| Location Picker (Map) | Place Detail Screen |
|---|---|
| ![](screenshots/screenshot-3.jpg) | ![](screenshots/screenshot-4.jpg) |

---

## 📁 Key Project Structure

```text
lib/
├── constants.dart
├── models/place.dart
├── providers/user_places.dart
├── screens/
│   ├── add_place.dart
│   ├── map.dart
│   ├── places.dart
│   └── places_detail.dart
└── widgets/
    ├── image_input.dart
    ├── location_input.dart
    └── places_list.dart
```

---

## 🎯 Key Takeaways

- Flutter can combine camera, maps, and local DB in a clean single flow  
- Riverpod `StateNotifier` keeps UI logic predictable and testable  
- Saving image paths (not bytes) is efficient for SQLite-backed apps  
- Returning map coordinates through navigation keeps input UX simple  
- Environment-based API key injection is cleaner than hardcoded keys  

---

## 🚧 Possible Enhancements

- ✏️ Edit existing places (title/image/location)  
- 🔎 Add place search and filtering  
- 🌐 Sync local places with cloud backend (Firebase/Supabase)  
- 🧪 Add unit/widget/integration tests for provider and screens  
- 🛡️ Strengthen API key restrictions and per-platform key strategy  
- 📱 Add platform-specific map key setup docs for iOS and web  

---

## 👨‍💻 Author

**GOKUL HARI**  
Software Engineer
