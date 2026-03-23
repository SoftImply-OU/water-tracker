# Water Tracker

Daily water intake tracker — cup-based logging, dark/OLED themes, offline-first.
Built with Flutter (iOS only).

## Features

- 💧 Cup-based water logging with 6 preset cups + custom cups
- 📊 Animated circular progress indicator (daily goal)
- 📈 Weekly and monthly statistics with fl_chart
- 🌑 Dark and OLED-black themes (Material 3)
- ⚙️ Configurable daily goal (500–5000ml)
- 📱 Swipe-to-delete entries, haptic feedback
- 💾 Fully offline — data stored locally with Hive

## Setup

```bash
flutter pub get
flutter build ios --no-codesign
```

## Stack

- Flutter (iOS, Dart)
- Hive (offline local storage)
- Provider (state management)
- fl_chart (statistics charts)
- Material 3

## Requirements

- Flutter SDK ^3.11.0
- iOS 15.0+
- Xcode (for iOS build)
