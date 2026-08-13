import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/models/weather.dart';

Map<String, dynamic> buildForecastJson({required double temp}) {
  final now = DateTime.now();
  final hourlyTimes = List.generate(5, (i) {
    return now.add(Duration(hours: i - 2)).toIso8601String();
  });
  return {
    'current': {
      'temperature_2m': temp,
      'apparent_temperature': temp - 2.0,
      'relative_humidity_2m': 60,
      'weather_code': 2,
      'wind_speed_10m': 15.5,
      'pressure_msl': 1013.0,
      'is_day': 1,
    },
    'hourly': {
      'time': hourlyTimes,
      'temperature_2m': [10.0, 11.0, 12.0, 13.0, 14.0],
      'weather_code': [0, 1, 2, 3, 61],
      'precipitation_probability': [0.0, 5.0, 10.0, 20.0, 30.0],
    },
    'daily': {
      'time': ['2024-01-01', '2024-01-02', '2024-01-03'],
      'temperature_2m_max': [20.0, 22.0, 18.0],
      'temperature_2m_min': [10.0, 12.0, 9.0],
      'weather_code': [0, 3, 61],
      'precipitation_probability_max': [0.0, 20.0, 80.0],
    },
  };
}

void main() {
  group('CityResult.fromJson', () {
    test('parses all fields correctly', () {
      final json = {
        'name': 'Cairo',
        'admin1': 'Cairo Governorate',
        'country': 'Egypt',
        'latitude': 30.0626,
        'longitude': 31.2497,
      };
      final city = CityResult.fromJson(json);
      expect(city.name, 'Cairo');
      expect(city.admin1, 'Cairo Governorate');
      expect(city.country, 'Egypt');
      expect(city.latitude, closeTo(30.0626, 0.001));
      expect(city.longitude, closeTo(31.2497, 0.001));
    });

    test('subtitle includes admin1 and country when both present', () {
      final city = CityResult(
        name: 'Cairo', admin1: 'Cairo Governorate',
        country: 'Egypt', latitude: 30.0, longitude: 31.0,
      );
      expect(city.subtitle, 'Cairo Governorate, Egypt');
    });

    test('subtitle omits admin1 when null', () {
      final city = CityResult(
        name: 'Somewhere', admin1: null,
        country: 'Testland', latitude: 0, longitude: 0,
      );
      expect(city.subtitle, 'Testland');
    });

    test('handles missing admin1 in JSON', () {
      final city = CityResult.fromJson(
          {'name': 'X', 'country': 'Y', 'latitude': 0.0, 'longitude': 0.0});
      expect(city.admin1, isNull);
    });

    test('defaults country to empty string when missing', () {
      final city = CityResult.fromJson(
          {'name': 'NoCountry', 'latitude': 1.0, 'longitude': 2.0});
      expect(city.country, '');
    });
  });

  group('WeatherData.fromJson', () {
    test('parses current weather fields', () {
      final data = WeatherData.fromJson(
        buildForecastJson(temp: 28.5),
        cityName: 'Cairo', cityAdmin: 'Cairo Governorate, Egypt',
      );
      expect(data.cityName, 'Cairo');
      expect(data.temperature, closeTo(28.5, 0.01));
      expect(data.feelsLike, closeTo(26.5, 0.01));
      expect(data.humidity, 60);
      expect(data.windSpeed, closeTo(15.5, 0.01));
      expect(data.pressure, closeTo(1013.0, 0.01));
      expect(data.weatherCode, 2);
      expect(data.isDay, isTrue);
    });

    test('filters past hourly entries', () {
      final data = WeatherData.fromJson(
        buildForecastJson(temp: 20.0),
        cityName: 'Test', cityAdmin: '',
      );
      expect(data.hourly.length, greaterThanOrEqualTo(2));
      expect(data.hourly.length, lessThanOrEqualTo(4));
    });

    test('daily forecast length matches input days', () {
      final data = WeatherData.fromJson(
        buildForecastJson(temp: 20.0),
        cityName: 'Test', cityAdmin: '',
      );
      expect(data.daily.length, 3);
    });

    test('daily forecast first and last entries are parsed correctly', () {
      final data = WeatherData.fromJson(
        buildForecastJson(temp: 20.0),
        cityName: 'Test', cityAdmin: '',
      );
      expect(data.daily.first.maxTemp, closeTo(20.0, 0.01));
      expect(data.daily.first.minTemp, closeTo(10.0, 0.01));
      expect(data.daily.first.weatherCode, 0);
      expect(data.daily.last.precipitationProbability, closeTo(80.0, 0.01));
    });

    test('isDay is false when is_day == 0', () {
      final json = buildForecastJson(temp: 15.0);
      (json['current'] as Map)['is_day'] = 0;
      final data = WeatherData.fromJson(json, cityName: 'Night', cityAdmin: '');
      expect(data.isDay, isFalse);
    });

    test('lastUpdated is close to DateTime.now()', () {
      final before = DateTime.now().subtract(const Duration(seconds: 2));
      final data = WeatherData.fromJson(
        buildForecastJson(temp: 25.0),
        cityName: 'Time', cityAdmin: '',
      );
      expect(data.lastUpdated.isAfter(before), isTrue);
    });
  });
}
