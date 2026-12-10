# NoteNest

NoteNest is a notes-exchange platform exclusively for **NUML (National University of Modern Languages)** students, built with Flutter, `flutter_bloc`, and Hive.

## Getting Started

```bash
flutter pub get
flutter run
```

## Testing Local Persistence (Accounts, Uploads, Notifications, Theme)

- **Recommended:** Test persistence on an **Android emulator or physical device** for the most reliable result.
- **Chrome (Web):** Hive stores data in IndexedDB, which is scoped per origin and browser profile. Flutter's default debug Chrome uses a random port and a temporary profile, wiping local data on every launch. Use the included `.vscode/launch.json` configuration (**NoteNest (Chrome - Persistent Profile)**) or run:
  ```bash
  flutter run -d chrome --web-port 5000 --web-browser-flag "--user-data-dir=C:/flutter_chrome_profile"
  ```

## Theme Configuration (`System` Mode)

By default, `AppConstants.systemThemeFollowsDevice` in `lib/core/constants/app_constants.dart` is set to `false`:
- **`false` (default):** **System** always displays the signature mixed look (dark hero header + crisp white content surfaces) regardless of device brightness.
- **`true`:** **System** follows the device brightness (light device → mixed look, dark device → fully dark look).
