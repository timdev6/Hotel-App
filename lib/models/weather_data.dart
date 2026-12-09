import 'dart:convert';

import 'package:http/http.dart' as http;

// making weather api
// this is our api for the project
// 
class WeatherData {
  const WeatherData({
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.windSpeed,
    required this.weatherCode,
  });

  static const latitude = 33.9806;
  static const longitude = -117.3755;
  static const location = 'Riverside, CA';

  final double temperature;
  final double feelsLike;
  final int humidity;
  final double windSpeed;
  final int weatherCode;

  String get description {
    if (weatherCode == 0) return 'Clear sky';
    if (weatherCode <= 2) return 'Mostly clear';
    if (weatherCode == 3) return 'Overcast';
    if (weatherCode == 45 || weatherCode == 48) return 'Foggy';
    if (weatherCode <= 57) return 'Drizzle';
    if (weatherCode <= 67 || (weatherCode >= 80 && weatherCode <= 82)) {
      return 'Rain';
    }
    if (weatherCode <= 77 || weatherCode == 85 || weatherCode == 86) {
      return 'Snow';
    }
    if (weatherCode >= 95) return 'Thunderstorms';
    return 'Showers';
  }


//API

  static Future<WeatherData> fetch() async {
      final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': '$latitude',
      'longitude': '$longitude',
      'current': 'temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m',
       'temperature_unit': 'fahrenheit',
      'wind_speed_unit': 'mph',
      'timezone': 'auto',
    });

    final response = await http.get(uri).timeout(const Duration(seconds: 10));
     if (response.statusCode != 200) {
      throw Exception('Weather service returned ${response.statusCode}.');
    }


    final payload = jsonDecode(response.body) as Map<String, dynamic>;
      final current = payload['current'] as Map<String, dynamic>;
    return WeatherData(
      temperature: (current['temperature_2m'] as num).toDouble(),
      feelsLike: (current['apparent_temperature'] as num).toDouble(),
      humidity: (current['relative_humidity_2m'] as num).toInt(),
        windSpeed: (current['wind_speed_10m'] as num).toDouble(),
        weatherCode: (current['weather_code'] as num).toInt(),
       );
      }
}
