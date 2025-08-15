# AmanNet (MVP)

Offline cybersecurity app with secure browser, phishing trainer, and parental shield.

## Build

- Linux/macOS:
  - Install Flutter 3.35+.
  - `flutter pub get`
  - `flutter run -d android`

## Privacy

- No cloud calls for detection.
- No telemetry by default.

## Notes

- TLS cert inspection via Kotlin MethodChannel (`com.aman.amanet/tls`).
- Accessibility and VPN services are skeletons to be completed.
