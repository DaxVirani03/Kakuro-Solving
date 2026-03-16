# Testing Strategy

## Unit Tests

- Validation engine for duplicates, overflow, impossibility, and completion
- Session state transitions: value updates, notes, undo/redo
- Mappers for persistence payload integrity

## Integration Tests

- End-to-end app launch + navigation smoke
- Persistence round trip (save progress then reload)
- CV pipeline baseline decode and preprocessing

## UI Tests

- Home -> Correction -> Puzzle navigation
- Input workflows: value mode, pencil mode, erase
- Validation mode toggles and visual state transitions

## Performance + Reliability

- Profile-mode frame analysis under interaction
- Memory snapshots during long solve sessions
- Fault-injection tests for corrupted image and OCR failure fallback
