import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/weather.dart';
import '../models/weather_condition.dart';

import 'glass_card.dart';

class DailyForecastList extends StatelessWidget {
  final List<DailyForecast> daily;

  const DailyForecastList({super.key, required this.daily});

  @override
  Widget build(BuildContext context) {
    final maxOfMax = daily.map((d) => d.maxTemp).reduce((a, b) => a > b ? a : b);
    final minOfMin = daily.map((d) => d.minTemp).reduce((a, b) => a < b ? a : b);
    final span = (maxOfMax - minOfMin).clamp(1, double.infinity);

    return GlassCard(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      radius: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '7-day forecast',
            style: TextStyle(
                color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          ...List.generate(daily.length, (index) {
            final d = daily[index];
            final condition = WeatherCondition.fromCode(d.weatherCode);
            final leftPad = (d.minTemp - minOfMin) / span;
            final barWidth = (d.maxTemp - d.minTemp) / span;

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  SizedBox(
                    width: 46,
                    child: Text(
                      index == 0
                          ? 'Today'
                          : DateFormat('EEE').format(d.date),
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                  ),
                  Icon(condition.icon, color: Colors.white, size: 20),
                  if (d.precipitationProbability > 30)
                    Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: Text(
                        '${d.precipitationProbability.round()}%',
                        style: TextStyle(
                            color: Colors.lightBlue.shade100, fontSize: 11),
                      ),
                    ),
                  const SizedBox(width: 10),
                  Text('${d.minTemp.round()}°',
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 13)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: LayoutBuilder(builder: (context, constraints) {
                      final w = constraints.maxWidth;
                      return Stack(
                        children: [
                          Container(
                            height: 4,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          Positioned(
                            left: w * leftPad.clamp(0.0, 1.0),
                            child: Container(
                              height: 4,
                              width: (w * barWidth).clamp(6.0, w),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Colors.amberAccent, Colors.orangeAccent],
                                ),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        ],
                      );
                    }),
                  ),
                  const SizedBox(width: 8),
                  Text('${d.maxTemp.round()}°',
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
