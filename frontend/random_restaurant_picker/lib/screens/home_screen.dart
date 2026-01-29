import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shimmer/shimmer.dart';
import 'package:provider/provider.dart';
import '../data/sample_restaurants.dart';
import '../services/database_helper.dart';
import '../services/auth_service.dart';
import '../providers/filter_provider.dart';
import '../widgets/filter_bottom_sheet.dart';
import '../l10n/l10n_extensions.dart';
import 'result_screen.dart';
import 'favorites_screen.dart';
import 'recent_picks_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  static const routeName = '/home';
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  
  List<Restaurant> _allRestaurants = [];
  List<Restaurant> _filteredRestaurants = [];
  List<Restaurant> _displayedRestaurants = [];
  
  bool _isLoading = true;
  bool _isPickingRestaurant = false;
  bool _isLoadingMore = false;
  
  // Comparison mode
  bool _isComparisonMode = false;
  final Set<Restaurant> _selectedForComparison = {};

  // Pagination
  static const int _itemsPerPage = 20;
  int _currentPage = 0;

  // Available filter options
  List<String> _availableDistricts = [];
  List<String> _availableCuisines = [];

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
    _loadRestaurants();
    _searchController.addListener(_onSearchChanged);
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      _loadMoreRestaurants();
    }
  }

  void _loadMoreRestaurants() {
    if (_isLoadingMore || _displayedRestaurants.length >= _filteredRestaurants.length) {
      return;
    }

    setState(() {
      _isLoadingMore = true;
    });

    // Simulate a small delay for smooth loading (optional)
    Future.delayed(const Duration(milliseconds: 100), () {
      if (!mounted) return;
      
      final nextPage = _currentPage + 1;
      final startIndex = nextPage * _itemsPerPage;
      final endIndex = (startIndex + _itemsPerPage).clamp(0, _filteredRestaurants.length);

      if (startIndex < _filteredRestaurants.length) {
        setState(() {
          _displayedRestaurants.addAll(_filteredRestaurants.sublist(startIndex, endIndex));
          _currentPage = nextPage;
          _isLoadingMore = false;
        });
      } else {
        setState(() {
          _isLoadingMore = false;
        });
      }
    });
  }

  Future<void> _loadRestaurants() async {
    try {
      final restaurants = await DatabaseHelper.instance.getAllRestaurants();
      
      // Extract unique districts and cuisines
      final districts = restaurants.map((r) => r.district).toSet().toList()..sort();
      final cuisines = restaurants.map((r) => r.cuisine).toSet().toList()..sort();
      
      setState(() {
        _allRestaurants = restaurants;
        _availableDistricts = districts;
        _availableCuisines = cuisines;
        _isLoading = false;
      });
      
      _applyFilters();
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _applyFilters() async {
    final filterProvider = Provider.of<FilterProvider>(context, listen: false);
    final query = _searchController.text.toLowerCase();
    
    var filtered = _allRestaurants;
    
    // Apply search query first
    if (query.isNotEmpty) {
      filtered = filtered.where((restaurant) {
        return restaurant.name.toLowerCase().contains(query) ||
               restaurant.cuisine.toLowerCase().contains(query) ||
               restaurant.district.toLowerCase().contains(query);
      }).toList();
    }
    
    // Get visited restaurant IDs for filtering
    Set<String>? visitedIds;
    if (filterProvider.showVisitedOnly || filterProvider.showNotVisited) {
      final allVisits = await DatabaseHelper.instance.getAllVisits();
      visitedIds = allVisits.map((visit) => visit.restaurantId).toSet();
    }
    
    // Apply filters and sort
    filtered = filterProvider.applyFilters(filtered, visitedIds: visitedIds);
    
    setState(() {
      _filteredRestaurants = filtered;
      _currentPage = 0;
      _displayedRestaurants = filtered.take(_itemsPerPage).toList();
    });
  }

  void _onSearchChanged() {
    _applyFilters();
  }

  void _showSortMenu(BuildContext context) {
    final filterProvider = Provider.of<FilterProvider>(context, listen: false);
    
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(context.t('sort_by')),
              trailing: IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            const Divider(height: 1),
            _buildSortOption(
              context,
              SortOption.nameAsc,
              context.t('name_a_z'),
              Icons.sort_by_alpha,
              filterProvider,
            ),
            _buildSortOption(
              context,
              SortOption.nameDesc,
              context.t('name_z_a'),
              Icons.sort_by_alpha,
              filterProvider,
            ),
            _buildSortOption(
              context,
              SortOption.ratingDesc,
              context.t('rating_high_low'),
              Icons.star,
              filterProvider,
            ),
            _buildSortOption(
              context,
              SortOption.ratingAsc,
              context.t('rating_low_high'),
              Icons.star_border,
              filterProvider,
            ),
            _buildSortOption(
              context,
              SortOption.districtAsc,
              context.t('district_a_z'),
              Icons.location_on,
              filterProvider,
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    ).then((_) => _applyFilters());
  }

  Widget _buildSortOption(
    BuildContext context,
    SortOption option,
    String label,
    IconData icon,
    FilterProvider filterProvider,
  ) {
    final isSelected = filterProvider.sortOption == option;
    
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      trailing: isSelected ? const Icon(Icons.check, color: Colors.green) : null,
      selected: isSelected,
      onTap: () {
        _haptic(() => HapticFeedback.selectionClick());
        filterProvider.setSortOption(option);
        Navigator.pop(context);
      },
    );
  }

  void _onPickNow() async {
    _haptic(() => HapticFeedback.heavyImpact());
    
    setState(() {
      _isPickingRestaurant = true;
    });

    // Simulate loading for dramatic effect
    await Future.delayed(const Duration(milliseconds: 500));

    final rnd = Random();
    final r = _filteredRestaurants.isNotEmpty
        ? _filteredRestaurants[rnd.nextInt(_filteredRestaurants.length)]
        : _allRestaurants.isNotEmpty
            ? _allRestaurants[rnd.nextInt(_allRestaurants.length)]
            : null;
    
    if (r != null) {
      // Save to history
      await DatabaseHelper.instance.addRecentPick(r.id);
      
      setState(() {
        _isPickingRestaurant = false;
      });

      if (mounted) {
        Navigator.of(context).pushNamed(ResultScreen.routeName, arguments: r);
      }
    } else {
      setState(() {
        _isPickingRestaurant = false;
      });
    }
  }

  void _onNavTap(int index) {
    if (index == _selectedIndex) return;
    
    _haptic(() => HapticFeedback.selectionClick());
    
    // Navigate to the corresponding screen
    if (index == 1) {
      Navigator.of(context).pushReplacementNamed(RecentPicksScreen.routeName);
    } else if (index == 2) {
      Navigator.of(context).pushReplacementNamed(FavoritesScreen.routeName);
    } else if (index == 3) {
      Navigator.of(context).pushReplacementNamed(ProfileScreen.routeName);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.instance.currentUser;
    final userName = user?.fullName ?? user?.username ?? 'Guest';
    
    return Scaffold(
      appBar: AppBar(
        title: _isComparisonMode 
          ? Text('Select ${_selectedForComparison.length}/3 Restaurants')
          : Text(context.t('app_name')),
        leading: _isComparisonMode
          ? IconButton(
              icon: const Icon(Icons.close),
              onPressed: () {
                setState(() {
                  _isComparisonMode = false;
                  _selectedForComparison.clear();
                });
              },
            )
          : null,
        actions: [
          if (_isComparisonMode && _selectedForComparison.length >= 2)
            IconButton(
              icon: const Icon(Icons.compare_arrows),
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  '/comparison',
                  arguments: _selectedForComparison.toList(),
                );
                setState(() {
                  _isComparisonMode = false;
                  _selectedForComparison.clear();
                });
              },
              tooltip: 'Compare Selected',
            ),
          if (!_isComparisonMode)
            IconButton(
              icon: const Icon(Icons.compare),
              onPressed: () {
                setState(() {
                  _isComparisonMode = true;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Select 2-3 restaurants to compare'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              tooltip: 'Compare Mode',
            ),
          if (!_isComparisonMode)
            IconButton(
              icon: const Icon(Icons.folder_special),
              onPressed: () {
                Navigator.pushNamed(context, '/collections');
              },
              tooltip: 'Collections',
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          _haptic(() => HapticFeedback.mediumImpact());
          await _loadRestaurants();
        },
        child: ListView(
          controller: _scrollController,
          padding: const EdgeInsets.all(16),
          children: [
            // Search bar with animation
            Hero(
              tag: 'search_bar',
              child: Material(
                color: Colors.transparent,
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: context.t('search_hint'),
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            
            // Filter and Sort row
            Row(
              children: [
                // Filter button
                Expanded(
                  child: Consumer<FilterProvider>(
                    builder: (context, filterProvider, child) {
                      return OutlinedButton.icon(
                        onPressed: () {
                          _haptic(() => HapticFeedback.mediumImpact());
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (context) => FilterBottomSheet(
                              availableDistricts: _availableDistricts,
                              availableCuisines: _availableCuisines,
                            ),
                          ).then((_) => _applyFilters());
                        },
                        icon: Icon(
                          filterProvider.hasActiveFilters
                              ? Icons.filter_alt
                              : Icons.filter_alt_outlined,
                        ),
                        label: Text(
                          filterProvider.hasActiveFilters
                              ? context.t('filters_count').replaceAll('{0}', '${filterProvider.activeFilterCount}')
                              : context.t('filters'),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                
                // Sort button
                Expanded(
                  child: Consumer<FilterProvider>(
                    builder: (context, filterProvider, child) {
                      return OutlinedButton.icon(
                        onPressed: () {
                          _haptic(() => HapticFeedback.mediumImpact());
                          _showSortMenu(context);
                        },
                        icon: const Icon(Icons.sort),
                        label: Text(
                          context.t('sort'),
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Results count
            Text(
              _filteredRestaurants.length != _displayedRestaurants.length
                  ? (_filteredRestaurants.length != 1
                      ? context.t('showing_x_of_y_restaurants').replaceAll('{0}', '${_displayedRestaurants.length}').replaceAll('{1}', '${_filteredRestaurants.length}')
                      : context.t('showing_x_of_y_restaurant').replaceAll('{0}', '${_displayedRestaurants.length}').replaceAll('{1}', '${_filteredRestaurants.length}'))
                  : (_filteredRestaurants.length != 1
                      ? context.t('x_restaurants_found').replaceAll('{0}', '${_filteredRestaurants.length}')
                      : context.t('x_restaurant_found').replaceAll('{0}', '${_filteredRestaurants.length}')),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 12),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _searchController.text.isEmpty
                      ? context.t('trending_in_hk')
                      : 'Search Results (${_filteredRestaurants.length})',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            
            // Restaurant list with shimmer loading effect
            if (_isLoading)
              ..._buildShimmerList()
            else ...[
              ..._displayedRestaurants.map((r) => _buildRestaurantTile(context, r)).toList(),
              
              // Loading more indicator
              if (_isLoadingMore)
                const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                ),
              
              // Show "Load More" button if there are more items
              if (!_isLoadingMore && _displayedRestaurants.length < _filteredRestaurants.length)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16.0),
                  child: Center(
                    child: OutlinedButton.icon(
                      onPressed: _loadMoreRestaurants,
                      icon: const Icon(Icons.expand_more),
                      label: Text(
                        'Load More (${_filteredRestaurants.length - _displayedRestaurants.length} more)',
                      ),
                    ),
                  ),
                ),
            ],
            
            // Empty state
            if (_filteredRestaurants.isEmpty && !_isLoading)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Column(
                    children: [
                      Icon(
                        Icons.search_off,
                        size: 64,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No restaurants found',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: (_isLoading || _isPickingRestaurant) ? null : _onPickNow,
        label: Text(context.t('pick_now')),
        icon: _isPickingRestaurant
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
            : const Icon(Icons.shuffle),
        backgroundColor: Theme.of(context).colorScheme.secondary,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onNavTap,
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_outlined),
            activeIcon: const Icon(Icons.home),
            label: context.t('nav_home'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.history),
            activeIcon: const Icon(Icons.history),
            label: context.t('nav_recent'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.favorite_border),
            activeIcon: const Icon(Icons.favorite),
            label: context.t('nav_favorites'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person_outline),
            activeIcon: const Icon(Icons.person),
            label: context.t('nav_profile'),
          ),
        ],
      ),
    );
  }

  Widget _buildRestaurantTile(BuildContext context, Restaurant restaurant) {
    final isSelected = _selectedForComparison.contains(restaurant);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: isSelected ? Theme.of(context).colorScheme.primaryContainer : null,
      child: InkWell(
        onTap: () {
          _haptic(() => HapticFeedback.lightImpact());
          
          if (_isComparisonMode) {
            setState(() {
              if (isSelected) {
                _selectedForComparison.remove(restaurant);
              } else {
                if (_selectedForComparison.length < 3) {
                  _selectedForComparison.add(restaurant);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('You can only compare up to 3 restaurants'),
                      duration: Duration(seconds: 1),
                    ),
                  );
                }
              }
            });
          } else {
            Navigator.of(context).pushNamed(ResultScreen.routeName, arguments: restaurant);
          }
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              Hero(
                tag: 'restaurant_${restaurant.id}',
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.orange.shade300, Colors.deepOrange.shade400],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.restaurant, color: Colors.white, size: 30),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      restaurant.name,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${restaurant.cuisine} • ${restaurant.district}',
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.star, size: 16, color: Colors.amber.shade700),
                        const SizedBox(width: 4),
                        Text(
                          '${restaurant.rating.toStringAsFixed(2)}',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          ' (${restaurant.reviewCount})',
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (_isComparisonMode && isSelected)
                    Icon(
                      Icons.check_circle,
                      color: Theme.of(context).colorScheme.primary,
                      size: 32,
                    )
                  else if (_isComparisonMode)
                    Icon(
                      Icons.circle_outlined,
                      color: Colors.grey.shade400,
                      size: 32,
                    )
                  else
                    Text(
                      restaurant.priceRange,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  const SizedBox(height: 4),
                  if (!_isComparisonMode)
                    Icon(Icons.chevron_right, color: Colors.grey.shade400),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildShimmerList() {
    return List.generate(3, (index) {
      return Shimmer.fromColors(
        baseColor: Colors.grey.shade300,
        highlightColor: Colors.grey.shade100,
        child: Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        height: 16,
                        color: Colors.white,
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: 150,
                        height: 14,
                        color: Colors.white,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}
