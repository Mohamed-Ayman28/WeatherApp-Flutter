class CityResult {
  final String name;
  final String? admin1;
  final String country;
  final double latitude;
  final double longitude;

  CityResult({
    required this.name,
    this.admin1,
    required this.country,
    required this.latitude,
    required this.longitude,
  });

  String get subtitle {
    final parts = [if (admin1 != null && admin1!.isNotEmpty) admin1, country];
    return parts.join(', ');
  }

  factory CityResult.fromJson(Map<String, dynamic> json) {
    return CityResult(
      name: json['name'] as String,
      admin1: json['admin1'] as String?,
      country: json['country'] as String? ?? '',
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
    );
  }
}

class HourlyForecast {
  final DateTime time;
  final double temperature;
  final int weatherCode;
  final double precipitationProbability;

  HourlyForecast({
    required this.time,
    required this.temperature,
    required this.weatherCode,
    required this.precipitationProbability,
  });
}

class DailyForecast {
  final DateTime date;
  final double maxTemp;
  final double minTemp;
  final int weatherCode;
  final double precipitationProbability;

  DailyForecast({
    required this.date,
    required this.maxTemp,
    required this.minTemp,
    required this.weatherCode,
    required this.precipitationProbability,
  });
}

class WeatherData {
  final String cityName;
  final String cityAdmin;
  final double temperature;
  final double feelsLike;
  final int weatherCode;
  final double windSpeed;
  final int humidity;
  final double pressure;
  final bool isDay;
  final DateTime lastUpdated;
  final List<HourlyForecast> hourly;
  final List<DailyForecast> daily;

  WeatherData({
    required this.cityName,
    required this.cityAdmin,
    required this.temperature,
    required this.feelsLike,
    required this.weatherCode,
    required this.windSpeed,
    required this.humidity,
    required this.pressure,
    required this.isDay,
    required this.lastUpdated,
    required this.hourly,
    required this.daily,
  });

  factory WeatherData.fromJson(
    Map<String, dynamic> json, {
    required String cityName,
    required String cityAdmin,
  }) {
    final current = json['current'] as Map<String, dynamic>;
    final hourlyJson = json['hourly'] as Map<String, dynamic>;
    final dailyJson = json['daily'] as Map<String, dynamic>;

    final hourlyTimes = List<String>.from(hourlyJson['time'] as List);
    final hourlyTemps = List<num>.from(hourlyJson['temperature_2m'] as List);
    final hourlyCodes = List<num>.from(hourlyJson['weather_code'] as List);
    final hourlyPop =
        List<num>.from(hourlyJson['precipitation_probability'] as List);

    final now = DateTime.now();
    final hourlyList = <HourlyForecast>[];
    for (var i = 0; i < hourlyTimes.length; i++) {
      final t = DateTime.parse(hourlyTimes[i]);
      if (t.isBefore(now.subtract(const Duration(hours: 1)))) continue;
      hourlyList.add(HourlyForecast(
        time: t,
        temperature: hourlyTemps[i].toDouble(),
        weatherCode: hourlyCodes[i].toInt(),
        precipitationProbability: hourlyPop[i].toDouble(),
      ));
      if (hourlyList.length >= 24) break;
    }

    final dailyTimes = List<String>.from(dailyJson['time'] as List);
    final dailyMax = List<num>.from(dailyJson['temperature_2m_max'] as List);
    final dailyMin = List<num>.from(dailyJson['temperature_2m_min'] as List);
    final dailyCodes = List<num>.from(dailyJson['weather_code'] as List);
    final dailyPop =
        List<num>.from(dailyJson['precipitation_probability_max'] as List);

    final dailyList = <DailyForecast>[];
    for (var i = 0; i < dailyTimes.length; i++) {
      dailyList.add(DailyForecast(
        date: DateTime.parse(dailyTimes[i]),
        maxTemp: dailyMax[i].toDouble(),
        minTemp: dailyMin[i].toDouble(),
        weatherCode: dailyCodes[i].toInt(),
        precipitationProbability: dailyPop[i].toDouble(),
      ));
    }

    return WeatherData(
      cityName: cityName,
      cityAdmin: cityAdmin,
      temperature: (current['temperature_2m'] as num).toDouble(),
      feelsLike: (current['apparent_temperature'] as num).toDouble(),
      weatherCode: (current['weather_code'] as num).toInt(),
      windSpeed: (current['wind_speed_10m'] as num).toDouble(),
      humidity: (current['relative_humidity_2m'] as num).toInt(),
      pressure: (current['pressure_msl'] as num).toDouble(),
      isDay: (current['is_day'] as num).toInt() == 1,
      lastUpdated: DateTime.now(),
      hourly: hourlyList,
      daily: dailyList,
    );
  }
}
