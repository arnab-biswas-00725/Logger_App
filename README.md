# Logger

A Flutter app that silently collects device signals and forwards them to a configured webhook endpoint. Built for mobile telemetry and device fingerprinting use cases.

## What it collects

| Category | Data points |
|---|---|
| Device | Make, model, OS version, screen resolution, memory |
| App | Package name, version, build number |
| Location | Latitude, longitude, accuracy (with permission) |
| Network | Connection type, WiFi SSID, IP address, carrier |
| Battery | Level, charging state |
| Sensors | Accelerometer, gyroscope readings |

All collected signals are bundled into a single JSON payload and sent to the webhook on demand.

## Requirements

- Flutter SDK `^3.11.0` / Dart `^3.0`
- Android 6.0+ or iOS 12+

## Setup

```bash
flutter pub get
flutter run
```

The webhook endpoint is configured in `lib/config/app_config.dart`.

## Permissions

The app requests the following permissions at runtime:

- **Location** — `ACCESS_FINE_LOCATION` / `NSLocationWhenInUseUsageDescription`
- **Network state** — `ACCESS_NETWORK_STATE`, `ACCESS_WIFI_STATE`

Permissions are optional — the app collects what it can without crashing if any are denied.

## Project structure

```
lib/
├── main.dart                     # Entry point
├── app.dart                      # MaterialApp root
├── config/app_config.dart        # Webhook URL, timeouts
├── models/device_signal.dart     # Unified data model
├── services/
│   ├── data_collector.dart       # Orchestrates all collectors
│   ├── device_info_service.dart  # Device + app metadata
│   ├── location_service.dart     # GPS coordinates
│   ├── network_service.dart      # Connectivity + WiFi info
│   ├── battery_service.dart      # Battery level/state
│   └── sensor_service.dart      # Accelerometer, gyroscope
└── screens/home_screen.dart      # UI
```

## Build

```bash
# Debug APK
flutter build apk --debug

# Release APK (requires signing config)
flutter build apk --release
```
