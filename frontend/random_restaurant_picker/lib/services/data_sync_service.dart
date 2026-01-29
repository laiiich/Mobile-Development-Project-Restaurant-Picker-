import '../services/database_helper.dart';
import '../services/auth_service.dart';
import '../services/favorites_api_service.dart';
import '../services/collections_api_service.dart';
import '../services/visits_api_service.dart';
import '../services/recent_picks_api_service.dart';
import '../services/api_client.dart';

/// Service to sync local data with backend
class DataSyncService {
  static final DataSyncService instance = DataSyncService._internal();
  factory DataSyncService() => instance;
  DataSyncService._internal();

  bool _isSyncing = false;
  DateTime? _lastSyncTime;

  bool get isSyncing => _isSyncing;
  DateTime? get lastSyncTime => _lastSyncTime;

  /// Sync all user data (favorites, collections, visits)
  Future<SyncResult> syncAll() async {
    if (_isSyncing) {
      return SyncResult(
        success: false,
        message: 'Sync already in progress',
      );
    }

    // Check if user is logged in and token exists
    if (!AuthService.instance.isLoggedIn) {
      return SyncResult(
        success: false,
        message: 'Not logged in. Please login to sync data.',
      );
    }

    // Verify token exists
    final hasToken = await ApiClient.isAuthenticated();
    if (!hasToken) {
      return SyncResult(
        success: false,
        message: 'Authentication expired. Please login again.',
      );
    }

    _isSyncing = true;

    try {
      // Sync favorites
      await _syncFavorites();

      // Sync collections
      await _syncCollections();

      // Sync visit history
      await _syncVisits();

      // Sync recent picks
      await _syncRecentPicks();

      _lastSyncTime = DateTime.now();

      return SyncResult(
        success: true,
        message: 'Data synced successfully',
        syncTime: _lastSyncTime!,
      );
    } on ApiException catch (e) {
      // Check if it's an authentication error
      if (e.statusCode == 401 || e.message.contains('Not authenticated') || e.message.contains('Token')) {
        return SyncResult(
          success: false,
          message: 'Session expired. Please login again.',
        );
      }
      return SyncResult(
        success: false,
        message: 'API Error: ${e.message}',
      );
    } catch (e) {
      return SyncResult(
        success: false,
        message: 'Sync failed: $e',
      );
    } finally {
      _isSyncing = false;
    }
  }

  /// Sync favorites with backend
  Future<void> _syncFavorites() async {
    try {
      // Get local favorites (returns full Restaurant objects)
      final localFavorites = await DatabaseHelper.instance.getFavorites();

      // Sync to backend (extract just the IDs)
      await FavoritesApiService.instance.syncFavorites(
        localFavorites.map((r) => r.id).toList(),
      );

      // Get backend favorites (might have favorites from other devices)
      final backendFavorites = await FavoritesApiService.instance.getFavorites();

      // Add backend-only favorites to local database
      for (final restaurantId in backendFavorites) {
        final exists = localFavorites.any((r) => r.id == restaurantId);
        if (!exists) {
          // Mark as favorite in local database if restaurant exists
          final isFav = await DatabaseHelper.instance.isFavorite(restaurantId);
          if (!isFav) {
            try {
              await DatabaseHelper.instance.toggleFavorite(restaurantId);
            } catch (e) {
              // Restaurant might not exist in local database yet
            }
          }
        }
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Sync collections with backend
  Future<void> _syncCollections() async {
    try {
      // Get local collections
      final localCollections = await DatabaseHelper.instance.getAllCollections();

      // Sync to backend
      await CollectionsApiService.instance.syncCollections(localCollections);

      // Note: Full bidirectional sync would require more complex logic
      // to merge collections and their items from both sources
    } catch (e) {
      rethrow;
    }
  }

  /// Sync visit history with backend
  Future<void> _syncVisits() async {
    try {
      // Get local visits
      final localVisits = await DatabaseHelper.instance.getAllVisits();

      // Sync to backend
      await VisitsApiService.instance.syncVisits(localVisits);

      // Note: Full bidirectional sync would require merging visits from both sources
    } catch (e) {
      rethrow;
    }
  }

  /// Sync recent picks with backend
  Future<void> _syncRecentPicks() async {
    try {
      // Get local recent picks
      final localPicks = await DatabaseHelper.instance.getRecentPicks();
      final restaurantIds = localPicks.map((r) => r.id).toList();

      // Sync to backend
      if (restaurantIds.isNotEmpty) {
        await RecentPicksApiService.instance.syncRecentPicks(restaurantIds);
      }

      // Get backend recent picks
      final backendPicks = await RecentPicksApiService.instance.getRecentPicks();

      // Merge with local (backend takes precedence if logged in)
      // Clear local picks and add backend picks
      if (backendPicks.isNotEmpty) {
        // Note: We keep local picks as-is since recent picks are updated frequently
        // Backend serves as backup when reinstalling app
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Manual trigger for sync
  Future<SyncResult> manualSync() async {
    return await syncAll();
  }

  /// Auto-sync on app start if logged in
  Future<void> autoSyncOnStart() async {
    if (AuthService.instance.isLoggedIn) {
      // Run sync in background without blocking app start
      syncAll().then((result) {
        // Sync completed
      }).catchError((error) {
        // Sync failed
      });
    }
  }
}

/// Result of a sync operation
class SyncResult {
  final bool success;
  final String message;
  final DateTime? syncTime;
  final Map<String, dynamic>? details;

  SyncResult({
    required this.success,
    required this.message,
    this.syncTime,
    this.details,
  });
}
