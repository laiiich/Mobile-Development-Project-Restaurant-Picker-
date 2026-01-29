import '../models/visit_history.dart';
import 'api_client.dart';

/// API service for managing visit history on the backend
class VisitsApiService {
  static final VisitsApiService instance = VisitsApiService._internal();
  factory VisitsApiService() => instance;
  VisitsApiService._internal();

  /// Get all visits for current user
  Future<List<VisitHistory>> getVisits() async {
    try {
      final response = await ApiClient.get('/visits');
      final data = ApiClient.handleResponse(response);
      
      // Backend returns a List directly
      final visits = data as List<dynamic>;
      return visits
          .map((v) => _visitFromApi(v as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw ApiException('Failed to fetch visits: $e');
    }
  }

  /// Get visits for a specific restaurant
  Future<List<VisitHistory>> getRestaurantVisits(String restaurantId) async {
    try {
      final response = await ApiClient.get('/visits/restaurant/$restaurantId');
      final data = ApiClient.handleResponse(response);
      
      // Backend returns a List directly
      final visits = data as List<dynamic>;
      return visits
          .map((v) => _visitFromApi(v as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw ApiException('Failed to fetch restaurant visits: $e');
    }
  }

  /// Create a new visit record
  Future<VisitHistory> createVisit({
    required String restaurantId,
    required DateTime visitDate,
    required double personalRating,
    String? notes,
    List<String>? photos,
  }) async {
    try {
      final body = {
        'restaurant_id': restaurantId,
        'visit_date': visitDate.toIso8601String(),
        'personal_rating': personalRating,
        'notes': notes ?? '',  // Send empty string instead of null
        'photos': photos != null && photos.isNotEmpty 
            ? photos.join(',')  // Convert list to comma-separated string
            : '',  // Empty string instead of null
      };

      final response = await ApiClient.post('/visits', body: body);
      final data = ApiClient.handleResponse(response);
      return _visitFromApi(data);
    } catch (e) {
      throw ApiException('Failed to create visit: $e');
    }
  }

  /// Update an existing visit
  Future<VisitHistory> updateVisit(
    int visitId, {
    DateTime? visitDate,
    double? personalRating,
    String? notes,
    List<String>? photos,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (visitDate != null) body['visit_date'] = visitDate.toIso8601String();
      if (personalRating != null) body['personal_rating'] = personalRating;
      if (notes != null) body['notes'] = notes;
      if (photos != null) {
        body['photos'] = photos.isNotEmpty ? photos.join(',') : '';  // Convert list to comma-separated string
      }

      final response = await ApiClient.put('/visits/$visitId', body: body);
      final data = ApiClient.handleResponse(response);
      return _visitFromApi(data);
    } catch (e) {
      throw ApiException('Failed to update visit: $e');
    }
  }

  /// Delete a visit
  Future<void> deleteVisit(int visitId) async {
    try {
      final response = await ApiClient.delete('/visits/$visitId');
      ApiClient.handleResponse(response);
    } catch (e) {
      throw ApiException('Failed to delete visit: $e');
    }
  }

  /// Convert API visit data to local model
  VisitHistory _visitFromApi(Map<String, dynamic> json) {
    // Handle photos - backend stores as comma-separated string
    List<String> photosList = [];
    final photosData = json['photos'];
    if (photosData != null) {
      if (photosData is String && photosData.isNotEmpty) {
        photosList = photosData.split(',').map((e) => e.trim()).toList();
      } else if (photosData is List) {
        photosList = List<String>.from(photosData);
      }
    }
    
    return VisitHistory(
      id: json['id'] as int,
      restaurantId: json['restaurant_id'] as String,
      visitDate: DateTime.parse(json['visit_date'] as String),
      personalRating: (json['personal_rating'] as num?)?.toDouble(),
      notes: json['notes'] as String?,
      photos: photosList,
    );
  }

  /// Sync local visits to backend
  Future<void> syncVisits(List<VisitHistory> localVisits) async {
    try {
      // Get backend visits
      final backendVisits = await getVisits();
      final backendSet = backendVisits
          .map((v) => '${v.restaurantId}_${v.visitDate.toIso8601String()}')
          .toSet();

      // Create missing visits on backend
      for (final local in localVisits) {
        if (local.personalRating == null) continue; // Skip if no rating
        
        final key = '${local.restaurantId}_${local.visitDate.toIso8601String()}';
        if (!backendSet.contains(key)) {
          await createVisit(
            restaurantId: local.restaurantId,
            visitDate: local.visitDate,
            personalRating: local.personalRating!,
            notes: local.notes,
            photos: local.photos,
          );
        }
      }
    } catch (e) {
      throw ApiException('Failed to sync visits: $e');
    }
  }
}
