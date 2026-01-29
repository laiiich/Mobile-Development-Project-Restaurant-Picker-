import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/sample_restaurants.dart';

class HistoryService {
  static const String _historyKey = 'recent_picks_history';
  static const int _maxHistoryItems = 10;

  // Save a restaurant to history
  static Future<void> addToHistory(Restaurant restaurant) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final historyJson = prefs.getStringList(_historyKey) ?? [];
      
      // Convert to list of maps
      List<Map<String, dynamic>> history = historyJson
          .map((json) => jsonDecode(json) as Map<String, dynamic>)
          .toList();
      
      // Remove if already exists (to move to front)
      history.removeWhere((item) => item['id'] == restaurant.id);
      
      // Add to front
      history.insert(0, restaurant.toJson());
      
      // Keep only last 10
      if (history.length > _maxHistoryItems) {
        history = history.sublist(0, _maxHistoryItems);
      }
      
      // Save back
      final jsonList = history.map((item) => jsonEncode(item)).toList();
      await prefs.setStringList(_historyKey, jsonList);
    } catch (e) {
      // Silently fail
    }
  }

  // Get recent picks history
  static Future<List<Restaurant>> getHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final historyJson = prefs.getStringList(_historyKey) ?? [];
      
      return historyJson
          .map((json) => Restaurant.fromJson(jsonDecode(json)))
          .toList();
    } catch (e) {
      return [];
    }
  }

  // Clear history
  static Future<void> clearHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_historyKey);
    } catch (e) {
      // Silently fail
    }
  }
}
