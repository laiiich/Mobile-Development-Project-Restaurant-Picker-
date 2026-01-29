import 'package:flutter/foundation.dart';
import '../data/sample_restaurants.dart';

enum SortOption {
  nameAsc,
  nameDesc,
  ratingDesc,
  ratingAsc,
  districtAsc,
}

class FilterProvider with ChangeNotifier {
  // Filter states
  Set<String> _selectedDistricts = {};
  Set<String> _selectedPriceRanges = {};
  Set<String> _selectedCuisines = {};
  double _minRating = 0.0;
  SortOption _sortOption = SortOption.nameAsc;
  
  // Enhanced filters
  bool _showOpenNow = false;
  bool _showVisitedOnly = false;
  bool _showNotVisited = false;
  bool _showRecentlyAdded = false;
  int _recentlyAddedDays = 7; // Show favorites added in last 7 days

  // Getters
  Set<String> get selectedDistricts => _selectedDistricts;
  Set<String> get selectedPriceRanges => _selectedPriceRanges;
  Set<String> get selectedCuisines => _selectedCuisines;
  double get minRating => _minRating;
  SortOption get sortOption => _sortOption;
  bool get showOpenNow => _showOpenNow;
  bool get showVisitedOnly => _showVisitedOnly;
  bool get showNotVisited => _showNotVisited;
  bool get showRecentlyAdded => _showRecentlyAdded;
  int get recentlyAddedDays => _recentlyAddedDays;

  bool get hasActiveFilters =>
      _selectedDistricts.isNotEmpty ||
      _selectedPriceRanges.isNotEmpty ||
      _selectedCuisines.isNotEmpty ||
      _minRating > 0.0 ||
      _showVisitedOnly ||
      _showNotVisited ||
      _showRecentlyAdded;

  int get activeFilterCount {
    int count = 0;
    if (_selectedDistricts.isNotEmpty) count++;
    if (_selectedPriceRanges.isNotEmpty) count++;
    if (_selectedCuisines.isNotEmpty) count++;
    if (_minRating > 0.0) count++;
    if (_showVisitedOnly) count++;
    if (_showNotVisited) count++;
    if (_showRecentlyAdded) count++;
    return count;
  }

  String getSortLabel() {
    switch (_sortOption) {
      case SortOption.nameAsc:
        return 'Name (A-Z)';
      case SortOption.nameDesc:
        return 'Name (Z-A)';
      case SortOption.ratingDesc:
        return 'Rating (High-Low)';
      case SortOption.ratingAsc:
        return 'Rating (Low-High)';
      case SortOption.districtAsc:
        return 'District (A-Z)';
    }
  }

  // Toggle filters
  void toggleDistrict(String district) {
    if (_selectedDistricts.contains(district)) {
      _selectedDistricts.remove(district);
    } else {
      _selectedDistricts.add(district);
    }
    notifyListeners();
  }

  void togglePriceRange(String priceRange) {
    if (_selectedPriceRanges.contains(priceRange)) {
      _selectedPriceRanges.remove(priceRange);
    } else {
      _selectedPriceRanges.add(priceRange);
    }
    notifyListeners();
  }

  void toggleCuisine(String cuisine) {
    if (_selectedCuisines.contains(cuisine)) {
      _selectedCuisines.remove(cuisine);
    } else {
      _selectedCuisines.add(cuisine);
    }
    notifyListeners();
  }

  void setMinRating(double rating) {
    _minRating = rating;
    notifyListeners();
  }

  void setSortOption(SortOption option) {
    _sortOption = option;
    notifyListeners();
  }
  
  void setShowOpenNow(bool value) {
    _showOpenNow = value;
    notifyListeners();
  }
  
  void setShowVisitedOnly(bool value) {
    _showVisitedOnly = value;
    if (value) _showNotVisited = false;
    notifyListeners();
  }
  
  void setShowNotVisited(bool value) {
    _showNotVisited = value;
    if (value) _showVisitedOnly = false;
    notifyListeners();
  }
  
  void setShowRecentlyAdded(bool value) {
    _showRecentlyAdded = value;
    notifyListeners();
  }
  
  void setRecentlyAddedDays(int days) {
    _recentlyAddedDays = days;
    notifyListeners();
  }

  // Clear filters
  void clearDistricts() {
    _selectedDistricts.clear();
    notifyListeners();
  }

  void clearPriceRanges() {
    _selectedPriceRanges.clear();
    notifyListeners();
  }

  void clearCuisines() {
    _selectedCuisines.clear();
    notifyListeners();
  }

  void clearRating() {
    _minRating = 0.0;
    notifyListeners();
  }

  void clearAllFilters() {
    _selectedDistricts.clear();
    _selectedPriceRanges.clear();
    _selectedCuisines.clear();
    _minRating = 0.0;
    _showVisitedOnly = false;
    _showNotVisited = false;
    _showRecentlyAdded = false;
    notifyListeners();
  }

  // Apply filters to restaurant list
  List<Restaurant> applyFilters(List<Restaurant> restaurants, {Set<String>? visitedIds}) {
    var filtered = restaurants.where((restaurant) {
      // District filter
      if (_selectedDistricts.isNotEmpty &&
          !_selectedDistricts.contains(restaurant.district)) {
        return false;
      }

      // Price range filter
      if (_selectedPriceRanges.isNotEmpty &&
          !_selectedPriceRanges.contains(restaurant.priceRange)) {
        return false;
      }

      // Cuisine filter
      if (_selectedCuisines.isNotEmpty &&
          !_selectedCuisines.contains(restaurant.cuisine)) {
        return false;
      }

      // Rating filter
      if (restaurant.rating < _minRating) {
        return false;
      }
      
      // Visited filter
      if (_showVisitedOnly && visitedIds != null) {
        if (!visitedIds.contains(restaurant.id)) {
          return false;
        }
      }
      
      // Not Visited filter
      if (_showNotVisited && visitedIds != null) {
        if (visitedIds.contains(restaurant.id)) {
          return false;
        }
      }
      
      // Recently Added to Favorites filter
      if (_showRecentlyAdded) {
        final favoritedAt = restaurant.favoritedAt;
        if (favoritedAt == null) {
          return false; // Not favorited yet
        }
        final daysSinceFavorited = DateTime.now().difference(
          DateTime.fromMillisecondsSinceEpoch(favoritedAt)
        ).inDays;
        if (daysSinceFavorited > _recentlyAddedDays) {
          return false; // Favorited too long ago
        }
      }

      return true;
    }).toList();

    // Apply sorting
    switch (_sortOption) {
      case SortOption.nameAsc:
        filtered.sort((a, b) => a.name.compareTo(b.name));
        break;
      case SortOption.nameDesc:
        filtered.sort((a, b) => b.name.compareTo(a.name));
        break;
      case SortOption.ratingDesc:
        filtered.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case SortOption.ratingAsc:
        filtered.sort((a, b) => a.rating.compareTo(b.rating));
        break;
      case SortOption.districtAsc:
        filtered.sort((a, b) => a.district.compareTo(b.district));
        break;
    }

    return filtered;
  }
}
