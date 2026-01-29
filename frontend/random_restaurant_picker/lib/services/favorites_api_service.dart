import 'api_client.dart';

/// API service for managing favorites on the backend
class FavoritesApiService {
  static final FavoritesApiService instance = FavoritesApiService._internal();
  factory FavoritesApiService() => instance;
  FavoritesApiService._internal();

  /// Get all favorites for current user
  Future<List<String>> getFavorites() async {
    try {
      final response = await ApiClient.get('/favorites');
      final data = ApiClient.handleResponse(response);
      
      // Backend returns a List directly
      final favorites = data as List<dynamic>;
      return favorites
          .map((f) => f['restaurant_id'] as String)
          .toList();
    } catch (e) {
      throw ApiException('Failed to fetch favorites: $e');
    }
  }

  /// Add restaurant to favorites
  Future<void> addFavorite(String restaurantId) async {
    try {
      final response = await ApiClient.post(
        '/favorites/$restaurantId',
        body: {},
      );
      ApiClient.handleResponse(response);
    } catch (e) {
      throw ApiException('Failed to add favorite: $e');
    }
  }

  /// Remove restaurant from favorites
  Future<void> removeFavorite(String restaurantId) async {
    try {
      final response = await ApiClient.delete('/favorites/$restaurantId');
      ApiClient.handleResponse(response);
    } catch (e) {
      throw ApiException('Failed to remove favorite: $e');
    }
  }

  /// Check if restaurant is favorited
  Future<bool> isFavorite(String restaurantId) async {
    try {
      final response = await ApiClient.get('/favorites/$restaurantId/check');
      final data = ApiClient.handleResponse(response);
      return data['is_favorite'] as bool;
    } catch (e) {
      throw ApiException('Failed to check favorite status: $e');
    }
  }

  /// Sync local favorites to backend
  Future<void> syncFavorites(List<String> localFavorites) async {
    try {
      // Get backend favorites
      final backendFavorites = await getFavorites();
      final backendSet = backendFavorites.toSet();
      final localSet = localFavorites.toSet();

      // Add missing favorites to backend
      for (final restaurantId in localSet.difference(backendSet)) {
        await addFavorite(restaurantId);
      }

      // Optionally remove favorites that don't exist locally
      // (commented out to preserve backend-only favorites)
      // for (final restaurantId in backendSet.difference(localSet)) {
      //   await removeFavorite(restaurantId);
      // }
    } catch (e) {
      throw ApiException('Failed to sync favorites: $e');
    }
  }
}
