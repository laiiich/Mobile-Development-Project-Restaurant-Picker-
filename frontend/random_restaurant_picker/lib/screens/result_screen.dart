import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'dart:math';
import '../data/sample_restaurants.dart';
import '../services/database_helper.dart';
import '../models/visit_history.dart';
import '../l10n/l10n_extensions.dart';

class ResultScreen extends StatefulWidget {
  static const routeName = '/result';
  const ResultScreen({super.key});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  bool _isFavorite = false;
  bool _isLoadingFavorite = true;

  // Helper method to safely trigger haptic feedback
  void _haptic(void Function() feedback) {
    try {
      feedback();
    } catch (e) {
      // Haptic feedback not available on this platform
    }
  }

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeOut));
    
    _animationController.forward();
  }

  void _loadFavoriteStatus(String restaurantId) async {
    try {
      final isFav = await DatabaseHelper.instance.isFavorite(restaurantId);
      setState(() {
        _isFavorite = isFav;
        _isLoadingFavorite = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingFavorite = false;
      });
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _toggleFavorite(Restaurant restaurant) async {
    _haptic(() => HapticFeedback.lightImpact());
    try {
      await DatabaseHelper.instance.toggleFavorite(restaurant.id);
      final isFav = await DatabaseHelper.instance.isFavorite(restaurant.id);
      setState(() {
        _isFavorite = isFav;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isFav ? 'Added to favorites' : 'Removed from favorites'),
          duration: const Duration(seconds: 1),
        ),
      );
    } catch (e) {
      // Error toggling favorite
    }
  }

  void _shareRestaurant(Restaurant restaurant) async {
    _haptic(() => HapticFeedback.mediumImpact());
    await Share.share(
      '${restaurant.name}\n${restaurant.cuisine} • ${restaurant.district}\n${restaurant.address}\nRating: ${restaurant.rating.toStringAsFixed(2)}⭐ (${restaurant.reviewCount} reviews)',
      subject: 'Check out this restaurant!',
    );
  }

  void _pickAnotherRestaurant() async {
    _haptic(() => HapticFeedback.mediumImpact());
    
    try {
      // Get all restaurants from database
      final allRestaurants = await DatabaseHelper.instance.getAllRestaurants();
      
      if (allRestaurants.isEmpty) return;
      
      // Pick a random restaurant
      final rnd = Random();
      final newRestaurant = allRestaurants[rnd.nextInt(allRestaurants.length)];
      
      // Save to recent picks
      await DatabaseHelper.instance.addRecentPick(newRestaurant.id);
      
      // Reset animation and favorite status for new restaurant
      setState(() {
        _isLoadingFavorite = true;
      });
      
      _animationController.reset();
      _animationController.forward();
      
      // Navigate to result screen with new restaurant (replace current)
      if (mounted) {
        Navigator.of(context).pushReplacementNamed(
          ResultScreen.routeName,
          arguments: newRestaurant,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking restaurant: $e')),
        );
      }
    }
  }

  void _openDirections(Restaurant restaurant) async {
    _haptic(() => HapticFeedback.mediumImpact());
    
    // Debug logging
    print('Restaurant: ${restaurant.name}');
    print('Has location: ${restaurant.hasLocation}');
    print('Latitude: ${restaurant.latitude}');
    print('Longitude: ${restaurant.longitude}');
    
    if (!restaurant.hasLocation) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Location not available. Please clear app data and restart. (lat: ${restaurant.latitude}, lon: ${restaurant.longitude})')),
        );
      }
      return;
    }

    // Use geo: URI scheme which works on both Android and iOS
    // This will open the default maps app on the device
    final lat = restaurant.latitude;
    final lon = restaurant.longitude;
    
    // Try different URL schemes for better compatibility
    final urls = [
      'geo:$lat,$lon?q=$lat,$lon',  // Android geo intent
      'https://www.google.com/maps/search/?api=1&query=$lat,$lon',  // Google Maps web
      'https://maps.apple.com/?daddr=$lat,$lon',  // Apple Maps
    ];
    
    bool launched = false;
    for (final urlString in urls) {
      try {
        final url = Uri.parse(urlString);
        print('Trying to open: $urlString');
        
        if (await canLaunchUrl(url)) {
          await launchUrl(url, mode: LaunchMode.externalApplication);
          launched = true;
          print('Successfully launched: $urlString');
          break;
        }
      } catch (e) {
        print('Failed to launch $urlString: $e');
        continue;
      }
    }
    
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open maps. Please install Google Maps or another maps app.')),
      );
    }
  }

  void _showAddToCollectionDialog(Restaurant restaurant) async {
    final collections = await DatabaseHelper.instance.getAllCollections();
    
    if (!mounted) return;
    
    if (collections.isEmpty) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('No Collections'),
          content: const Text('Create a collection first to organize your restaurants.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/collections');
              },
              child: const Text('Create Collection'),
            ),
          ],
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add to Collection'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: collections.length,
            itemBuilder: (context, index) {
              final collection = collections[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: collection.colorValue,
                  child: Icon(collection.iconData, color: Colors.white, size: 20),
                ),
                title: Text(collection.name),
                subtitle: Text('${collection.restaurantCount} restaurants'),
                onTap: () async {
                  try {
                    await DatabaseHelper.instance.addToCollection(
                      collection.id!,
                      restaurant.id,
                    );
                    if (mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Added to ${collection.name}')),
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error: $e')),
                      );
                    }
                  }
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _showLogVisitDialog(Restaurant restaurant) {
    final notesController = TextEditingController();
    double rating = 4.0;
    DateTime selectedDate = DateTime.now();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Record my visit'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  restaurant.name,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 16),
                const Text('When did you visit?'),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) {
                      setDialogState(() => selectedDate = picked);
                    }
                  },
                  icon: const Icon(Icons.calendar_today),
                  label: Text(
                    '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                  ),
                ),
                const SizedBox(height: 16),
                const Text('Your rating'),
                const SizedBox(height: 8),
                RatingBar.builder(
                  initialRating: rating,
                  minRating: 1,
                  direction: Axis.horizontal,
                  itemCount: 5,
                  itemSize: 40,
                  itemBuilder: (context, _) => const Icon(
                    Icons.star,
                    color: Colors.amber,
                  ),
                  onRatingUpdate: (value) {
                    setDialogState(() => rating = value);
                  },
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: notesController,
                  decoration: const InputDecoration(
                    labelText: 'Notes (optional)',
                    hintText: 'What did you think?',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                try {
                  final visit = VisitHistory(
                    restaurantId: restaurant.id,
                    visitDate: selectedDate,
                    personalRating: rating,
                    notes: notesController.text.trim().isEmpty
                        ? null
                        : notesController.text.trim(),
                  );

                  await DatabaseHelper.instance.addVisit(visit);

                  if (mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Visit logged successfully')),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error: $e')),
                    );
                  }
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final restaurant = ModalRoute.of(context)!.settings.arguments as Restaurant?;
    if (restaurant == null) {
      return Scaffold(body: Center(child: Text(context.t('no_restaurant'))));
    }

    // Load favorite status when restaurant changes
    if (_isLoadingFavorite) {
      _loadFavoriteStatus(restaurant.id);
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.black.withOpacity(0.3),
        elevation: 0,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.5),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            onPressed: () => _shareRestaurant(restaurant),
            icon: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.share, color: Colors.white, size: 20),
            ),
          ),
          IconButton(
            onPressed: () => _toggleFavorite(restaurant),
            icon: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _isFavorite ? Icons.favorite : Icons.favorite_border,
                color: _isFavorite ? Colors.red : Colors.white,
                size: 20,
              ),
            ),
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: ListView(
            children: [
              // Hero image with gradient overlay
              Hero(
                tag: 'restaurant_${restaurant.id}',
                child: Stack(
                  children: [
                    Container(
                      height: 320,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.orange.shade300, Colors.deepOrange.shade400],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.restaurant,
                          size: 120,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    // Dark gradient overlay at bottom
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        height: 100,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withOpacity(0.7),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Restaurant name overlay
                    Positioned(
                      bottom: 16,
                      left: 20,
                      right: 20,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            restaurant.name,
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              shadows: [
                                const Shadow(
                                  blurRadius: 10.0,
                                  color: Colors.black45,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          // Rating display
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.secondary,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.star, color: Colors.white, size: 16),
                                const SizedBox(width: 4),
                                Text(
                                  '${restaurant.rating.toStringAsFixed(2)} (${restaurant.reviewCount} reviews)',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              // Restaurant details
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Tags
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        Chip(
                          avatar: const Icon(Icons.restaurant_menu, size: 16),
                          label: Text(restaurant.cuisine),
                        ),
                        Chip(
                          avatar: const Icon(Icons.location_on, size: 16),
                          label: Text(restaurant.district),
                        ),
                        Chip(
                          avatar: const Icon(Icons.attach_money, size: 16),
                          label: Text(restaurant.priceRange),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 20),
                    const Divider(),
                    const SizedBox(height: 12),
                    
                    // Info Section
                    _buildInfoTile(
                      context,
                      Icons.location_on,
                      context.t('address'),
                      restaurant.address,
                    ),
                    _buildInfoTile(
                      context,
                      Icons.access_time,
                      context.t('hours'),
                      restaurant.openingHours,
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Map view (if location available)
                    if (restaurant.hasLocation) ...[
                      Text(
                        'Location',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: SizedBox(
                          height: 200,
                          child: FlutterMap(
                            options: MapOptions(
                              initialCenter: LatLng(restaurant.latitude!, restaurant.longitude!),
                              initialZoom: 15,
                              interactionOptions: const InteractionOptions(
                                flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                              ),
                            ),
                            children: [
                              TileLayer(
                                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                userAgentPackageName: 'com.example.random_restaurant_picker',
                              ),
                              MarkerLayer(
                                markers: [
                                  Marker(
                                    point: LatLng(restaurant.latitude!, restaurant.longitude!),
                                    width: 40,
                                    height: 40,
                                    child: const Icon(
                                      Icons.location_on,
                                      color: Colors.red,
                                      size: 40,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                    
                    // Action buttons
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _openDirections(restaurant),
                        icon: const Icon(Icons.directions),
                        label: Text(context.t('get_direction')),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 12),
                    
                    // Add to Collection button
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => _showAddToCollectionDialog(restaurant),
                        icon: const Icon(Icons.folder_special),
                        label: const Text('Add to Collection'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 12),
                    
                    // Log Visit button
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => _showLogVisitDialog(restaurant),
                        icon: const Icon(Icons.history),
                        label: const Text('Record My Visit'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 12),
                    
                    // Pick another button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _pickAnotherRestaurant,
                        icon: const Icon(Icons.refresh),
                        label: Text(context.t('pick_another')),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
                          foregroundColor: Theme.of(context).colorScheme.onSecondaryContainer,
                        ),
                      ),
                    ),
                    
                    // Photo Gallery Section
                    if (restaurant.photos.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      Text(
                        'Photos',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 100,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: restaurant.photos.length,
                          itemBuilder: (context, index) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 8.0),
                              child: Container(
                                width: 120,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade300,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(Icons.image, size: 40),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                    
                    // Reviews Section (placeholder)
                    const SizedBox(height: 24),
                    Text(
                      'Guest Reviews',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                const CircleAvatar(
                                  child: Icon(Icons.person),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'John Doe',
                                        style: TextStyle(fontWeight: FontWeight.bold),
                                      ),
                                      RatingBarIndicator(
                                        rating: 4.5,
                                        itemBuilder: (context, index) => const Icon(
                                          Icons.star,
                                          color: Colors.amber,
                                        ),
                                        itemCount: 5,
                                        itemSize: 16.0,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Great food and excellent service! Definitely coming back.',
                              style: TextStyle(color: Colors.black87),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoTile(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle, {
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],
              ),
            ),
            if (onTap != null)
              Icon(Icons.chevron_right, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }
}
