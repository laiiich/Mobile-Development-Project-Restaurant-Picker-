import 'package:flutter/material.dart';

class RestaurantCollection {
  final int? id;
  final String name;
  final String icon;
  final int color;
  final DateTime createdAt;
  int restaurantCount;

  RestaurantCollection({
    this.id,
    required this.name,
    this.icon = 'folder',
    this.color = 0xFF6750A4, // Material 3 primary color
    DateTime? createdAt,
    this.restaurantCount = 0,
  }) : createdAt = createdAt ?? DateTime.now();

  Color get colorValue => Color(color);

  IconData get iconData {
    switch (icon) {
      case 'favorite':
        return Icons.favorite;
      case 'star':
        return Icons.star;
      case 'restaurant':
        return Icons.restaurant;
      case 'local_dining':
        return Icons.local_dining;
      case 'fastfood':
        return Icons.fastfood;
      case 'cake':
        return Icons.cake;
      case 'coffee':
        return Icons.coffee;
      case 'wine_bar':
        return Icons.wine_bar;
      case 'celebration':
        return Icons.celebration;
      case 'attach_money':
        return Icons.attach_money;
      case 'weekend':
        return Icons.weekend;
      case 'nightlife':
        return Icons.nightlife_outlined;
      case 'brunch_dining':
        return Icons.brunch_dining;
      default:
        return Icons.folder;
    }
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'icon': icon,
    'color': color,
    'createdAt': createdAt.millisecondsSinceEpoch,
  };

  factory RestaurantCollection.fromJson(Map<String, dynamic> json) => RestaurantCollection(
    id: json['id'] as int?,
    name: json['name'] as String,
    icon: json['icon'] as String? ?? 'folder',
    color: json['color'] as int? ?? 0xFF6750A4,
    createdAt: DateTime.fromMillisecondsSinceEpoch(json['createdAt'] as int),
    restaurantCount: json['restaurantCount'] as int? ?? 0,
  );
}

// Predefined collection templates
class CollectionTemplates {
  static List<Map<String, dynamic>> get templates => [
    {'name': 'Date Night', 'icon': 'favorite', 'color': 0xFFE91E63},
    {'name': 'Budget Eats', 'icon': 'attach_money', 'color': 0xFF4CAF50},
    {'name': 'Fine Dining', 'icon': 'star', 'color': 0xFFFFB300},
    {'name': 'Quick Bites', 'icon': 'fastfood', 'color': 0xFFFF5722},
    {'name': 'Weekend Spots', 'icon': 'weekend', 'color': 0xFF2196F3},
    {'name': 'Try Next', 'icon': 'restaurant', 'color': 0xFF9C27B0},
    {'name': 'Coffee & Desserts', 'icon': 'coffee', 'color': 0xFF795548},
    {'name': 'Nightlife', 'icon': 'nightlife', 'color': 0xFF673AB7},
    {'name': 'Brunch Places', 'icon': 'brunch_dining', 'color': 0xFFFF9800},
    {'name': 'Special Occasions', 'icon': 'celebration', 'color': 0xFFF44336},
  ];
}
