class Weather {
  final String condition;
  final double temperature;
  final int humidity;
  final double windSpeed;

  Weather({
    required this.condition,
    required this.temperature,
    required this.humidity,
    required this.windSpeed,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    final current = json['current_weather'] ?? {};
    final weatherCode = current['weathercode'] ?? 0;
    final condition = _getWeatherCondition(weatherCode as int);

    final temperature = (current['temperature'] ?? 0.0).toDouble();
    final windSpeed = (current['windspeed'] ?? current['wind_speed_10m'] ?? 0.0).toDouble();

    int humidity = 0;
    try {
      final hourly = json['hourly'];
      if (hourly is Map) {
        final times = (hourly['time'] as List<dynamic>?)?.map((e) => e.toString()).toList();
        final hums = (hourly['relativehumidity_2m'] as List<dynamic>?)?.map((e) => (e ?? 0)).toList();
        final currentTime = current['time']?.toString();
        if (times != null && hums != null && currentTime != null) {
          final idx = times.indexOf(currentTime);
          if (idx != -1 && idx < hums.length) {
            humidity = (hums[idx] as num).toInt();
          }
        } else if (hums != null && hums.isNotEmpty) {
          humidity = (hums.first as num).toInt();
        }
      }
    } catch (_) {
      humidity = 0;
    }

    return Weather(
      condition: condition,
      temperature: temperature,
      humidity: humidity,
      windSpeed: windSpeed,
    );
  }

  static String _getWeatherCondition(int code) {
    if (code == 0) return '☀️ Clear';
    if (code == 1 || code == 2) return '🌤️ Cloudy';
    if (code == 3) return '☁️ Overcast';
    if (code == 45 || code == 48) return '🌫️ Foggy';
    if (code >= 50 && code <= 67) return '🌧️ Rain';
    if (code >= 71 && code <= 85) return '❄️ Snow';
    if (code >= 80 && code <= 82) return '⛈️ Storms';
    return '🌡️ Unknown';
  }
}
