# Build and Run

## Requirements

- Flutter SDK (stable)
- Android Studio or Xcode toolchains
- Android SDK / iOS simulator setup

## Setup

```bash
flutter doctor
flutter pub get
```

## Run

```bash
flutter run
```

## Test

```bash
flutter test
flutter test integration_test
```

## Performance Validation

- Enable profile mode: `flutter run --profile`
- Verify frame pacing in DevTools (target >= 60 FPS)
- Inspect memory allocation during puzzle play and correction flow

## Build

```bash
flutter build apk --release
flutter build ios --release
```
