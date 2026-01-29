import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/filter_provider.dart';
import '../l10n/l10n_extensions.dart';

class FilterBottomSheet extends StatefulWidget {
  final List<String> availableDistricts;
  final List<String> availableCuisines;

  const FilterBottomSheet({
    super.key,
    required this.availableDistricts,
    required this.availableCuisines,
  });

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  @override
  Widget build(BuildContext context) {
    final filterProvider = Provider.of<FilterProvider>(context);
    final theme = Theme.of(context);

    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      context.t('filters'),
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Row(
                      children: [
                        if (filterProvider.hasActiveFilters)
                          TextButton(
                            onPressed: () {
                              filterProvider.clearAllFilters();
                            },
                            child: Text(context.t('clear_all')),
                          ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              const Divider(height: 1),
              
              // Filter sections
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(20),
                  children: [
                    // Rating filter
                    _buildRatingSection(filterProvider, theme),
                    const SizedBox(height: 24),
                    
                    // Enhanced filters section
                    _buildEnhancedFiltersSection(filterProvider, theme),
                    const SizedBox(height: 24),
                    
                    // Price range filter
                    _buildPriceRangeSection(filterProvider, theme),
                    const SizedBox(height: 24),
                    
                    // District filter
                    _buildDistrictSection(filterProvider, theme),
                    const SizedBox(height: 24),
                    
                    // Cuisine filter
                    _buildCuisineSection(filterProvider, theme),
                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRatingSection(FilterProvider filterProvider, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              context.t('minimum_rating'),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            if (filterProvider.minRating > 0)
              TextButton(
                onPressed: () => filterProvider.clearRating(),
                child: Text(context.t('clear')),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Slider(
                value: filterProvider.minRating,
                min: 0,
                max: 5,
                divisions: 10,
                label: filterProvider.minRating == 0
                    ? context.t('any')
                    : '${filterProvider.minRating.toStringAsFixed(1)}★',
                onChanged: (value) {
                  filterProvider.setMinRating(value);
                },
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 60,
              child: Text(
                filterProvider.minRating == 0
                    ? context.t('any')
                    : '${filterProvider.minRating.toStringAsFixed(1)}★',
                style: theme.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ],
    );
  }
  
  Widget _buildEnhancedFiltersSection(FilterProvider filterProvider, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.t('quick_filters'),
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        SwitchListTile(
          title: Text(context.t('visited_only')),
          subtitle: Text(context.t('show_only_visited')),
          value: filterProvider.showVisitedOnly,
          onChanged: (value) => filterProvider.setShowVisitedOnly(value),
          secondary: const Icon(Icons.check_circle),
        ),
        SwitchListTile(
          title: Text(context.t('not_visited')),
          subtitle: Text(context.t('show_only_not_visited')),
          value: filterProvider.showNotVisited,
          onChanged: (value) => filterProvider.setShowNotVisited(value),
          secondary: const Icon(Icons.explore),
        ),
        SwitchListTile(
          title: Text(context.t('recently_added_favorites')),
          subtitle: Text(context.t('show_favorites_x_days').replaceAll('{0}', '${filterProvider.recentlyAddedDays}')),
          value: filterProvider.showRecentlyAdded,
          onChanged: (value) => filterProvider.setShowRecentlyAdded(value),
          secondary: const Icon(Icons.new_releases),
        ),
      ],
    );
  }

  Widget _buildPriceRangeSection(FilterProvider filterProvider, ThemeData theme) {
    const priceRanges = ['\$', '\$\$', '\$\$\$'];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              context.t('price_range'),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            if (filterProvider.selectedPriceRanges.isNotEmpty)
              TextButton(
                onPressed: () => filterProvider.clearPriceRanges(),
                child: Text(context.t('clear')),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: priceRanges.map((price) {
            final isSelected = filterProvider.selectedPriceRanges.contains(price);
            return FilterChip(
              label: Text(price),
              selected: isSelected,
              onSelected: (selected) {
                filterProvider.togglePriceRange(price);
              },
              backgroundColor: theme.colorScheme.surface,
              selectedColor: theme.colorScheme.primaryContainer,
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildDistrictSection(FilterProvider filterProvider, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              context.t('district'),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            if (filterProvider.selectedDistricts.isNotEmpty)
              TextButton(
                onPressed: () => filterProvider.clearDistricts(),
                child: Text(context.t('clear')),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: widget.availableDistricts.map((district) {
            final isSelected = filterProvider.selectedDistricts.contains(district);
            return FilterChip(
              label: Text(district),
              selected: isSelected,
              onSelected: (selected) {
                filterProvider.toggleDistrict(district);
              },
              backgroundColor: theme.colorScheme.surface,
              selectedColor: theme.colorScheme.primaryContainer,
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildCuisineSection(FilterProvider filterProvider, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              context.t('cuisine'),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            if (filterProvider.selectedCuisines.isNotEmpty)
              TextButton(
                onPressed: () => filterProvider.clearCuisines(),
                child: Text(context.t('clear')),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: widget.availableCuisines.map((cuisine) {
            final isSelected = filterProvider.selectedCuisines.contains(cuisine);
            return FilterChip(
              label: Text(cuisine),
              selected: isSelected,
              onSelected: (selected) {
                filterProvider.toggleCuisine(cuisine);
              },
              backgroundColor: theme.colorScheme.surface,
              selectedColor: theme.colorScheme.primaryContainer,
            );
          }).toList(),
        ),
      ],
    );
  }
}
