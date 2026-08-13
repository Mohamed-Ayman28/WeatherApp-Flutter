import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/weather.dart';
import '../models/weather_condition.dart';

import 'glass_card.dart';

class CurrentWeatherCard extends StatelessWidget {
  final WeatherData data;

  const CurrentWeatherCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final condition =
        WeatherCondition.fromCode(data.weatherCode, isDay: data.isDay);

    return Column(
      children: [
        Text(
          data.cityName,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 30,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (data.cityAdmin.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              data.cityAdmin,
              style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 14),
            ),
          ),
        const SizedBox(height: 18),
        Icon(condition.icon, size: 96, color: Colors.white),
        const SizedBox(height: 8),
        Text(
          '${data.temperature.round()}°',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 76,
            fontWeight: FontWeight.w200,
            height: 1,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          condition.description,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          'Feels like ${data.feelsLike.round()}°',
          style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 14),
        ),
        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _StatChip(icon: Icons.air_rounded, label: '${data.windSpeed.round()} km/h'),
            const SizedBox(width: 10),
            _StatChip(icon: Icons.water_drop_outlined, label: '${data.humidity}%'),
            const SizedBox(width: 10),
            _StatChip(
                icon: Icons.speed_rounded,
                label: '${data.pressure.round()} hPa'),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          'Updated ${DateFormat.jm().format(data.lastUpdated)}',
          style: TextStyle(color: Colors.white.withValues(alpha: 0.65), fontSize: 12),
        ),
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _StatChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      radius: 30,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.white),
          const SizedBox(width: 6),
          Text(label,
              style: const TextStyle(
                  color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
