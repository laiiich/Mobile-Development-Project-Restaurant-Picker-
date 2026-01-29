import 'dart:math';
import 'package:flutter/services.dart';
import 'package:csv/csv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/sample_restaurants.dart';
import 'database_helper.dart';

class DataLoader {
  static const String _dataLoadedKey = 'csv_data_loaded';
  static final Random _random = Random();

  // Cuisine types for mapping
  static const List<String> _cuisineTypes = [
    'Cantonese',
    'Dim Sum',
    'Cafe',
    'Seafood',
    'Noodles',
    'International',
    'Japanese',
    'Korean',
    'Thai',
    'Vietnamese',
    'Italian',
    'French',
    'Indian',
    'Hot Pot',
    'Western',
    'Asian Fusion',
  ];

  // Generate random rating between 3.8 and 4.9
  static double _generateRating() {
    return 3.8 + _random.nextDouble() * 1.1;
  }

  // Generate random review count
  static int _generateReviewCount() {
    return 50 + _random.nextInt(450); // 50-500 reviews
  }

  // Generate phone number (dummy)
  static String _generatePhoneNumber() {
    return '+852 ${2000 + _random.nextInt(7000)} ${1000 + _random.nextInt(8999)}';
  }

  // Check if data has been loaded before
  static Future<bool> isDataLoaded() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_dataLoadedKey) ?? false;
    } catch (e) {
      return false;
    }
  }

  // Mark data as loaded
  static Future<void> _markDataAsLoaded() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_dataLoadedKey, true);
    } catch (e) {
      // Silently fail
    }
  }

  // Load CSV data into database
  static Future<void> loadCsvData() async {
    try {
      // Check if database is empty
      final isEmpty = await DatabaseHelper.instance.isDatabaseEmpty();
      if (!isEmpty) {
        return;
      }

      // Read CSV file from assets
      final csvString = await rootBundle.loadString('assets/filtered_restaurants_2.csv');
      
      // Parse CSV
      final List<List<dynamic>> csvData = const CsvToListConverter().convert(
        csvString,
        eol: '\n',
        fieldDelimiter: ',',
      );

      // Skip header row
      final restaurants = <Restaurant>[];
      for (int i = 1; i < csvData.length; i++) {
        final row = csvData[i];
        
        // Skip empty rows
        if (row.isEmpty || row.length < 5) continue;

        try {
          // CSV structure: licenseNo, companyName, district, address, licenseType, expiryDate, ..., latitude, longitude
          final licenseNo = row[0].toString().trim();
          final companyName = row[1].toString().trim();
          final district = row[2].toString().trim();
          final address = row[3].toString().trim();
          
          // Parse latitude and longitude (columns 9 and 10)
          double? latitude;
          double? longitude;
          try {
            if (row.length > 9 && row[9] != null && row[9].toString().isNotEmpty) {
              latitude = double.parse(row[9].toString());
            }
            if (row.length > 10 && row[10] != null && row[10].toString().isNotEmpty) {
              longitude = double.parse(row[10].toString());
            }
          } catch (e) {
            // If parsing fails, leave as null
          }

          // Skip entries with no valid name
          if (companyName.isEmpty) {
            continue;
          }

          // Map cuisine type from company name
          String cuisine;
          final lowerName = companyName.toLowerCase();
          if (lowerName.contains('dim sum') || lowerName.contains('點心')) {
            cuisine = 'Dim Sum';
          } else if (lowerName.contains('cafe') || lowerName.contains('coffee') || lowerName.contains('咖啡')) {
            cuisine = 'Cafe';
          } else if (lowerName.contains('seafood') || lowerName.contains('海鮮')) {
            cuisine = 'Seafood';
          } else if (lowerName.contains('noodle') || lowerName.contains('麵') || lowerName.contains('ramen')) {
            cuisine = 'Noodles';
          } else if (lowerName.contains('sushi') || lowerName.contains('japanese') || lowerName.contains('izakaya')) {
            cuisine = 'Japanese';
          } else if (lowerName.contains('korean') || lowerName.contains('bbq')) {
            cuisine = 'Korean';
          } else if (lowerName.contains('thai')) {
            cuisine = 'Thai';
          } else if (lowerName.contains('vietnam')) {
            cuisine = 'Vietnamese';
          } else if (lowerName.contains('pizza') || lowerName.contains('pasta') || lowerName.contains('italian')) {
            cuisine = 'Italian';
          } else if (lowerName.contains('french')) {
            cuisine = 'French';
          } else if (lowerName.contains('indian')) {
            cuisine = 'Indian';
          } else if (lowerName.contains('hot pot') || lowerName.contains('hotpot') || lowerName.contains('火鍋')) {
            cuisine = 'Hot Pot';
          } else {
            // Default to Cantonese for HK restaurants or pick randomly
            cuisine = _cuisineTypes[_random.nextInt(_cuisineTypes.length)];
          }

          // Determine price range from district (rough approximation)
          String priceRange;
          if (district.contains('Central') || district.contains('Admiralty') || 
              district.contains('Wan Chai') || district.contains('Causeway Bay')) {
            priceRange = '\$\$\$';
          } else if (district.contains('Tsim Sha Tsui') || district.contains('Mong Kok') ||
                     district.contains('Yau Tsim') || district.contains('Eastern')) {
            priceRange = '\$\$';
          } else {
            priceRange = '\$';
          }

          final restaurant = Restaurant(
            id: licenseNo,
            name: companyName,
            cuisine: cuisine,
            district: district,
            address: address,
            priceRange: priceRange,
            photoUrl: 'https://via.placeholder.com/400x300?text=${Uri.encodeComponent(companyName)}',
            rating: _generateRating(),
            reviewCount: _generateReviewCount(),
            phoneNumber: _generatePhoneNumber(),
            openingHours: 'Mon-Sun: 11:00 AM - 10:00 PM',
            latitude: latitude,
            longitude: longitude,
          );

          restaurants.add(restaurant);
        } catch (e) {
          continue;
        }
      }

      // Insert restaurants into database
      if (restaurants.isNotEmpty) {
        await DatabaseHelper.instance.insertRestaurants(restaurants);
        await _markDataAsLoaded();
      }

    } catch (e) {
      // If CSV loading fails, insert sample restaurants as fallback
      await _loadSampleData();
    }
  }

  // Fallback: Load sample restaurants
  static Future<void> _loadSampleData() async {
    try {
      await DatabaseHelper.instance.insertRestaurants(sampleRestaurants);
      await _markDataAsLoaded();
    } catch (e) {
      // Silently fail
    }
  }

  // Force reload data (for testing)
  static Future<void> forceReloadData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_dataLoadedKey);
      await DatabaseHelper.instance.clearAllData();
      await loadCsvData();
    } catch (e) {
      // Silently fail
    }
  }
}
