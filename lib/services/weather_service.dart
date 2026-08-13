import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather.dart';

class WeatherApiException implements Exception {
  final String message;
  WeatherApiException(this.message);

  @override
  String toString() => message;
}

class WeatherService {
  static const _geoBase = 'https://geocoding-api.open-meteo.com/v1/search';
  static const _forecastBase = 'https://api.open-meteo.com/v1/forecast';

  final http.Client _client;
  WeatherService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<CityResult>> searchCity(String query) async {
    if (query.trim().isEmpty) return [];
    final uri = Uri.parse(_geoBase).replace(queryParameters: {
      'name': query.trim(),
      'count': '8',
      'language': 'en',
      'format': 'json',
    });

    try {
      final response = await _client.get(uri).timeout(
            const Duration(seconds: 10),
          );

      if (response.statusCode != 200) {
        throw WeatherApiException(
            'City search failed (code ${response.statusCode}). Please try again.');
      }

      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final results = body['results'] as List<dynamic>?;
      if (results == null) return [];

      return results
          .map((e) => CityResult.fromJson(e as Map<String, dynamic>))
          .toList();
    } on WeatherApiException {
      rethrow;
    } catch (e) {
      throw WeatherApiException(
          'Could not reach the weather service. Check your connection.');
    }
  }

  Future<WeatherData> getWeather(CityResult city) async {
    final uri = Uri.parse(_forecastBase).replace(queryParameters: {
      'latitude': city.latitude.toString(),
      'longitude': city.longitude.toString(),
      'current': [
        'temperature_2m',
        'apparent_temperature',
        'relative_humidity_2m',
        'weather_code',
        'wind_speed_10m',
        'pressure_msl',
        'is_day',
      ].join(','),
      'hourly': [
        'temperature_2m',
        'weather_code',
        'precipitation_probability',
      ].join(','),
      'daily': [
        'temperature_2m_max',
        'temperature_2m_min',
        'weather_code',
        'precipitation_probability_max',
      ].join(','),
      'timezone': 'auto',
      'forecast_days': '7',
    });

    try {
      final response = await _client.get(uri).timeout(
            const Duration(seconds: 12),
          );

      if (response.statusCode == 429) {
        throw WeatherApiException(
            'Too many requests right now. Please wait a moment and retry.');
      }
      if (response.statusCode != 200) {
        throw WeatherApiException(
            'Weather service returned an error (code ${response.statusCode}).');
      }

      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return WeatherData.fromJson(
        json,
        cityName: city.name,
        cityAdmin: city.subtitle,
      );
    } on WeatherApiException {
      rethrow;
    } on FormatException {
      throw WeatherApiException('Received an unexpected response. Please retry.');
    } catch (e) {
      throw WeatherApiException(
          'Could not reach the weather service. Check your connection.');
    }
  }

  void dispose() => _client.close();
}
