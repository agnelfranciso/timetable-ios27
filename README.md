<div align="center">

# Timetable · iOS 27 Liquid Glass

**An open-source Android timetable app built with Flutter & [`liquid_glass_widgets`](https://github.com/sdegenaar/liquid_glass_widgets)**  
Designed for **Jyothi Engineering College (B.Tech CSE – Cyber Security)** and crafted as an experiment bringing authentic **Apple iOS 27 Liquid Glass** UI, SF Pro typography, and fluid animations to Android.

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Neon](https://img.shields.io/badge/Sync-Neon%20PostgreSQL-00E599?logo=postgresql&logoColor=white)](https://neon.tech)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Website](https://img.shields.io/badge/Developer-agnel.is--a.dev-0A84FF)](https://agnel.is-a.dev)

[**Download Latest APK (`v2.2.0`)**](https://github.com/agnelfranciso/timetable-ios27/releases/latest) · [**Developer Portfolio**](https://agnel.is-a.dev)

</div>

---

## Screenshots

### App Experience
| Today | Live Session | Week | Subjects |
| :---: | :---: | :---: | :---: |
| ![Today](screenshots/today.png) | ![Today Live](screenshots/today-live.png) | ![Week](screenshots/week.png) | ![Subjects](screenshots/subjects.png) |

| Subject Details | Settings | Bus Configurator |
| :---: | :---: | :---: |
| ![Subject Popup](screenshots/subject-popup.png) | ![Settings](screenshots/settings.png) | ![Bus Configurator](screenshots/bus-config.png) |

### First-Launch Onboarding
| Welcome | Design | Features | Privacy & Setup |
| :---: | :---: | :---: | :---: |
| ![Slide 1](screenshots/onboard-1.png) | ![Slide 2](screenshots/onboard-2.png) | ![Slide 3](screenshots/onboard-3.png) | ![Slide 4](screenshots/onboard-4.png) |

---

## Key Features

- **Smart Live Status Engine**: Real-time countdowns for lectures, unbroken morning/afternoon labs, tutorial (`(T)`) and PBL (`(R)`) hours, Friday 80-minute lunch, college bus commute windows, and bedtime/weekend greetings.
- **iOS 27 Liquid Glass UI**: Dark/Light Liquid Glass (`GlassScaffold`, `GlassTabBar.bottom`, `GlassGroupedSection`, `GlassModalSheet`, `GlassDatePicker`, `GlassSlider`), SF Pro fonts, and Cupertino icons.
- **Academic Allocator**: Configure PE-1 elective (`Blockchain` / `AI & ML`), Monday & Thursday lab batches, and Honor/Minor subject details.
- **College Bus Configurator**: Set morning departure, campus arrival, and evening home arrival (`4:15 PM` fixed bus departure) using the Apple compact time picker.
- **Class Alerts**: Schedule local weekly pre-class reminders (`5m–30m` slider).
- **Live Cloud Sync (Neon PostgreSQL)**: Automatic timetable & semester updates (`timetable_configs`) and in-app APK release prompts (`app_releases`) with offline `SharedPreferences` caching.
- **7-Tap Tester Mode**: Tap **Agnel Francis** 7 times in **Settings → About App** to unlock the **Time Scenario Tester**.
- **Privacy First**: Zero tracking, zero analytics, zero ads, and read-only cloud sync.

---

## Repository Structure

```text
.
├── .github/workflows/build-flutter-apk.yml   # Automated Release APK CI
├── flutter-app/
│   ├── assets/
│   │   ├── fonts/                            # SF Pro Regular & Bold
│   │   └── images/                           # Faculty photos & app icon
│   ├── icon_res/                             # Android adaptive icon assets
│   └── lib/
│       ├── logic/time_engine.dart            # Live schedule & commute state engine
│       ├── models/timetable_data.dart        # Timetable data, prefs & Neon config loader
│       ├── screens/                          # Today, Week, Subjects, Settings, Onboarding, About, Legal
│       ├── services/                         # NeonSyncService & NotificationService
│       └── widgets/                          # FacultyAvatarStack
├── screenshots/                              # Device-captured screenshots
├── Timetable-iOS27.apk                       # Latest release APK
├── LICENSE
└── README.md
```

---

## Build & Customize for Your Own Class

1. **Fork this repository** and update `flutter-app/lib/models/timetable_data.dart` with your class schedule, or host your own Neon PostgreSQL database.
2. **Optional Neon Live Sync**:
   - Create a read-only (`SELECT`) Postgres role (`student_reader`) on your Neon database for `timetable_configs`, `app_releases`, and `admin_announcements`.
   - Add a GitHub Actions Repository Secret named `NEON_CONN` with that read-only connection string. No database credentials are ever stored in the codebase.
3. **Build locally or via GitHub Actions**:
   ```bash
   cd flutter-app
   flutter pub get
   flutter build apk --release --dart-define=NEON_CONN="your-readonly-connection-string"
   ```

---

## Credits

Created by **Agnel Francis** · [agnel.is-a.dev](https://agnel.is-a.dev)  
Licensed under the [MIT License](LICENSE).
