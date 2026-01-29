import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../data/sample_restaurants.dart';
import '../models/collection.dart';
import '../models/visit_history.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('restaurants.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 4, // Incremented version for favoritedAt timestamp
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // Restaurants table
    await db.execute('''
      CREATE TABLE restaurants (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        cuisine TEXT NOT NULL,
        district TEXT NOT NULL,
        address TEXT NOT NULL,
        priceRange TEXT NOT NULL,
        photoUrl TEXT,
        rating REAL DEFAULT 4.0,
        reviewCount INTEGER DEFAULT 0,
        phoneNumber TEXT,
        openingHours TEXT,
        isFavorite INTEGER DEFAULT 0,
        favoritedAt INTEGER,
        latitude REAL,
        longitude REAL
      )
    ''');

    // Create indexes for better query performance
    await db.execute('CREATE INDEX idx_restaurant_name ON restaurants(name)');
    await db.execute('CREATE INDEX idx_restaurant_district ON restaurants(district)');
    await db.execute('CREATE INDEX idx_restaurant_cuisine ON restaurants(cuisine)');
    await db.execute('CREATE INDEX idx_restaurant_rating ON restaurants(rating)');
    await db.execute('CREATE INDEX idx_restaurant_favorite ON restaurants(isFavorite)');

    // Recent picks history table
    await db.execute('''
      CREATE TABLE recent_picks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        restaurantId TEXT NOT NULL,
        pickedAt INTEGER NOT NULL,
        FOREIGN KEY (restaurantId) REFERENCES restaurants (id)
      )
    ''');

    // Index for recent picks
    await db.execute('CREATE INDEX idx_recent_picks_date ON recent_picks(pickedAt DESC)');

    // Collections table (Phase 3)
    await db.execute('''
      CREATE TABLE collections (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        icon TEXT,
        color INTEGER,
        createdAt INTEGER NOT NULL
      )
    ''');

    // Collection items (many-to-many relationship)
    await db.execute('''
      CREATE TABLE collection_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        collectionId INTEGER NOT NULL,
        restaurantId TEXT NOT NULL,
        addedAt INTEGER NOT NULL,
        FOREIGN KEY (collectionId) REFERENCES collections (id) ON DELETE CASCADE,
        FOREIGN KEY (restaurantId) REFERENCES restaurants (id) ON DELETE CASCADE
      )
    ''');

    // Visit history table (Phase 3)
    await db.execute('''
      CREATE TABLE visit_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        restaurantId TEXT NOT NULL,
        visitDate INTEGER NOT NULL,
        personalRating REAL,
        notes TEXT,
        photos TEXT,
        FOREIGN KEY (restaurantId) REFERENCES restaurants (id) ON DELETE CASCADE
      )
    ''');

    // Indexes for Phase 3 tables
    await db.execute('CREATE INDEX idx_collection_items_collection ON collection_items(collectionId)');
    await db.execute('CREATE INDEX idx_collection_items_restaurant ON collection_items(restaurantId)');
    await db.execute('CREATE INDEX idx_visit_history_restaurant ON visit_history(restaurantId)');
    await db.execute('CREATE INDEX idx_visit_history_date ON visit_history(visitDate DESC)');
  }

  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Add latitude and longitude columns
      await db.execute('ALTER TABLE restaurants ADD COLUMN latitude REAL');
      await db.execute('ALTER TABLE restaurants ADD COLUMN longitude REAL');
    }
    
    if (oldVersion < 3) {
      // Add Phase 3 tables
      await db.execute('''
        CREATE TABLE collections (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          icon TEXT,
          color INTEGER,
          createdAt INTEGER NOT NULL
        )
      ''');

      await db.execute('''
        CREATE TABLE collection_items (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          collectionId INTEGER NOT NULL,
          restaurantId TEXT NOT NULL,
          addedAt INTEGER NOT NULL,
          FOREIGN KEY (collectionId) REFERENCES collections (id) ON DELETE CASCADE,
          FOREIGN KEY (restaurantId) REFERENCES restaurants (id) ON DELETE CASCADE
        )
      ''');

      await db.execute('''
        CREATE TABLE visit_history (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          restaurantId TEXT NOT NULL,
          visitDate INTEGER NOT NULL,
          personalRating REAL,
          notes TEXT,
          photos TEXT,
          FOREIGN KEY (restaurantId) REFERENCES restaurants (id) ON DELETE CASCADE
        )
      ''');

      await db.execute('CREATE INDEX idx_collection_items_collection ON collection_items(collectionId)');
      await db.execute('CREATE INDEX idx_collection_items_restaurant ON collection_items(restaurantId)');
      await db.execute('CREATE INDEX idx_visit_history_restaurant ON visit_history(restaurantId)');
      await db.execute('CREATE INDEX idx_visit_history_date ON visit_history(visitDate DESC)');
    }
    
    if (oldVersion < 4) {
      // Add favoritedAt timestamp for "Recently Added to Favorites" filter
      try {
        await db.execute('ALTER TABLE restaurants ADD COLUMN favoritedAt INTEGER');
      } catch (e) {
        // Column already exists, ignore error
      }
    }
  }

  // Insert a restaurant
  Future<void> insertRestaurant(Restaurant restaurant) async {
    final db = await database;
    await db.insert(
      'restaurants',
      {
        'id': restaurant.id,
        'name': restaurant.name,
        'cuisine': restaurant.cuisine,
        'district': restaurant.district,
        'address': restaurant.address,
        'priceRange': restaurant.priceRange,
        'photoUrl': restaurant.photoUrl,
        'rating': restaurant.rating,
        'reviewCount': restaurant.reviewCount,
        'phoneNumber': restaurant.phoneNumber,
        'openingHours': restaurant.openingHours,
        'isFavorite': 0,
        'latitude': restaurant.latitude,
        'longitude': restaurant.longitude,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Insert multiple restaurants (batch)
  Future<void> insertRestaurants(List<Restaurant> restaurants) async {
    final db = await database;
    final batch = db.batch();

    for (final restaurant in restaurants) {
      batch.insert(
        'restaurants',
        {
          'id': restaurant.id,
          'name': restaurant.name,
          'cuisine': restaurant.cuisine,
          'district': restaurant.district,
          'address': restaurant.address,
          'priceRange': restaurant.priceRange,
          'photoUrl': restaurant.photoUrl,
          'rating': restaurant.rating,
          'reviewCount': restaurant.reviewCount,
          'phoneNumber': restaurant.phoneNumber,
          'openingHours': restaurant.openingHours,
          'isFavorite': 0,
          'latitude': restaurant.latitude,
          'longitude': restaurant.longitude,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }

  // Get all restaurants
  Future<List<Restaurant>> getAllRestaurants() async {
    final db = await database;
    final result = await db.query('restaurants', orderBy: 'name ASC');
    
    return result.map((map) => Restaurant(
      id: map['id'] as String,
      name: map['name'] as String,
      cuisine: map['cuisine'] as String,
      district: map['district'] as String,
      address: map['address'] as String,
      priceRange: map['priceRange'] as String,
      photoUrl: map['photoUrl'] as String? ?? '',
      rating: (map['rating'] as num?)?.toDouble() ?? 4.0,
      reviewCount: map['reviewCount'] as int? ?? 0,
      phoneNumber: map['phoneNumber'] as String? ?? '',
      openingHours: map['openingHours'] as String? ?? 'Open now',
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
    )).toList();
  }

  // Search restaurants
  Future<List<Restaurant>> searchRestaurants(String query) async {
    final db = await database;
    final result = await db.query(
      'restaurants',
      where: 'name LIKE ? OR cuisine LIKE ? OR district LIKE ?',
      whereArgs: ['%$query%', '%$query%', '%$query%'],
    );
    
    return result.map((map) => Restaurant(
      id: map['id'] as String,
      name: map['name'] as String,
      cuisine: map['cuisine'] as String,
      district: map['district'] as String,
      address: map['address'] as String,
      priceRange: map['priceRange'] as String,
      photoUrl: map['photoUrl'] as String? ?? '',
      rating: (map['rating'] as num?)?.toDouble() ?? 4.0,
      reviewCount: map['reviewCount'] as int? ?? 0,
      phoneNumber: map['phoneNumber'] as String? ?? '',
      openingHours: map['openingHours'] as String? ?? 'Open now',
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
    )).toList();
  }

  // Toggle favorite
  Future<void> toggleFavorite(String restaurantId) async {
    final db = await database;
    final result = await db.query(
      'restaurants',
      where: 'id = ?',
      whereArgs: [restaurantId],
    );

    if (result.isNotEmpty) {
      final isFavorite = result.first['isFavorite'] as int;
      final newFavoriteStatus = isFavorite == 1 ? 0 : 1;
      
      await db.update(
        'restaurants',
        {
          'isFavorite': newFavoriteStatus,
          'favoritedAt': newFavoriteStatus == 1 ? DateTime.now().millisecondsSinceEpoch : null,
        },
        where: 'id = ?',
        whereArgs: [restaurantId],
      );
    }
  }

  // Get favorites
  Future<List<Restaurant>> getFavorites() async {
    final db = await database;
    final result = await db.query(
      'restaurants',
      where: 'isFavorite = ?',
      whereArgs: [1],
    );
    
    return result.map((map) => Restaurant(
      id: map['id'] as String,
      name: map['name'] as String,
      cuisine: map['cuisine'] as String,
      district: map['district'] as String,
      address: map['address'] as String,
      priceRange: map['priceRange'] as String,
      photoUrl: map['photoUrl'] as String? ?? '',
      rating: (map['rating'] as num?)?.toDouble() ?? 4.0,
      reviewCount: map['reviewCount'] as int? ?? 0,
      phoneNumber: map['phoneNumber'] as String? ?? '',
      openingHours: map['openingHours'] as String? ?? 'Open now',
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
    )).toList();
  }

  // Check if restaurant is favorite
  Future<bool> isFavorite(String restaurantId) async {
    final db = await database;
    final result = await db.query(
      'restaurants',
      where: 'id = ? AND isFavorite = ?',
      whereArgs: [restaurantId, 1],
    );
    return result.isNotEmpty;
  }

  // Add to recent picks
  Future<void> addRecentPick(String restaurantId) async {
    final db = await database;
    await db.insert('recent_picks', {
      'restaurantId': restaurantId,
      'pickedAt': DateTime.now().millisecondsSinceEpoch,
    });

    // Keep only last 10 picks
    await db.delete(
      'recent_picks',
      where: 'id NOT IN (SELECT id FROM recent_picks ORDER BY pickedAt DESC LIMIT 10)',
    );
  }

  // Get recent picks
  Future<List<Restaurant>> getRecentPicks() async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT r.* FROM restaurants r
      INNER JOIN recent_picks rp ON r.id = rp.restaurantId
      ORDER BY rp.pickedAt DESC
      LIMIT 10
    ''');
    
    return result.map((map) => Restaurant(
      id: map['id'] as String,
      name: map['name'] as String,
      cuisine: map['cuisine'] as String,
      district: map['district'] as String,
      address: map['address'] as String,
      priceRange: map['priceRange'] as String,
      photoUrl: map['photoUrl'] as String? ?? '',
      rating: (map['rating'] as num?)?.toDouble() ?? 4.0,
      reviewCount: map['reviewCount'] as int? ?? 0,
      phoneNumber: map['phoneNumber'] as String? ?? '',
      openingHours: map['openingHours'] as String? ?? 'Open now',
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
    )).toList();
  }

  // Clear recent picks
  Future<void> clearRecentPicks() async {
    final db = await database;
    await db.delete('recent_picks');
  }

  // Check if database is empty (first launch)
  Future<bool> isDatabaseEmpty() async {
    final db = await database;
    final result = await db.query('restaurants', limit: 1);
    return result.isEmpty;
  }

  // Clear all data (for testing/reload)
  Future<void> clearAllData() async {
    final db = await database;
    await db.delete('restaurants');
    await db.delete('recent_picks');
  }

  // ========== COLLECTIONS METHODS (Phase 3) ==========

  // Create a new collection
  Future<int> createCollection(RestaurantCollection collection) async {
    final db = await database;
    return await db.insert('collections', collection.toJson());
  }

  // Get all collections
  Future<List<RestaurantCollection>> getAllCollections() async {
    final db = await database;
    final result = await db.query('collections', orderBy: 'createdAt DESC');
    
    // Get restaurant count for each collection
    final collections = <RestaurantCollection>[];
    for (final map in result) {
      final collection = RestaurantCollection.fromJson(map);
      final countResult = await db.query(
        'collection_items',
        where: 'collectionId = ?',
        whereArgs: [collection.id],
      );
      collection.restaurantCount = countResult.length;
      collections.add(collection);
    }
    
    return collections;
  }

  // Update collection
  Future<void> updateCollection(RestaurantCollection collection) async {
    final db = await database;
    await db.update(
      'collections',
      collection.toJson(),
      where: 'id = ?',
      whereArgs: [collection.id],
    );
  }

  // Delete collection
  Future<void> deleteCollection(int collectionId) async {
    final db = await database;
    await db.delete('collections', where: 'id = ?', whereArgs: [collectionId]);
    // collection_items will be deleted automatically due to CASCADE
  }

  // Add restaurant to collection
  Future<void> addToCollection(int collectionId, String restaurantId) async {
    final db = await database;
    
    // Check if already exists
    final existing = await db.query(
      'collection_items',
      where: 'collectionId = ? AND restaurantId = ?',
      whereArgs: [collectionId, restaurantId],
    );
    
    if (existing.isEmpty) {
      await db.insert('collection_items', {
        'collectionId': collectionId,
        'restaurantId': restaurantId,
        'addedAt': DateTime.now().millisecondsSinceEpoch,
      });
    }
  }

  // Remove restaurant from collection
  Future<void> removeFromCollection(int collectionId, String restaurantId) async {
    final db = await database;
    await db.delete(
      'collection_items',
      where: 'collectionId = ? AND restaurantId = ?',
      whereArgs: [collectionId, restaurantId],
    );
  }

  // Get restaurants in a collection
  Future<List<Restaurant>> getCollectionRestaurants(int collectionId) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT r.* FROM restaurants r
      INNER JOIN collection_items ci ON r.id = ci.restaurantId
      WHERE ci.collectionId = ?
      ORDER BY ci.addedAt DESC
    ''', [collectionId]);
    
    return result.map((map) => Restaurant(
      id: map['id'] as String,
      name: map['name'] as String,
      cuisine: map['cuisine'] as String,
      district: map['district'] as String,
      address: map['address'] as String,
      priceRange: map['priceRange'] as String,
      photoUrl: map['photoUrl'] as String? ?? '',
      rating: (map['rating'] as num?)?.toDouble() ?? 4.0,
      reviewCount: map['reviewCount'] as int? ?? 0,
      phoneNumber: map['phoneNumber'] as String? ?? '',
      openingHours: map['openingHours'] as String? ?? 'Open now',
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
    )).toList();
  }

  // Check if restaurant is in collection
  Future<bool> isInCollection(int collectionId, String restaurantId) async {
    final db = await database;
    final result = await db.query(
      'collection_items',
      where: 'collectionId = ? AND restaurantId = ?',
      whereArgs: [collectionId, restaurantId],
    );
    return result.isNotEmpty;
  }

  // Get collections containing a restaurant
  Future<List<RestaurantCollection>> getRestaurantCollections(String restaurantId) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT c.* FROM collections c
      INNER JOIN collection_items ci ON c.id = ci.collectionId
      WHERE ci.restaurantId = ?
      ORDER BY c.name ASC
    ''', [restaurantId]);
    
    return result.map((map) => RestaurantCollection.fromJson(map)).toList();
  }

  // ========== VISIT HISTORY METHODS (Phase 3) ==========

  // Add visit history
  Future<int> addVisit(VisitHistory visit) async {
    final db = await database;
    return await db.insert('visit_history', visit.toJson());
  }

  // Get all visits for a restaurant
  Future<List<VisitHistory>> getRestaurantVisits(String restaurantId) async {
    final db = await database;
    final result = await db.query(
      'visit_history',
      where: 'restaurantId = ?',
      whereArgs: [restaurantId],
      orderBy: 'visitDate DESC',
    );
    
    return result.map((map) => VisitHistory.fromJson(map)).toList();
  }

  // Get all visits (for timeline/history screen)
  Future<List<VisitHistory>> getAllVisits() async {
    final db = await database;
    final result = await db.query(
      'visit_history',
      orderBy: 'visitDate DESC',
    );
    
    return result.map((map) => VisitHistory.fromJson(map)).toList();
  }

  // Update visit
  Future<void> updateVisit(VisitHistory visit) async {
    final db = await database;
    await db.update(
      'visit_history',
      visit.toJson(),
      where: 'id = ?',
      whereArgs: [visit.id],
    );
  }

  // Delete visit
  Future<void> deleteVisit(int visitId) async {
    final db = await database;
    await db.delete('visit_history', where: 'id = ?', whereArgs: [visitId]);
  }

  // Check if restaurant has been visited
  Future<bool> hasVisited(String restaurantId) async {
    final db = await database;
    final result = await db.query(
      'visit_history',
      where: 'restaurantId = ?',
      whereArgs: [restaurantId],
      limit: 1,
    );
    return result.isNotEmpty;
  }

  // Get visit count for a restaurant
  Future<int> getVisitCount(String restaurantId) async {
    final db = await database;
    final result = await db.query(
      'visit_history',
      where: 'restaurantId = ?',
      whereArgs: [restaurantId],
    );
    return result.length;
  }

  // Get statistics
  Future<Map<String, dynamic>> getStatistics() async {
    final db = await database;
    
    // Total visits
    final totalVisits = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM visit_history')
    ) ?? 0;
    
    // Unique restaurants visited
    final uniqueRestaurants = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(DISTINCT restaurantId) FROM visit_history')
    ) ?? 0;
    
    // Favorite cuisines (from visited restaurants)
    final cuisineStats = await db.rawQuery('''
      SELECT r.cuisine, COUNT(*) as count
      FROM visit_history vh
      INNER JOIN restaurants r ON vh.restaurantId = r.id
      GROUP BY r.cuisine
      ORDER BY count DESC
      LIMIT 5
    ''');
    
    // Favorite districts
    final districtStats = await db.rawQuery('''
      SELECT r.district, COUNT(*) as count
      FROM visit_history vh
      INNER JOIN restaurants r ON vh.restaurantId = r.id
      GROUP BY r.district
      ORDER BY count DESC
      LIMIT 5
    ''');
    
    // Price range distribution
    final priceStats = await db.rawQuery('''
      SELECT r.priceRange, COUNT(*) as count
      FROM visit_history vh
      INNER JOIN restaurants r ON vh.restaurantId = r.id
      GROUP BY r.priceRange
      ORDER BY count DESC
    ''');
    
    return {
      'totalVisits': totalVisits,
      'uniqueRestaurants': uniqueRestaurants,
      'favoriteCuisines': cuisineStats,
      'favoriteDistricts': districtStats,
      'priceRangeDistribution': priceStats,
    };
  }

  // Close database
  Future<void> close() async {
    final db = await _database;
    if (db != null) {
      await db.close();
    }
  }
}
