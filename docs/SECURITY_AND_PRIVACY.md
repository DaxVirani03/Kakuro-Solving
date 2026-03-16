# Security and Privacy

- Local-only storage using on-device SQLite database
- No network stack and no external telemetry endpoints
- Principle of least privilege: only camera + storage permissions where needed
- User-visible fallback when permissions are denied
- Input validation on imported files to avoid malformed payload crashes

## Threat Mitigations

- Avoid dynamic code execution or remote config
- Gracefully fail OCR/CV parsing with clear error states
- Preserve crash recovery snapshots to avoid user data loss
- Keep sensitive user notes and puzzle history local by default
