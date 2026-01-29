import '../models/collection.dart';
import 'api_client.dart';

/// API service for managing collections on the backend
class CollectionsApiService {
  static final CollectionsApiService instance = CollectionsApiService._internal();
  factory CollectionsApiService() => instance;
  CollectionsApiService._internal();

  /// Get all collections for current user
  Future<List<RestaurantCollection>> getCollections() async {
    try {
      final response = await ApiClient.get('/collections');
      final data = ApiClient.handleResponse(response);
      
      // Backend returns a List directly
      final collections = data as List<dynamic>;
      return collections
          .map((c) => _collectionFromApi(c as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw ApiException('Failed to fetch collections: $e');
    }
  }

  /// Get a specific collection by ID
  Future<RestaurantCollection> getCollection(int collectionId) async {
    try {
      final response = await ApiClient.get('/collections/$collectionId');
      final data = ApiClient.handleResponse(response);
      return _collectionFromApi(data);
    } catch (e) {
      throw ApiException('Failed to fetch collection: $e');
    }
  }

  /// Create a new collection
  Future<RestaurantCollection> createCollection({
    required String name,
    String? description,
    String? icon,
    String? color,
  }) async {
    try {
      final body = {
        'name': name,
        'description': description ?? '',  // Send empty string instead of null
        'icon': icon ?? 'folder',
        'color': _colorFromString(color ?? 'blue'),  // Convert string to int
      };

      final response = await ApiClient.post(
        '/collections',
        body: body,
      );
      
      final data = ApiClient.handleResponse(response);
      return _collectionFromApi(data);
    } catch (e) {
      throw ApiException('Failed to create collection: $e');
    }
  }

  /// Update an existing collection
  Future<RestaurantCollection> updateCollection(
    int collectionId, {
    String? name,
    String? description,
    String? icon,
    String? color,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (name != null) body['name'] = name;
      if (description != null) body['description'] = description;
      if (icon != null) body['icon'] = icon;
      if (color != null) body['color'] = _colorFromString(color);  // Convert string to int

      final response = await ApiClient.put(
        '/collections/$collectionId',
        body: body,
      );
      
      final data = ApiClient.handleResponse(response);
      return _collectionFromApi(data);
    } catch (e) {
      throw ApiException('Failed to update collection: $e');
    }
  }

  /// Delete a collection
  Future<void> deleteCollection(int collectionId) async {
    try {
      final response = await ApiClient.delete('/collections/$collectionId');
      ApiClient.handleResponse(response);
    } catch (e) {
      throw ApiException('Failed to delete collection: $e');
    }
  }

  /// Add restaurant to collection
  Future<void> addRestaurantToCollection(
    int collectionId,
    String restaurantId,
  ) async {
    try {
      final response = await ApiClient.post(
        '/collections/$collectionId/restaurants/$restaurantId',
        body: {},
      );
      ApiClient.handleResponse(response);
    } catch (e) {
      throw ApiException('Failed to add restaurant to collection: $e');
    }
  }

  /// Remove restaurant from collection
  Future<void> removeRestaurantFromCollection(
    int collectionId,
    String restaurantId,
  ) async {
    try {
      final response = await ApiClient.delete(
        '/collections/$collectionId/restaurants/$restaurantId',
      );
      ApiClient.handleResponse(response);
    } catch (e) {
      throw ApiException('Failed to remove restaurant from collection: $e');
    }
  }

  /// Get all restaurants in a collection
  Future<List<String>> getCollectionRestaurants(int collectionId) async {
    try {
      final response = await ApiClient.get(
        '/collections/$collectionId/restaurants',
      );
      final data = ApiClient.handleResponse(response);
      
      final restaurants = data['restaurants'] as List<dynamic>;
      return restaurants
          .map((r) => r['restaurant_id'] as String)
          .toList();
    } catch (e) {
      throw ApiException('Failed to fetch collection restaurants: $e');
    }
  }

  /// Convert API collection data to local model
  RestaurantCollection _collectionFromApi(Map<String, dynamic> json) {
    // Handle color - backend returns int, but we need to handle both int and string for flexibility
    int colorValue;
    if (json['color'] is int) {
      colorValue = json['color'] as int;
    } else if (json['color'] is String) {
      colorValue = _colorFromString(json['color'] as String);
    } else {
      colorValue = 0xFF6750A4; // Default purple
    }
     
    return RestaurantCollection(
      id: json['id'] as int,
      name: json['name'] as String,
      icon: json['icon'] as String? ?? 'folder',
      color: colorValue,
      restaurantCount: json['restaurant_count'] as int? ?? 0,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  /// Convert color string to Color int value
  int _colorFromString(String colorName) {
    final colors = {
      'red': 0xFFEF5350,
      'pink': 0xFFEC407A,
      'purple': 0xFFAB47BC,
      'blue': 0xFF42A5F5,
      'cyan': 0xFF26C6DA,
      'teal': 0xFF26A69A,
      'green': 0xFF66BB6A,
      'lime': 0xFF9CCC65,
      'yellow': 0xFFFFEE58,
      'orange': 0xFFFF7043,
      'brown': 0xFF8D6E63,
      'grey': 0xFF78909C,
    };
    return colors[colorName.toLowerCase()] ?? 0xFF6750A4;
  }

  /// Convert Color int value to color string
  String _colorToString(int colorValue) {
    final colors = {
      0xFFEF5350: 'red',
      0xFFEC407A: 'pink',
      0xFFAB47BC: 'purple',
      0xFF42A5F5: 'blue',
      0xFF26C6DA: 'cyan',
      0xFF26A69A: 'teal',
      0xFF66BB6A: 'green',
      0xFF9CCC65: 'lime',
      0xFFFFEE58: 'yellow',
      0xFFFF7043: 'orange',
      0xFF8D6E63: 'brown',
      0xFF78909C: 'grey',
    };
    return colors[colorValue] ?? 'blue';
  }

  /// Sync local collections to backend
  Future<void> syncCollections(List<RestaurantCollection> localCollections) async {
    try {
      // Get backend collections
      final backendCollections = await getCollections();
      final backendMap = {for (var c in backendCollections) c.name: c};

      // Create missing collections on backend
      for (final local in localCollections) {
        if (!backendMap.containsKey(local.name)) {
          await createCollection(
            name: local.name,
            icon: local.icon,
            color: _colorToString(local.color),
          );
        }
      }
    } catch (e) {
      throw ApiException('Failed to sync collections: $e');
    }
  }
}
