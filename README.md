# My Transport.SL

A Flutter bus timetable for **Teldeniya** and **Digana**, towards Kandy and Mahiyangana. It works offline, in English, Sinhala and Tamil.

**Open the app in your browser:** https://kavinda-kalum.github.io/my-transport-sl/

## Run it

Needs Flutter 3.24 or newer (`flutter --version`). In this folder:

```bash
flutter create . --project-name my_transport_sl --org com.kavindakalum --platforms android,ios,web
flutter pub get
flutter test
flutter run
```

The first command adds the missing `android`, `ios` and `web` folders. It keeps the files that are already here.

To show the right name under the app icon, open `android/app/src/main/AndroidManifest.xml` and set `android:label="My Transport.SL"`.

Build the APK with `flutter build apk --release`. It is saved in `build/app/outputs/flutter-apk/`.

## Change the timetable

All 130 buses are in `assets/timetable.json`. Times are the times at **Teldeniya**.

| Key | Meaning |
|---|---|
| `direction` | `kandy` or `mahi` |
| `time` | 24-hour time at Teldeniya |
| `published` | `true` = published, `false` = estimated |
| `class` | `lux`, `semi`, `norm` or `ctb` |
| `stopsAtDigana` | Set to `false` for a bus that does not pass Digana |

## Digana times

The app works these out from the Teldeniya times. Towards Kandy they are 15 minutes later, and towards Mahiyangana 15 minutes earlier. The 15 minutes is an estimate. To correct it, change `teldeniyaToDiganaMinutes` in `lib/data/timetable.dart`.

## Where things are

```
lib/
  main.dart            starts the app
  app_state.dart       chosen stop, language and filter, and the clock
  strings.dart         all text in three languages
  theme.dart           colours, gradients and text styles from Figma
  data/                timetable model and time logic
  screens/             welcome, home, timetable, details
  widgets/             shared parts
test/                  tests for the time logic
```

## Flutter 3.50 note

Flutter 3.50 marks `package:flutter/material.dart` as deprecated in favour of the `material_ui` package. The old import still works. To move over later:

```bash
flutter pub add material_ui
dart fix --apply --code=migrate_design_widgets
```

Fonts (Inter, Yaldevi, Noto Sans Tamil) are under the SIL Open Font License. The licence texts are in `assets/fonts/`.
