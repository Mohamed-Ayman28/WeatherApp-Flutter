import 'package:flutter/material.dart';

class WeatherCondition {
  final String description;
  final IconData icon;
  final List<Color> gradient;

  const WeatherCondition({
    required this.description,
    required this.icon,
    required this.gradient,
  });

  static WeatherCondition fromCode(int code, {bool isDay = true}) {
    switch (code) {
      case 0:
        return isDay
            ? const WeatherCondition(
                description: 'Clear sky',
                icon: Icons.wb_sunny_rounded,
                gradient: [Color(0xFF4FACFE), Color(0xFF00F2FE)],
              )
            : const WeatherCondition(
                description: 'Clear night',
                icon: Icons.nightlight_round,
                gradient: [Color(0xFF0F2027), Color(0xFF2C5364)],
              );
      case 1:
      case 2:
        return isDay
            ? const WeatherCondition(
                description: 'Partly cloudy',
                icon: Icons.wb_cloudy_rounded,
                gradient: [Color(0xFF56CCF2), Color(0xFF2F80ED)],
              )
            : const WeatherCondition(
                description: 'Partly cloudy',
                icon: Icons.nights_stay_rounded,
                gradient: [Color(0xFF232526), Color(0xFF414345)],
              );
      case 3:
        return const WeatherCondition(
          description: 'Overcast',
          icon: Icons.cloud_rounded,
          gradient: [Color(0xFF757F9A), Color(0xFFD7DDE8)],
        );
      case 45:
      case 48:
        return const WeatherCondition(
          description: 'Foggy',
          icon: Icons.foggy,
          gradient: [Color(0xFFBDC3C7), Color(0xFF2C3E50)],
        );
      case 51:
      case 53:
      case 55:
        return const WeatherCondition(
          description: 'Drizzle',
          icon: Icons.grain_rounded,
          gradient: [Color(0xFF5D9CEC), Color(0xFF4A89DC)],
        );
      case 56:
      case 57:
        return const WeatherCondition(
          description: 'Freezing drizzle',
          icon: Icons.ac_unit_rounded,
          gradient: [Color(0xFF83A4D4), Color(0xFFB6FBFF)],
        );
      case 61:
      case 63:
      case 65:
        return const WeatherCondition(
          description: 'Rain',
          icon: Icons.water_drop_rounded,
          gradient: [Color(0xFF3A6073), Color(0xFF16222A)],
        );
      case 66:
      case 67:
        return const WeatherCondition(
          description: 'Freezing rain',
          icon: Icons.ac_unit_rounded,
          gradient: [Color(0xFF616161), Color(0xFF9BC5C3)],
        );
      case 71:
      case 73:
      case 75:
      case 77:
        return const WeatherCondition(
          description: 'Snow',
          icon: Icons.ac_unit_rounded,
          gradient: [Color(0xFFE6DADA), Color(0xFF274046)],
        );
      case 80:
      case 81:
      case 82:
        return const WeatherCondition(
          description: 'Rain showers',
          icon: Icons.umbrella_rounded,
          gradient: [Color(0xFF396AFC), Color(0xFF2948FF)],
        );
      case 85:
      case 86:
        return const WeatherCondition(
          description: 'Snow showers',
          icon: Icons.ac_unit_rounded,
          gradient: [Color(0xFF7DE2FC), Color(0xFFB9B6E5)],
        );
      case 95:
        return const WeatherCondition(
          description: 'Thunderstorm',
          icon: Icons.thunderstorm_rounded,
          gradient: [Color(0xFF283048), Color(0xFF859398)],
        );
      case 96:
      case 99:
        return const WeatherCondition(
          description: 'Thunderstorm with hail',
          icon: Icons.thunderstorm_rounded,
          gradient: [Color(0xFF0F2027), Color(0xFF203A43)],
        );
      default:
        return const WeatherCondition(
          description: 'Unknown',
          icon: Icons.help_outline_rounded,
          gradient: [Color(0xFF757F9A), Color(0xFFD7DDE8)],
        );
    }
  }
}
