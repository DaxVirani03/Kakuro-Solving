# Architecture

## Principles

- Clean Architecture with dependency inversion
- Feature-first module boundaries
- Offline-first, no backend dependency
- Deterministic state transitions and recoverability

## Layers

1. Presentation: Widgets + Riverpod Notifiers
2. Application: Use cases orchestrating domain logic
3. Domain: Entities, value objects, validation rules
4. Data: Local DB data sources + mappers
5. Computer Vision: preprocessing, grid detection, OCR adapters
6. Validation Engine: incremental constraints per run
7. Infrastructure: repositories and platform services

## Feature Modules

- `features/home`: import, recent puzzles, dashboard
- `features/correction`: boundary/grid/OCR correction flow
- `features/puzzle`: board interaction, validation, timer
- `features/analytics`: stats and streaks

## State Strategy

- Riverpod `StateNotifier` for immutable state snapshots
- Command-driven updates through use cases
- Undo/redo stack in puzzle session state
- Derived selectors for minimal widget rebuilds

## Validation Engine

Incremental run-level recomputation:

- On cell edit, only impacted across/down runs recalculate
- Checks: duplicates, overflow, impossible remainder, completion
- Modes: OFF, SOFT, STRICT

## CV/OCR Pipeline

1. Input acquisition (camera/gallery/file)
2. Preprocess (gray, threshold, denoise, normalize)
3. Detect puzzle boundary and deskew
4. Grid extraction and clue-cell segmentation
5. OCR clue extraction with confidence scores
6. User correction pass for low-confidence detections

## Persistence

- `sqflite` stores puzzle definitions, progress, events, and stats
- Autosave on every mutation
- Crash-safe recovery loads latest snapshot and elapsed timer state
