# CivicVoice

A Flutter app that lets citizens report local infrastructure problems — potholes, broken streetlights, graffiti, flooding — with photo evidence and GPS coordinates. Reports are synced to the cloud when online or cached locally for later.

---

## Features

- **Photo capture** — snap a picture of the issue directly from the app, auto-compressed for fast uploads
- **Automatic GPS tagging** — your location is attached to each report so it shows up on the map
- **Interactive map** — browse all reported issues as color-coded markers (red = open, amber = in progress, green = resolved)
- **Offline-first** — reports save locally via Hive and sync to Supabase when connectivity returns
- **Categories** — Pothole, Broken Streetlight, Graffiti, Flooding, Damaged Sign, Fallen Tree, Broken Sidewalk, Other
- **Profile & stats** — see your total, open, and resolved report counts
- **Dark & light theme** — follows your device setting, styled after Google Maps
- **Authentication** — email/password sign-up and login via Supabase Auth

---

## Screenshots

*Coming soon*

---

## Getting Started

### Prerequisites

- Flutter SDK 3.x+
- Dart 3.x+
- A physical device or emulator (camera features require a real device)

### Setup

```bash
# Clone the repo
git clone <repo-url>
cd civic_voice

# Install dependencies
flutter pub get

# Regenerate Hive type adapters
dart run build_runner build --delete-conflicting-outputs

# Configure Supabase (optional — app works fully offline without it)
cp .env.example .env
# Edit .env with your Supabase project URL and anon key

# Run
flutter run
```

### Supabase Setup (optional, for cloud sync)

1. Create a **`reports`** table: `id` (uuid), `title` (text), `description` (text), `category` (text), `latitude` (float8), `longitude` (float8), `image_url` (text), `status` (text), `user_id` (uuid), `created_at` (timestamptz)
2. Create an **`issue-photos`** storage bucket (public read, authenticated write)
3. Enable **Row Level Security** so users can only edit their own reports

---

## Building an APK for your phone

To install CivicVoice on your Android phone without going through the Play Store:

```bash
# Build a release APK
flutter build apk --release

# The APK will be at:
# build/app/outputs/flutter-apk/app-release.apk
```

Transfer that `.apk` file to your phone (USB, email, Google Drive, etc.) and open it to install. You may need to enable "Install from unknown sources" in your phone's settings.

For a smaller APK split by architecture:

```bash
flutter build apk --split-per-abi
# Produces separate APKs for arm64-v8a, armeabi-v7a, x86_64
# Pick the one matching your device (arm64-v8a for most modern phones)
```

> **iOS:** Run `flutter build ipa` and use Xcode or AltStore to sideload. Distribution outside the App Store requires an Apple Developer account.

---

## Tech Stack

| Layer | Technology |
|-------|-----------|
| Framework | Flutter + Dart |
| State management | flutter_bloc (BLoC + Cubit) |
| Navigation | GoRouter |
| Dependency injection | GetIt |
| Local storage | Hive |
| Backend | Supabase (Auth, Database, Storage) |
| Maps | flutter_map + OpenStreetMap tiles |
| Location | Geolocator |
| Camera | image_picker + flutter_image_compress |

---

## Architecture

Clean Architecture with feature-first organization:

```
lib/
├── core/
│   ├── config/          # Environment config (.env)
│   ├── theme/           # Light + dark Material 3 themes
│   ├── di/              # GetIt service locator
│   ├── router/          # GoRouter setup
│   ├── errors/          # Failure types
│   └── services/        # Location & media services
└── features/
    ├── auth/            # Login, signup, auth state
    └── issue_reporting/
        ├── domain/      # Entities, repository interface
        ├── data/        # Supabase + Hive implementation
        └── presentation/# BLoC, screens, widgets
```

---

## License

MIT
