import 'package:flutter/material.dart';

import '../../models/weather_data.dart';
import '../../theme/colors.dart';

class WidgetWeatherCard extends StatelessWidget {
  const WidgetWeatherCard({
    super.key,
    required this.weatherFuture,
    required this.onRetry,
  });

  final Future<WeatherData> weatherFuture;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDarkMode ? CustomColors.darkGold : CustomColors.gold;

    return FutureBuilder<WeatherData>(
      future: weatherFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _WeatherPanel(
            child: Row(
              children: [
                const Icon(Icons.cloud_off_outlined, color: Colors.white70),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Weather is unavailable right now.',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
                TextButton(
                  onPressed: onRetry,
                  child: const Text(
                    'Retry',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          );
        }

        if (!snapshot.hasData) {
          return const _WeatherPanel(
            child: SizedBox(
              height: 74,
              child: Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            ),
          );
        }

        final weather = snapshot.data!;
        return _WeatherPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    color: accentColor,
                    size: 18,
                  ),
                  const SizedBox(width: 4),
                  const Expanded(
                    child: Text(
                      WeatherData.location,
                      style: TextStyle(color: Colors.white70),
                    ),
                  ),

                  Text(
                    'CURRENT WEATHER',
                    style: TextStyle(
                      color: accentColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(
                    _weatherIcon(weather.weatherCode),
                    color: accentColor,
                    size: 42,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${weather.temperature.round()}°',
                    style: const TextStyle(
                      color: Colors.white,

                      fontSize: 42,
                      fontWeight: FontWeight.w600,
                      height: 1,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      weather.description,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 18,
                runSpacing: 6,
                children: [
                  _WeatherDetail(
                    icon: Icons.thermostat_outlined,
                    label: 'Feels ${weather.feelsLike.round()}°',
                  ),
                  _WeatherDetail(
                    icon: Icons.water_drop_outlined,
                    label: '${weather.humidity}% humidity',
                  ),
                  _WeatherDetail(
                    icon: Icons.air,
                    label: '${weather.windSpeed.round()} mph wind',
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  IconData _weatherIcon(int code) {
    if (code == 0) return Icons.wb_sunny_outlined;
    if (code <= 3) return Icons.cloud_queue_outlined;
    if (code == 45 || code == 48) return Icons.cloud_outlined;
    if (code >= 71 && code <= 77) return Icons.ac_unit;
    if (code >= 95) return Icons.thunderstorm_outlined;
    return Icons.water_drop_outlined;
  }
}

class _WeatherPanel extends StatelessWidget {
  const _WeatherPanel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? CustomColors.darkNavy
            : CustomColors.navy,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color:
              (Theme.of(context).brightness == Brightness.dark
                      ? CustomColors.darkGold
                      : CustomColors.gold)
                  .withValues(alpha: 0.3),
        ),
      ),
      child: child,
    );
  }
}

class _WeatherDetail extends StatelessWidget {
  const _WeatherDetail({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: Colors.white70),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ],
    );
  }
}
