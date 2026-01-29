import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import '../data/sample_restaurants.dart';
import 'database_helper.dart';

class GeocodingService {
  static final GeocodingService instance = GeocodingService._init();
  
  GeocodingService._init();

  // Check if location services are enabled and permissions granted
  Future<bool> checkLocationPermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Check if location services are enabled
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return false;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return false;
    }

    return true;
  }

  // Get current user location
  Future<Position?> getCurrentLocation() async {
    try {
      final hasPermission = await checkLocationPermission();
      if (!hasPermission) {
        return null;
      }

      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (e) {
      return null;
    }
  }

  // Geocode a single address
  Future<Map<String, double>?> geocodeAddress(String address) async {
    try {
      // Add "Hong Kong" to the address to improve accuracy
      final fullAddress = '$address, Hong Kong';
      
      final locations = await locationFromAddress(fullAddress);
      
      if (locations.isNotEmpty) {
        final location = locations.first;
        return {
          'latitude': location.latitude,
          'longitude': location.longitude,
        };
      }
    } catch (e) {
      // Silently fail
    }
    return null;
  }

  // Geocode all restaurants in batches to avoid rate limiting
  Future<void> geocodeAllRestaurants({
    Function(int current, int total)? onProgress,
  }) async {
    final db = DatabaseHelper.instance;
    final restaurants = await db.getAllRestaurants();
    
    int processed = 0;

    for (final restaurant in restaurants) {
      // Skip if already geocoded
      if (restaurant.hasLocation) {
        processed++;
        onProgress?.call(processed, restaurants.length);
        continue;
      }

      // Geocode the address
      final coordinates = await geocodeAddress(restaurant.address);
      
      if (coordinates != null) {
        // Update restaurant with coordinates
        final updatedRestaurant = Restaurant(
          id: restaurant.id,
          name: restaurant.name,
          cuisine: restaurant.cuisine,
          district: restaurant.district,
          address: restaurant.address,
          priceRange: restaurant.priceRange,
          photoUrl: restaurant.photoUrl,
          rating: restaurant.rating,
          reviewCount: restaurant.reviewCount,
          phoneNumber: restaurant.phoneNumber,
          openingHours: restaurant.openingHours,
          photos: restaurant.photos,
          latitude: coordinates['latitude'],
          longitude: coordinates['longitude'],
        );

        await db.insertRestaurant(updatedRestaurant);
      }

      processed++;
      onProgress?.call(processed, restaurants.length);

      // Add delay to avoid rate limiting (0.5 seconds between requests)
      await Future.delayed(const Duration(milliseconds: 500));
    }
  }

  // Calculate distance between two points in kilometers
  double calculateDistance(
    double startLatitude,
    double startLongitude,
    double endLatitude,
    double endLongitude,
  ) {
    return Geolocator.distanceBetween(
      startLatitude,
      startLongitude,
      endLatitude,
      endLongitude,
    ) / 1000; // Convert meters to kilometers
  }

  // Get distance from current location to restaurant
  Future<double?> getDistanceToRestaurant(Restaurant restaurant) async {
    if (!restaurant.hasLocation) {
      return null;
    }

    final currentLocation = await getCurrentLocation();
    if (currentLocation == null) {
      return null;
    }

    return calculateDistance(
      currentLocation.latitude,
      currentLocation.longitude,
      restaurant.latitude!,
      restaurant.longitude!,
    );
  }

  // Sort restaurants by distance from current location
  Future<List<Restaurant>> sortByDistance(List<Restaurant> restaurants) async {
    final currentLocation = await getCurrentLocation();
    if (currentLocation == null) {
      return restaurants;
    }

    // Calculate distance for each restaurant
    final restaurantsWithDistance = restaurants.where((r) => r.hasLocation).map((restaurant) {
      final distance = calculateDistance(
        currentLocation.latitude,
        currentLocation.longitude,
        restaurant.latitude!,
        restaurant.longitude!,
      );
      return {'restaurant': restaurant, 'distance': distance};
    }).toList();

    // Sort by distance
    restaurantsWithDistance.sort((a, b) => 
      (a['distance'] as double).compareTo(b['distance'] as double)
    );

    return restaurantsWithDistance
      .map((item) => item['restaurant'] as Restaurant)
      .toList();
  }
}
