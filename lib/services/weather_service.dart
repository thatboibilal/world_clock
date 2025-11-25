import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'package:world_clock/models/weather.dart';

class WeatherService {
  static const String baseUrl = 'https://api.open-meteo.com/v1/forecast';

  static Future<Weather?> fetchWeather(double latitude, double longitude) async {
    try {
      final uri = Uri.parse(
        '$baseUrl?latitude=$latitude&longitude=$longitude&current_weather=true&hourly=relativehumidity_2m&timezone=auto',
      );
      final response = await http.get(uri).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final Map<String, dynamic> map = jsonDecode(response.body) as Map<String, dynamic>;
        return Weather.fromJson(map);
      } else {
        debugPrint('Weather fetch failed: ${response.statusCode} ${response.body}');
      }
    } catch (e) {
      debugPrint('Weather fetch error: $e');
    }
    return null;
  }
}
