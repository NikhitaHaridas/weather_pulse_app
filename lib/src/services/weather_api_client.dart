import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:io';
import '../config.dart';

class WeatherApiClient {
  final http.Client httpClient;

  WeatherApiClient({http.Client? httpClient})
      : httpClient = httpClient ?? http.Client();

  Future<Map<String, dynamic>> fetchWeatherByCity(String city) async {
//   final uri = Uri.parse(
//   '${Config.baseUrl}/current.json?key=${Config.weatherApiKey}&q=$city&aqi=no',
// );
final uri = Uri.parse(
  '${Config.baseUrl}/weather?q=$city&appid=${Config.apiKey}&units=metric',
);

print("DEBUG URL: $uri");

    final resp = await httpClient.get(uri).timeout(
      const Duration(seconds: 10),
    );

    if (resp.statusCode == 200) {
      return json.decode(resp.body) as Map<String, dynamic>;
    }

    throw HttpException('Failed to load weather: ${resp.statusCode}');
  }
}

class HttpException implements Exception {
  final String message;
  HttpException(this.message);

  @override
  String toString() => message;
}