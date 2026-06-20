import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

import '../models/weather.dart';
import '../repositories/weather_repository.dart';

class WeatherProvider extends ChangeNotifier {
  final WeatherRepository _repo = WeatherRepository();

  bool isLoading = false;
  String? error;
  Weather? weather;
  String? currentCity;
  bool isShowingCached = false;
  List<String> recentSearches = [];

 
  /// INIT CACHE
  
  Future<void> loadLastCached() async {
    recentSearches = await _repo.loadRecentSearches();

    final last = await _repo.loadLastWeather();
    if (last != null) {
      weather = last;
      currentCity = last.cityName;
      isShowingCached = true;
    }

    notifyListeners();
  }

 
  /// SEARCH ENTRY

  Future<void> search(String city) async {
    final input = city.trim();

    if (input.isEmpty) {
      _setError("Please enter a city name");
      return;
    }

    await fetchWeather(input);
  }


  /// CORE FETCH LOGIC
  
  Future<void> fetchWeather(String city) async {
    if (isLoading) return;

    isLoading = true;
    error = null;
    isShowingCached = false;
    notifyListeners();

    final conn = await Connectivity().checkConnectivity();
    final hasInternet = conn != ConnectivityResult.none;

   
    /// OFFLINE MODE
   
    if (!hasInternet) {
      final cached = await _repo.loadLastWeather();

      if (cached != null) {
        weather = cached;
        currentCity = cached.cityName;
        isShowingCached = true;
      } else {
        _setError(
          "No internet connection. Showing last available data is not possible.",
        );
        weather = null;
      }

      isLoading = false;
      notifyListeners();
      return;
    }

   
    /// ONLINE API CALL
 
    try {
      final result = await _repo.getWeather(city);

      weather = result;
      currentCity = city;
      error = null;

      recentSearches = await _repo.loadRecentSearches();
    }

   
    /// ERROR HANDLING
   
    catch (e) {
      weather = null;

      final message = e.toString().toLowerCase();

      /// INVALID CITY (400 / not found)
      if (message.contains("400") ||
          message.contains("not found") ||
          message.contains("city")) {
        _setError("City not found. Please enter a valid city name.");
      }

      /// RATE LIMIT (429)
      else if (message.contains("429") ||
          message.contains("rate limit")) {
        _setError("Too many requests. Please wait a moment and try again.");
      }

      /// SERVER ERROR (500)
      else if (message.contains("500") ||
          message.contains("server")) {
        _setError("Server error. Please try again later.");
      }

      /// UNKNOWN ERROR
      else {
        _setError("Something went wrong. Please try again.");
      }
    }

    isLoading = false;
    notifyListeners();
  }


  ///(PULL TO REFRESH)
 
  Future<void> reset() async {
    weather = null;
    currentCity = null;
    error = null;
    isShowingCached = false;

    notifyListeners();
    await loadLastCached();
  }

  
  /// ERROR 
  
  void _setError(String msg) {
    error = msg;
  }

  void clearError() {
    error = null;
    notifyListeners();
  }
}