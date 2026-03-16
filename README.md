# Kakuro Solver

Production-grade, offline-first Flutter application for importing printed Kakuro puzzles from images and solving them interactively with real-time rule validation.

## Highlights

- Clean Architecture + feature-first modules
- Incremental Kakuro validation engine (sum, duplicates, overflow, impossibility)
- Hybrid correction workflow for imperfect OCR/grid detection
- Local-only persistence with autosave and crash recovery
- Accessibility-minded UI and both light/dark themes

## Tech Stack

- Flutter (Android + iOS)
- Riverpod for deterministic reactive state
- Sqflite for local persistence
- Image package for preprocessing baseline
- Pluggable OCR/CV interfaces (ML Kit / Tesseract adapters)

## Project Structure

```text
lib/
  app.dart
  main.dart
  core/
  features/
    home/
    correction/
    puzzle/
    analytics/
```

## Quick Start

1. Install Flutter SDK (stable channel)
2. Run:

```bash
flutter pub get
flutter test
flutter run
```

## Notes

- This codebase is designed offline-first; no telemetry leaves the device.
- OCR + CV module is abstraction-first; swap implementations based on platform quality/performance.

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) and [docs/BUILD_AND_RUN.md](docs/BUILD_AND_RUN.md).
