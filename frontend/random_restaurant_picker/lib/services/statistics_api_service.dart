import 'api_client.dart';

/// Statistics data from the backend
class ApiStatistics {
  final int totalVisits;
  final int uniqueRestaurants;
  final Map<String, int> cuisineDistribution;
  final Map<String, int> districtDistribution;
  final Map<String, int> priceRangeDistribution;
  final double? averageRating;

  ApiStatistics({
    required this.totalVisits,
    required this.uniqueRestaurants,
    required this.cuisineDistribution,
    required this.districtDistribution,
    required this.priceRangeDistribution,
    this.averageRating,
  });

  factory ApiStatistics.fromJson(Map<String, dynamic> json) {
    return ApiStatistics(
      totalVisits: json['total_visits'] as int,
      uniqueRestaurants: json['unique_restaurants'] as int,
      cuisineDistribution: Map<String, int>.from(
        json['cuisine_distribution'] as Map<String, dynamic>,
      ),
      districtDistribution: Map<String, int>.from(
        json['district_distribution'] as Map<String, dynamic>,
      ),
      priceRangeDistribution: Map<String, int>.from(
        json['price_range_distribution'] as Map<String, dynamic>,
      ),
      averageRating: json['average_rating'] != null
          ? (json['average_rating'] as num).toDouble()
          : null,
    );
  }
}

/// API service for fetching dining statistics
class StatisticsApiService {
  static final StatisticsApiService instance = StatisticsApiService._internal();
  factory StatisticsApiService() => instance;
  StatisticsApiService._internal();

  /// Get user's dining statistics
  Future<ApiStatistics> getStatistics() async {
    try {
      final response = await ApiClient.get('/statistics');
      final data = ApiClient.handleResponse(response);
      return ApiStatistics.fromJson(data);
    } catch (e) {
      throw ApiException('Failed to fetch statistics: $e');
    }
  }
}
