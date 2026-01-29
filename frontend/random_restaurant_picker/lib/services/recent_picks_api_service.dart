import 'dart:convert';
import 'api_client.dart';

class RecentPicksApiService {
  static final RecentPicksApiService instance = RecentPicksApiService._internal();
  factory RecentPicksApiService() => instance;
  RecentPicksApiService._internal();

  /// Get recent picks from backend
  Future<List<String>> getRecentPicks() async {
    try {
      final response = await ApiClient.get('/recent-picks', requireAuth: true);
      
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((pick) => pick['restaurant_id'] as String).toList();
      } else {
        throw ApiException('Failed to get recent picks: ${response.statusCode}');
      }
    } catch (e) {
      throw ApiException('Error getting recent picks: $e');
    }
  }

  /// Add a restaurant to recent picks
  Future<void> addRecentPick(String restaurantId) async {
    try {
      final response = await ApiClient.post(
        '/recent-picks',
        body: {'restaurant_id': restaurantId},
        requireAuth: true,
      );
      
      if (response.statusCode != 201) {
        throw ApiException('Failed to add recent pick: ${response.statusCode}');
      }
    } catch (e) {
      throw ApiException('Error adding recent pick: $e');
    }
  }

  /// Sync recent picks to backend
  Future<void> syncRecentPicks(List<String> restaurantIds) async {
    try {
      final picks = restaurantIds.map((id) => {'restaurant_id': id}).toList();
      
      final response = await ApiClient.postJson(
        '/recent-picks/sync',
        body: picks,
        requireAuth: true,
      );
      
      if (response.statusCode != 200) {
        throw ApiException('Failed to sync recent picks: ${response.statusCode}');
      }
    } catch (e) {
      throw ApiException('Error syncing recent picks: $e');
    }
  }
}
