import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../services/database_helper.dart';
import '../data/sample_restaurants.dart';
import 'result_screen.dart';

class MapScreen extends StatefulWidget {
  static const routeName = '/map';
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  List<Restaurant> _restaurants = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRestaurants();
  }

  Future<void> _loadRestaurants() async {
    try {
      final restaurants = await DatabaseHelper.instance.getAllRestaurants();
      setState(() {
        _restaurants = restaurants.where((r) => r.hasLocation).toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Restaurant Map'),
        actions: [
          if (_restaurants.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.my_location),
              onPressed: () {
                // Center on first restaurant
                if (_restaurants.isNotEmpty) {
                  _mapController.move(
                    LatLng(_restaurants.first.latitude!, _restaurants.first.longitude!),
                    13,
                  );
                }
              },
            ),
        ],
      ),
      body: _restaurants.isEmpty
          ? const Center(
              child: Text('No restaurants with locations available'),
            )
          : FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: _restaurants.isNotEmpty
                    ? LatLng(_restaurants.first.latitude!, _restaurants.first.longitude!)
                    : const LatLng(22.3193, 114.1694), // Hong Kong center
                initialZoom: 12,
                minZoom: 10,
                maxZoom: 18,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.random_restaurant_picker',
                ),
                MarkerLayer(
                  markers: _restaurants.map((restaurant) {
                    return Marker(
                      point: LatLng(restaurant.latitude!, restaurant.longitude!),
                      width: 40,
                      height: 40,
                      child: GestureDetector(
                        onTap: () {
                          _showRestaurantDetails(restaurant);
                        },
                        child: const Icon(
                          Icons.location_on,
                          color: Colors.red,
                          size: 40,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
    );
  }

  void _showRestaurantDetails(Restaurant restaurant) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              restaurant.name,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text('${restaurant.cuisine} • ${restaurant.district}'),
            Text(restaurant.priceRange),
            const SizedBox(height: 8),
            Text(restaurant.address, style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(
                        context,
                        ResultScreen.routeName,
                        arguments: restaurant,
                      );
                    },
                    child: const Text('View Details'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
