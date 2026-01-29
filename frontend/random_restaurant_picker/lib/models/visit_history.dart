class VisitHistory {
  final int? id;
  final String restaurantId;
  final DateTime visitDate;
  final double? personalRating;
  final String? notes;
  final List<String> photos;

  VisitHistory({
    this.id,
    required this.restaurantId,
    required this.visitDate,
    this.personalRating,
    this.notes,
    this.photos = const [],
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'restaurantId': restaurantId,
    'visitDate': visitDate.millisecondsSinceEpoch,
    'personalRating': personalRating,
    'notes': notes,
    'photos': photos.join(','),
  };

  factory VisitHistory.fromJson(Map<String, dynamic> json) => VisitHistory(
    id: json['id'] as int?,
    restaurantId: json['restaurantId'] as String,
    visitDate: DateTime.fromMillisecondsSinceEpoch(json['visitDate'] as int),
    personalRating: (json['personalRating'] as num?)?.toDouble(),
    notes: json['notes'] as String?,
    photos: json['photos'] != null 
      ? (json['photos'] as String).split(',').where((s) => s.isNotEmpty).toList()
      : [],
  );
}
