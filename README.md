# Weather Dashboard (Flutter)

A clean, glassmorphism-styled weather dashboard with live conditions,
hourly and 7-day forecasts, and city search — powered by the free
[Open-Meteo](https://open-meteo.com) API (**no API key or signup required**).

## Features

- **Live weather updates** — current temperature, feels-like, wind, humidity, pressure
- **City search** — debounced live search with a geocoding autocomplete dropdown
- **Hourly forecast** — scrollable next-24-hours strip
- **7-day forecast** — daily highs/lows with a min–max range bar and rain chance
- **Pull to refresh**, **loading states**, and **friendly error handling** (no internet, bad response, rate limiting)
- Remembers your last city between launches (`shared_preferences`)
- Background gradient + icon adapt to current conditions (sunny, rainy, snowy, night, etc.)

## Project structure

```
lib/
  main.dart                       # App entry point
  theme/app_theme.dart            # Colors, fonts, glass-card decoration
  models/
    weather.dart                  # WeatherData / HourlyForecast / DailyForecast / CityResult
    weather_condition.dart        # WMO weather code -> icon/description/gradient
  services/
    weather_service.dart          # Open-Meteo API calls + typed error handling
  widgets/
    city_search_bar.dart
    current_weather_card.dart
    hourly_forecast_list.dart
    daily_forecast_list.dart
    status_views.dart             # Loading / error / empty states
  screens/
    home_screen.dart              # Wires everything together
```

## Getting started

1. Install Flutter (3.x): https://docs.flutter.dev/get-started/install
2. From this folder:
   ```bash
   flutter pub get
   flutter run
   ```
   That's it — no `.env` file, no API keys.

## Swapping in a different weather API

The whole app depends only on the `WeatherData` model in `lib/models/weather.dart`,
not on Open-Meteo specifically. To use OpenWeatherMap, WeatherAPI.com, etc.:

1. Add your API key (e.g. via `--dart-define=API_KEY=xxx` or a `.env` loader).
2. Edit `lib/services/weather_service.dart`: change the request URLs/params and
   update `WeatherData.fromJson` (or add a new factory) to map that provider's
   response shape onto the same model fields.
3. Nothing in `widgets/` or `screens/` needs to change.

## Notes on API error handling

`WeatherService` throws a typed `WeatherApiException` for:
- Network/timeout failures
- Non-200 responses (including a specific message for HTTP 429 rate limiting)
- Malformed/unexpected JSON

`HomeScreen` catches these and renders `ErrorView` with a **Try again** button,
rather than crashing or showing a blank screen.
