import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/weather.dart';
import '../services/weather_api_client.dart';

class WeatherRepository {
  final WeatherApiClient apiClient;

  WeatherRepository({WeatherApiClient? apiClient}) : apiClient = apiClient ?? WeatherApiClient();

  Future<Weather> getWeather(String city) async {
    final jsonMap = await apiClient.fetchWeatherByCity(city);
    final weather = Weather.fromJson(jsonMap);
    await cacheLastWeather(weather);
    await addRecentSearch(city);
    return weather;
  }

  Future<void> cacheLastWeather(Weather w) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('last_weather', json.encode(w.toJson()));
    prefs.setString('last_city', w.cityName);
  }

  Future<Weather?> loadLastWeather() async {
    final prefs = await SharedPreferences.getInstance();
    final s = prefs.getString('last_weather');
    if (s == null) return null;
    final map = json.decode(s) as Map<String, dynamic>;
    return Weather(
      cityName: map['cityName'] ?? '',
      temperature: (map['temperature'] as num).toDouble(),
      condition: map['condition'] ?? '',
      humidity: (map['humidity'] as num).toInt(),
      windSpeed: (map['windSpeed'] as num).toDouble(),
    );
  }

  Future<List<String>> loadRecentSearches() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList('recent_searches') ?? <String>[];
  }

  Future<void> addRecentSearch(String city) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList('recent_searches') ?? <String>[];
    list.remove(city);
    list.insert(0, city);
    if (list.length > 10) list.removeRange(10, list.length);
    await prefs.setStringList('recent_searches', list);
  }
}
