import 'package:flutter/material.dart';
import '../data/sample_restaurants.dart';
import '../l10n/l10n_extensions.dart';

class ComparisonScreen extends StatelessWidget {
  static const routeName = '/comparison';
  
  const ComparisonScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final restaurants = ModalRoute.of(context)?.settings.arguments as List<Restaurant>?;
    
    if (restaurants == null || restaurants.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(context.t('compare_restaurants'))),
        body: Center(child: Text(context.t('no_restaurants_selected'))),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(context.t('compare_restaurants')),
      ),
      body: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: restaurants.map((restaurant) => _buildComparisonCard(context, restaurant)).toList(),
        ),
      ),
    );
  }

  Widget _buildComparisonCard(BuildContext context, Restaurant restaurant) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.85,
      margin: const EdgeInsets.all(16),
      child: Card(
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Restaurant Name
              Text(
                restaurant.name,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              
              // Rating
              _buildComparisonRow(
                context,
                'Rating',
                Icons.star,
                Colors.amber,
                restaurant.rating.toStringAsFixed(2),
              ),
              const Divider(),
              
              // Price Range
              _buildComparisonRow(
                context,
                'Price Range',
                Icons.attach_money,
                Colors.green,
                restaurant.priceRange,
              ),
              const Divider(),
              
              // Cuisine
              _buildComparisonRow(
                context,
                'Cuisine',
                Icons.restaurant_menu,
                Colors.blue,
                restaurant.cuisine,
              ),
              const Divider(),
              
              // District
              _buildComparisonRow(
                context,
                'District',
                Icons.location_on,
                Colors.red,
                restaurant.district,
              ),
              const Divider(),
              
              // Reviews
              _buildComparisonRow(
                context,
                'Reviews',
                Icons.rate_review,
                Colors.purple,
                '${restaurant.reviewCount} reviews',
              ),
              const Divider(),
              
              // Opening Hours
              _buildComparisonRow(
                context,
                'Opening Hours',
                Icons.access_time,
                Colors.orange,
                restaurant.openingHours,
              ),
              const Divider(),
              
              // Address
              _buildComparisonRow(
                context,
                'Address',
                Icons.map,
                Colors.teal,
                restaurant.address,
              ),
              
              const SizedBox(height: 24),
              
              // Pick This Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop(restaurant);
                  },
                  icon: const Icon(Icons.check_circle),
                  label: Text(context.t('pick_this_one')),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildComparisonRow(
    BuildContext context,
    String label,
    IconData icon,
    Color iconColor,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: iconColor),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(left: 28),
            child: Text(
              value,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}
