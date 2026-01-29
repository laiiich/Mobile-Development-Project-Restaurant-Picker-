class Restaurant {
  final String id;
  final String name;
  final String cuisine;
  final String district;
  final String address;
  final String priceRange;
  final String photoUrl;
  final double rating;
  final int reviewCount;
  final String phoneNumber;
  final String openingHours;
  final List<String> photos;
  final double? latitude;
  final double? longitude;
  final int? favoritedAt; // Timestamp when favorited

  Restaurant({
    required this.id,
    required this.name,
    required this.cuisine,
    required this.district,
    required this.address,
    required this.priceRange,
    required this.photoUrl,
    this.rating = 4.0,
    this.reviewCount = 0,
    this.phoneNumber = '',
    this.openingHours = 'Open now • Closes 10:30 PM',
    this.photos = const [],
    this.latitude,
    this.longitude,
    this.favoritedAt,
  });

  bool get hasLocation => latitude != null && longitude != null;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'cuisine': cuisine,
    'district': district,
    'address': address,
    'priceRange': priceRange,
    'photoUrl': photoUrl,
    'rating': rating,
    'reviewCount': reviewCount,
    'phoneNumber': phoneNumber,
    'openingHours': openingHours,
    'photos': photos,
    'latitude': latitude,
    'longitude': longitude,
    'favoritedAt': favoritedAt,
  };

  factory Restaurant.fromJson(Map<String, dynamic> json) => Restaurant(
    id: json['id'] as String,
    name: json['name'] as String,
    cuisine: json['cuisine'] as String,
    district: json['district'] as String,
    address: json['address'] as String,
    priceRange: json['priceRange'] as String,
    photoUrl: json['photoUrl'] as String,
    rating: (json['rating'] as num?)?.toDouble() ?? 4.0,
    reviewCount: json['reviewCount'] as int? ?? 0,
    phoneNumber: json['phoneNumber'] as String? ?? '',
    openingHours: json['openingHours'] as String? ?? 'Open now • Closes 10:30 PM',
    photos: (json['photos'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
    latitude: (json['latitude'] as num?)?.toDouble(),
    longitude: (json['longitude'] as num?)?.toDouble(),
    favoritedAt: json['favoritedAt'] as int?,
  );
}

final List<Restaurant> sampleRestaurants = [
  Restaurant(
    id: 'r1',
    name: 'Siuuuu Restaurant',
    cuisine: 'Portugese',
    district: 'Central',
    address: '23 Queen\'s Rd, Central',
    priceRange: '100 - 400',
    photoUrl: 'assets/placeholder.png',
    rating: 4.7,
    reviewCount: 342,
    phoneNumber: '+852 2123 4567',
    openingHours: 'Open now • Closes 11:00 PM',
    photos: ['assets/placeholder.png', 'assets/placeholder.png', 'assets/placeholder.png'],
  ),
  Restaurant(
    id: 'r2',
    name: 'Superidol Noodles',
    cuisine: 'Sichuan',
    district: 'Mong Kok',
    address: '45 goodmorning, Mong Kok',
    priceRange: '40 - 100',
    photoUrl: 'assets/placeholder.png',
    rating: 4.5,
    reviewCount: 289,
    phoneNumber: '+852 2234 5678',
    openingHours: 'Open now • Closes 10:30 PM',
    photos: ['assets/placeholder.png', 'assets/placeholder.png'],
  ),
  Restaurant(
    id: 'r3',
    name: 'Sushi Long',
    cuisine: 'Japanese',
    district: 'Causeway Bay',
    address: '88 mmhm, Causeway Bay',
    priceRange: '100 - 300',
    photoUrl: 'assets/placeholder.png',
    rating: 4.8,
    reviewCount: 456,
    phoneNumber: '+852 2345 6789',
    openingHours: 'Open now • Closes 12:00 AM',
    photos: ['assets/placeholder.png', 'assets/placeholder.png', 'assets/placeholder.png', 'assets/placeholder.png'],
  ),
  Restaurant(
    id: 'r4',
    name: 'Golden Dragon Dim Sum',
    cuisine: 'Cantonese',
    district: 'Tsim Sha Tsui',
    address: '12 Nathan Road, TST',
    priceRange: '80 - 200',
    photoUrl: 'assets/placeholder.png',
    rating: 4.6,
    reviewCount: 512,
    phoneNumber: '+852 2456 7890',
    openingHours: 'Open now • Closes 9:30 PM',
    photos: ['assets/placeholder.png', 'assets/placeholder.png', 'assets/placeholder.png'],
  ),
  Restaurant(
    id: 'r5',
    name: 'Seoul Kitchen',
    cuisine: 'Korean',
    district: 'Wan Chai',
    address: '56 Lockhart Road, Wan Chai',
    priceRange: '120 - 350',
    photoUrl: 'assets/placeholder.png',
    rating: 4.4,
    reviewCount: 198,
    phoneNumber: '+852 2567 8901',
    openingHours: 'Open now • Closes 11:30 PM',
    photos: ['assets/placeholder.png', 'assets/placeholder.png'],
  ),
];
