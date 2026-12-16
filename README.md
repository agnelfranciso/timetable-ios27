# Timetable · iOS 27 Liquid Glass (Flutter)

An open-source Android timetable app built with **Flutter** and [`liquid_glass_widgets`](https://github.com/sdegenaar/liquid_glass_widgets), designed for **Jyothi Engineering College (B.Tech CSE – Cyber Security)** and crafted as an experiment in bringing authentic **Apple iOS 27 Liquid Glass** UI, SF Pro typography, and fluid animations to Android.

Created by **Agnel Francis** ([agnel.is-a.dev](https://agnel.is-a.dev)).

## Features

- **Smart Live Status Engine**: Real-time countdowns for lectures, unbroken 2h40m labs, tutorial (`(T)`) & PBL (`(R)`) hours, Friday 80-minute lunch, morning/evening college bus windows, and bedtime/weekend greetings.
- **iOS 27 Liquid Glass UI**: Dark/Light Liquid Glass surfaces (`GlassScaffold`, `GlassTabBar.bottom`, `GlassGroupedSection`, `GlassModalSheet`, `GlassDatePicker`, `GlassSlider`), SF Pro fonts, and Cupertino icons.
- **Academic Allocator**: Configure PE-1 elective (`Blockchain` / `AI & ML`), Monday & Thursday lab batches, and optional Honor/Minor subject details.
- **College Bus Configurator**: Set morning departure, campus arrival, and evening home arrival (`4:15 PM` fixed bus departure) using the native Apple time picker.
- **Class Alerts**: Schedule local weekly pre-class reminders (`5m–30m` slider).
- **Live Cloud Sync (Neon PostgreSQL)**: Automatic timetable & semester updates and in-app APK release checks with offline `SharedPreferences` caching.
- **7-Tap Tester Mode**: Tap the developer name 7 times in **Settings → About App** to unlock the **Time Scenario Tester**.

## Build & Customize for Your Own Class

1. Fork this repository and edit `flutter-app/lib/models/timetable_data.dart` (or connect your own Neon PostgreSQL database).
2. Optional live Neon sync: add a GitHub Actions repository secret named `NEON_CONN` with a read-only (`SELECT`) PostgreSQL connection string.
3. Build locally or via `.github/workflows/build-flutter-apk.yml`:
   ```bash
   cd flutter-app
   flutter pub get
   flutter build apk --release --dart-define=NEON_CONN="your-readonly-conn-string"
   ```

## License

MIT License — feel free to fork, customize, and build for your own class or university.
