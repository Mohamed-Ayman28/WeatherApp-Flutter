import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'package:weather_app/models/weather.dart';
import 'package:weather_app/services/weather_service.dart';

import 'weather_service_test.mocks.dart';

const _geoSuccess = '''
{
  "results": [
    {
      "name": "Cairo",
      "admin1": "Cairo Governorate",
      "country": "Egypt",
      "latitude": 30.0626,
      "longitude": 31.2497
    },
    {
      "name": "Cairo",
      "admin1": "Illinois",
      "country": "United States",
      "latitude": 37.0,
      "longitude": -89.1
    }
  ]
}
''';

const _geoEmpty = '{"results": null}';

String _weatherSuccess() {
  final now = DateTime.now();
  final hourlyTimes = List.generate(
    6,
    (i) => now.add(Duration(hours: i)).toIso8601String(),
  ).join('","');
  return '''
{
  "current": {
    "temperature_2m": 32.1,
    "apparent_temperature": 30.0,
    "relative_humidity_2m": 45,
    "weather_code": 1,
    "wind_speed_10m": 12.0,
    "pressure_msl": 1010.0,
    "is_day": 1
  },
  "hourly": {
    "time": ["$hourlyTimes"],
    "temperature_2m": [30.0, 31.0, 32.0, 33.0, 31.0, 30.0],
    "weather_code": [0, 1, 2, 0, 1, 2],
    "precipitation_probability": [0, 5, 10, 0, 5, 10]
  },
  "daily": {
    "time": ["2024-01-01", "2024-01-02"],
    "temperature_2m_max": [34.0, 33.0],
    "temperature_2m_min": [22.0, 21.0],
    "weather_code": [1, 0],
    "precipitation_probability_max": [5.0, 0.0]
  }
}
''';
}

@GenerateMocks([http.Client])
void main() {
  late MockClient mockClient;
  late WeatherService service;

  setUp(() {
    mockClient = MockClient();
    service = WeatherService(client: mockClient);
  });

  tearDown(() => service.dispose());

  group('WeatherService.searchCity', () {
    test('returns empty list without making HTTP call for empty query', () async {
      final results = await service.searchCity('');
      verifyZeroInteractions(mockClient);
      expect(results, isEmpty);
    });

    test('returns parsed CityResult list on 200 OK', () async {
      when(mockClient.get(any)).thenAnswer(
        (_) async => http.Response(_geoSuccess, 200),
      );
      final results = await service.searchCity('cairo');
      expect(results.length, 2);
      expect(results.first.name, 'Cairo');
      expect(results.first.country, 'Egypt');
      expect(results.first.latitude, closeTo(30.0626, 0.001));
    });

    test('returns empty list when API returns no results', () async {
      when(mockClient.get(any)).thenAnswer(
        (_) async => http.Response(_geoEmpty, 200),
      );
      final results = await service.searchCity('xyznotacity');
      expect(results, isEmpty);
    });

    test('throws WeatherApiException on non-200 status', () async {
      when(mockClient.get(any)).thenAnswer(
        (_) async => http.Response('Not found', 404),
      );
      expect(
        () => service.searchCity('cairo'),
        throwsA(isA<WeatherApiException>()),
      );
    });

    test('throws WeatherApiException on network error', () async {
      when(mockClient.get(any)).thenThrow(Exception('No internet'));
      expect(
        () => service.searchCity('cairo'),
        throwsA(isA<WeatherApiException>()),
      );
    });
  });

  group('WeatherService.getWeather', () {
    final testCity = CityResult(
      name: 'Cairo',
      admin1: 'Cairo Governorate',
      country: 'Egypt',
      latitude: 30.0626,
      longitude: 31.2497,
    );

    test('returns WeatherData with correct fields on 200', () async {
      when(mockClient.get(any)).thenAnswer(
        (_) async => http.Response(_weatherSuccess(), 200),
      );
      final data = await service.getWeather(testCity);
      expect(data.cityName, 'Cairo');
      expect(data.temperature, closeTo(32.1, 0.01));
      expect(data.isDay, isTrue);
      expect(data.daily.length, 2);
    });

    test('throws WeatherApiException with rate-limit message on 429', () async {
      when(mockClient.get(any)).thenAnswer(
        (_) async => http.Response('Too many requests', 429),
      );
      try {
        await service.getWeather(testCity);
        fail('Expected WeatherApiException');
      } on WeatherApiException catch (e) {
        expect(e.message, contains('Too many requests'));
      }
    });

    test('throws WeatherApiException on non-200 non-429 status', () async {
      when(mockClient.get(any)).thenAnswer(
        (_) async => http.Response('Server error', 500),
      );
      expect(
        () => service.getWeather(testCity),
        throwsA(isA<WeatherApiException>()),
      );
    });

    test('throws WeatherApiException on network error', () async {
      when(mockClient.get(any)).thenThrow(Exception('Connection refused'));
      expect(
        () => service.getWeather(testCity),
        throwsA(isA<WeatherApiException>()),
      );
    });

    test('throws WeatherApiException on malformed JSON', () async {
      when(mockClient.get(any)).thenAnswer(
        (_) async => http.Response('not valid json }{', 200),
      );
      expect(
        () => service.getWeather(testCity),
        throwsA(isA<WeatherApiException>()),
      );
    });
  });
}
