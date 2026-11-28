# 🧍 3D Avatar Studio

An interactive Flutter app with two animated 3D characters. Switch between idle, walk, run, jump and dance, rotate and zoom with your fingers, and make the app look the way you like.

Built for the **HNG Internship – Mobile Stage Three** task.

## ▶️ Try it online (no install needed)

**[Open 3D Avatar Studio on Appetize.io](https://appetize.io/app/b_lk7vu6qdqvedumedssuy4pgxie)**

Runs in your browser on a virtual phone. Nothing to download.

---

## ✨ Features

### Avatars
- **Two 3D characters**, male and female, rendered with [`flutter_3d_controller`](https://pub.dev/packages/flutter_3d_controller)
- **Five animations each:** Idle, Walk, Run, Jump, Dance
- **Touch controls:** drag to rotate, pinch to zoom
- **Playback controls:** play/pause, reset camera, back to idle
- **Loading progress** with a percentage, and a **retry** button if a model fails to load

### Layout
- **Phones:** one avatar at a time with a Male / Female switcher
- **Tablets, desktop and web:** both avatars side by side
- **Reset both** button in the top bar

### Personalise
Everything below is saved between launches.
- **Theme:** System, Light or Dark (quick toggle in the top bar too)
- **Six accent colours:** Violet, Ocean, Teal, Sunset, Rose, Lime. The whole UI recolours with Material 3.
- **Sync avatars:** one tap plays the same action on both characters
- **Gesture hint:** show or hide the "drag to rotate" tip

---

## 🗂 Project structure

```
lib/
├── main.dart                  # App entry, theme wiring
├── settings.dart              # Saved preferences + Material 3 theme builder
├── models/
│   └── avatar.dart            # AvatarKind and AvatarAction enums → asset paths
├── screens/
│   └── home_screen.dart       # Responsive layout, sync logic, top bar
└── widgets/
    ├── avatar_stage.dart      # 3D viewer card, controls, action chips
    └── settings_sheet.dart    # Personalise bottom sheet
assets/
├── male/    {standing,walking,running,jumping,dancing}.glb
└── female/  {standing,walking,running,jumping,dancing}.glb
```

## 🚀 Getting started

Requirements: Flutter 3.x (Dart 3.5+) and Android Studio or VS Code.

```bash
git clone https://github.com/oyeniyi66/flutter-3d-project.git
cd flutter-3d-project
flutter pub get
flutter run
```

### Build a release APK

```bash
flutter build apk --release
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`.

## 🧪 Tests

```bash
flutter test
```

The widget tests cover the phone and wide layouts, the avatar switcher, sync mode and the theme toggle.

## 🛠 Tech

| | |
|---|---|
| Framework | Flutter, Material 3 |
| 3D rendering | `flutter_3d_controller` (model-viewer in a WebView) |
| Storage | `shared_preferences` |
| Models | Mixamo characters and animations (.glb) |

## 📄 Credits

- Characters and animations: [Mixamo](https://www.mixamo.com)
- 3D viewer: [flutter_3d_controller](https://pub.dev/packages/flutter_3d_controller)
