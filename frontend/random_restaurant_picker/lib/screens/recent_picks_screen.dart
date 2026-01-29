import 'package:flutter/material.dart';
import '../data/sample_restaurants.dart';
import '../services/database_helper.dart';
import '../l10n/l10n_extensions.dart';
import 'result_screen.dart';
import 'home_screen.dart';
import 'favorites_screen.dart';
import 'profile_screen.dart';

class RecentPicksScreen extends StatefulWidget {
  static const routeName = '/recent-picks';
  const RecentPicksScreen({super.key});

  @override
  State<RecentPicksScreen> createState() => _RecentPicksScreenState();
}

class _RecentPicksScreenState extends State<RecentPicksScreen> {
  List<Restaurant> _recentPicks = [];
  bool _isLoading = true;
  int _selectedIndex = 1; // Recent tab is selected (0=Home, 1=Recent, 2=Favorites, 3=Profile)

  @override
  void initState() {
    super.initState();
    _loadRecentPicks();
  }

  Future<void> _loadRecentPicks() async {
    setState(() => _isLoading = true);
    
    final picks = await DatabaseHelper.instance.getRecentPicks();
    
    if (mounted) {
      setState(() {
        _recentPicks = picks;
        _isLoading = false;
      });
    }
  }

  void _onNavTap(int index) {
    if (index == _selectedIndex) return;
    
    setState(() => _selectedIndex = index);
    
    // Navigate to the corresponding screen
    if (index == 0) {
      Navigator.of(context).pushReplacementNamed(HomeScreen.routeName);
    } else if (index == 2) {
      Navigator.of(context).pushReplacementNamed(FavoritesScreen.routeName);
    } else if (index == 3) {
      Navigator.of(context).pushReplacementNamed(ProfileScreen.routeName);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.t('recent_picks')),
        actions: [
          if (_recentPicks.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text(context.t('clear_history')),
                    content: Text(context.t('clear_history_confirm')),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: Text(context.t('cancel')),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: Text(context.t('clear')),
                      ),
                    ],
                  ),
                );
                
                if (confirmed == true) {
                  await DatabaseHelper.instance.clearRecentPicks();
                  _loadRecentPicks();
                }
              },
              tooltip: 'Clear All',
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _recentPicks.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.history,
                        size: 80,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        context.t('no_recent_picks'),
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: Colors.grey.shade600,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        context.t('use_pick_for_me'),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.grey.shade500,
                            ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadRecentPicks,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _recentPicks.length,
                    itemBuilder: (context, index) {
                      final restaurant = _recentPicks[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: InkWell(
                          onTap: () {
                            Navigator.of(context).pushNamed(
                              ResultScreen.routeName,
                              arguments: restaurant,
                            );
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                Hero(
                                  tag: 'recent_${restaurant.id}',
                                  child: Container(
                                    width: 80,
                                    height: 80,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          Colors.orange.shade300,
                                          Colors.deepOrange.shade400,
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(
                                      Icons.restaurant,
                                      size: 40,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        restaurant.name,
                                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                              fontWeight: FontWeight.bold,
                                            ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        restaurant.cuisine,
                                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                              color: Theme.of(context).colorScheme.primary,
                                            ),
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.location_on,
                                            size: 14,
                                            color: Colors.grey.shade600,
                                          ),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(
                                              restaurant.district,
                                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                                    color: Colors.grey.shade600,
                                                  ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Icon(
                                            Icons.star,
                                            size: 14,
                                            color: Colors.amber.shade700,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            restaurant.rating.toStringAsFixed(2),
                                            style: Theme.of(context).textTheme.bodySmall,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.chevron_right),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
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
}
