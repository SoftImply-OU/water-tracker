# water_tracker

`water_tracker` is a Flutter iOS application scaffold for tracking hydration, storing intake data locally, and visualizing progress over time.

## Setup

1. Run `flutter pub get`
2. Build the iOS app with `flutter build ios --no-codesign`

## Folder structure

- `lib/models/`: data models and Hive type adapters
- `lib/screens/`: app screens and route-level UI
- `lib/widgets/`: shared reusable widgets
- `lib/providers/`: Provider-based state management
- `lib/theme/`: theme configuration and design tokens
- `lib/data/`: repositories, seed data, and persistence helpers
