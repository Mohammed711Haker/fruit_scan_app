# FruitScan

Flutter app for fruit detection using on-device AI (TensorFlow Lite) and nutritional information.

## Features

- Login / register (local storage)
- Scan fruit from camera or gallery
- AI classification (20 fruit types)
- Nutritional info and health benefits
- Scan history
- Web support (Chrome) with TensorFlow.js fallback

## Supported fruits

Apple, banana, mango, orange, watermelon, strawberry, and 14 more tropical fruits.

## Requirements

- Flutter SDK >= 3.0
- Android SDK (minSdk 24)
- Chrome (optional, for web)

## Run

```bash
flutter pub get
flutter run
```

### Android

```bash
flutter run
# or
flutter build apk --release
```

### Web (Chrome)

```bash
flutter run -d chrome
```

## Project structure

- `lib/scan_page.dart` — image capture and analysis
- `lib/services/fruit_classifier_io.dart` — TFLite (Android/iOS/Desktop)
- `lib/services/fruit_classifier_web.dart` — TensorFlow.js (Web)
- `assets/models/model_buah.tflite` — trained model
- `assets/data/gizi_buah.json` — nutrition data
