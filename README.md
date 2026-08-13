# ☁️ WeatherApp — Flutter

![Flutter](https://img.shields.io/badge/Flutter-3.x-blue?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart)
![API](https://img.shields.io/badge/API-Open--Meteo-green)
![License](https://img.shields.io/badge/license-MIT-lightgrey)

A beautiful, glassmorphism-styled weather dashboard built with Flutter. Displays live conditions, hourly and 7-day forecasts with city search — powered by the free [Open-Meteo](https://open-meteo.com) API. **No API key or signup required.**

---

## ✨ Features

| Feature | Details |
|---------|---------|
| 🌡️ **Live weather** | Current temperature, feels-like, wind speed, humidity, pressure |
| 🔍 **City search** | Debounced autocomplete with geocoding dropdown |
| 🕐 **Hourly forecast** | Scrollable 24-hour strip with icons and temperatures |
| 📅 **7-day forecast** | Daily highs/lows with animated min–max range bar and rain probability |
| 🔄 **Pull to refresh** | Re-fetch current city weather with a swipe |
| 💾 **Persistent city** | Remembers your last searched city across app restarts |
| 🌈 **Dynamic theming** | Background gradient and icon adapt to live weather conditions |
| ⚠️ **Error handling** | Friendly UI for network errors, timeouts, and rate limiting |

---

## 🏗️ Project Structure

```
lib/
├── main.dart                        # App entry point
├── theme/
│   └── app_theme.dart               # Light theme, Google Fonts, color tokens
├── models/
│   ├── weather.dart                 # CityResult · WeatherData · HourlyForecast · DailyForecast
│   └── weather_condition.dart       # WMO code → icon / description / gradient
├── services/
│   └── weather_service.dart         # Open-Meteo geocoding + forecast API calls
├── widgets/
│   ├── city_search_bar.dart         # Debounced search field + dropdown
│   ├── current_weather_card.dart    # City name, temperature, stats chips
│   ├── hourly_forecast_list.dart    # Horizontal 24-hour scroll strip
│   ├── daily_forecast_list.dart     # 7-day list with range bars
│   ├── glass_card.dart              # Reusable frosted-glass card widget
│   └── status_views.dart            # Loading · Error · Empty states
└── screens/
    ├── splash_screen.dart           # Animated intro screen
    └── home_screen.dart             # Main screen, state orchestration

test/
└── unit/
    ├── weather_data_test.dart       # Model parsing unit tests (11 tests)
    └── weather_service_test.dart    # API service unit tests with mocks (10 tests)

integration_test/
└── app_test.dart                    # End-to-end tests (10 scenarios)
```

---

## 🚀 Getting Started

### Prerequisites

- [Flutter SDK 3.x](https://docs.flutter.dev/get-started/install)
- Dart SDK 3.x (bundled with Flutter)

### Run the app

```bash
# Install dependencies
flutter pub get

# Run on your preferred device
flutter run                    # auto-select device
flutter run -d chrome          # web
flutter run -d windows         # Windows desktop
flutter run -d android         # Android device/emulator
```

No `.env` file, no API keys — it works out of the box.

---

## 🧪 Testing

### Unit tests

```bash
flutter test test/unit/
```

Covers:
- `CityResult.fromJson` — field parsing, subtitle generation, missing fields
- `WeatherData.fromJson` — current weather, hourly filtering, daily forecast
- `WeatherService.searchCity` — 200 / 404 / network error responses
- `WeatherService.getWeather` — 200 / 429 / 500 / malformed JSON responses

### End-to-end (integration) tests

Requires an internet connection and a connected device.

```bash
flutter test integration_test/app_test.dart -d windows
# or
flutter test integration_test/app_test.dart -d chrome
```

Covers 10 scenarios: splash navigation, empty state, search, city selection, weather card data, hourly forecast, 7-day forecast, clear button, and gradient update.

### Regenerate mocks (after changing `WeatherService`)

```bash
flutter pub run build_runner build
```

---

## 🌐 API Reference

| Endpoint | Purpose |
|----------|---------|
| `https://geocoding-api.open-meteo.com/v1/search` | City autocomplete search |
| `https://api.open-meteo.com/v1/forecast` | Current weather + hourly + 7-day forecast |

Both APIs are free, require no authentication, and support CORS for web builds.

---

## 🔄 Swapping the Weather API

The app depends only on the `WeatherData` model — not on Open-Meteo specifically. To use a different provider (OpenWeatherMap, WeatherAPI.com, etc.):

1. Edit `lib/services/weather_service.dart` — change the request URLs and parameters.
2. Update `WeatherData.fromJson` to map the new response shape onto the existing model fields.
3. Nothing in `widgets/` or `screens/` needs to change.

---

## 📦 Dependencies

| Package | Purpose |
|---------|---------|
| `http` | HTTP client for API calls |
| `intl` | Date/time formatting |
| `shared_preferences` | Persisting the last searched city |
| `google_fonts` | Typography |
| `cupertino_icons` | iOS-style icons |

**Dev dependencies:**

| Package | Purpose |
|---------|---------|
| `flutter_test` | Unit & widget testing framework |
| `integration_test` | End-to-end test runner |
| `mockito` | HTTP client mocking for unit tests |
| `build_runner` | Code generation for mockito |
| `flutter_lints` | Linting rules |

---

## 📄 License

MIT © 2024 Mohamed Ayman
