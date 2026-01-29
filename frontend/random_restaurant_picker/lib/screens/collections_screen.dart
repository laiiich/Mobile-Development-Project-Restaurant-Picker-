import 'package:flutter/material.dart';
import '../models/collection.dart';
import '../services/database_helper.dart';
import '../l10n/l10n_extensions.dart';
import 'collection_detail_screen.dart';

class CollectionsScreen extends StatefulWidget {
  static const routeName = '/collections';
  
  const CollectionsScreen({super.key});

  @override
  State<CollectionsScreen> createState() => _CollectionsScreenState();
}

class _CollectionsScreenState extends State<CollectionsScreen> {
  List<RestaurantCollection> _collections = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCollections();
  }

  Future<void> _loadCollections() async {
    setState(() => _isLoading = true);
    try {
      final collections = await DatabaseHelper.instance.getAllCollections();
      setState(() {
        _collections = collections;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _showCreateCollectionDialog([RestaurantCollection? collection]) {
    final isEditing = collection != null;
    final nameController = TextEditingController(text: collection?.name ?? '');
    String selectedIcon = collection?.icon ?? 'folder';
    int selectedColor = collection?.color ?? 0xFF6750A4;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(isEditing ? 'Edit Collection' : 'New Collection'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Collection Name',
                    hintText: 'e.g., Date Night',
                  ),
                  autofocus: true,
                ),
                const SizedBox(height: 20),
                Text(context.t('choose_icon'), style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: CollectionTemplates.templates.map((template) {
                    final icon = template['icon'] as String;
                    final isSelected = icon == selectedIcon;
                    return InkWell(
                      onTap: () => setDialogState(() => selectedIcon = icon),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Theme.of(context).colorScheme.primaryContainer
                              : Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(12),
                          border: isSelected
                              ? Border.all(color: Theme.of(context).colorScheme.primary, width: 2)
                              : null,
                        ),
                        child: Icon(
                          RestaurantCollection(name: '', icon: icon).iconData,
                          color: isSelected
                              ? Theme.of(context).colorScheme.primary
                              : Colors.grey.shade700,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                Text(context.t('choose_collection_color'), style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    0xFF6750A4, 0xFFE91E63, 0xFF4CAF50, 0xFFFFB300,
                    0xFFFF5722, 0xFF2196F3, 0xFF9C27B0, 0xFF795548,
                    0xFF673AB7, 0xFFFF9800, 0xFFF44336, 0xFF00BCD4,
                  ].map((color) {
                    final isSelected = color == selectedColor;
                    return InkWell(
                      onTap: () => setDialogState(() => selectedColor = color),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Color(color),
                          shape: BoxShape.circle,
                          border: isSelected
                              ? Border.all(color: Colors.white, width: 3)
                              : null,
                          boxShadow: isSelected
                              ? [BoxShadow(color: Color(color).withOpacity(0.5), blurRadius: 8, spreadRadius: 2)]
                              : null,
                        ),
                        child: isSelected
                            ? const Icon(Icons.check, color: Colors.white, size: 20)
                            : null,
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(context.t('cancel')),
            ),
            FilledButton(
              onPressed: () async {
                if (nameController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(context.t('enter_collection_name'))),
                  );
                  return;
                }

                final newCollection = RestaurantCollection(
                  id: collection?.id,
                  name: nameController.text.trim(),
                  icon: selectedIcon,
                  color: selectedColor,
                  createdAt: collection?.createdAt,
                );

                try {
                  if (isEditing) {
                    await DatabaseHelper.instance.updateCollection(newCollection);
                  } else {
                    await DatabaseHelper.instance.createCollection(newCollection);
                  }
                  
                  if (mounted) {
                    Navigator.pop(context);
                    _loadCollections();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(isEditing ? 'Collection updated' : 'Collection created')),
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
              child: Text(isEditing ? 'Update' : 'Create'),
            ),
          ],
        ),
      ),
    );
  }

  void _showTemplatesDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.t('collection_templates')),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: CollectionTemplates.templates.length,
            itemBuilder: (context, index) {
              final template = CollectionTemplates.templates[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: Color(template['color'] as int),
                  child: Icon(
                    RestaurantCollection(
                      name: template['name'] as String,
                      icon: template['icon'] as String,
                    ).iconData,
                    color: Colors.white,
                  ),
                ),
                title: Text(template['name'] as String),
                onTap: () async {
                  final collection = RestaurantCollection(
                    name: template['name'] as String,
                    icon: template['icon'] as String,
                    color: template['color'] as int,
                  );
                  
                  try {
                    await DatabaseHelper.instance.createCollection(collection);
                    if (mounted) {
                      Navigator.pop(context);
                      _loadCollections();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('${collection.name} created')),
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
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _deleteCollection(RestaurantCollection collection) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.t('delete_collection')),
        content: Text(context.t('delete_collection_confirm').replaceAll('{0}', collection.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.t('cancel')),
          ),
          FilledButton(
            onPressed: () async {
              try {
                await DatabaseHelper.instance.deleteCollection(collection.id!);
                if (mounted) {
                  Navigator.pop(context);
                  _loadCollections();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Collection deleted')),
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
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.t('collections')),
        actions: [
          IconButton(
            icon: const Icon(Icons.auto_awesome),
            onPressed: _showTemplatesDialog,
            tooltip: 'Use Template',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _collections.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.folder_open, size: 80, color: Colors.grey.shade400),
                      const SizedBox(height: 16),
                      Text(
                        'No collections yet',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Create collections to organize your restaurants',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey.shade500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      FilledButton.icon(
                        onPressed: () => _showCreateCollectionDialog(),
                        icon: const Icon(Icons.add),
                        label: const Text('Create Collection'),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: _showTemplatesDialog,
                        icon: const Icon(Icons.auto_awesome),
                        label: const Text('Use Template'),
                      ),
                    ],
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.1,
                  ),
                  itemCount: _collections.length,
                  itemBuilder: (context, index) {
                    final collection = _collections[index];
                    return _buildCollectionCard(collection);
                  },
                ),
      floatingActionButton: _collections.isEmpty ? null : FloatingActionButton(
        onPressed: () => _showCreateCollectionDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildCollectionCard(RestaurantCollection collection) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: () {
          Navigator.pushNamed(
            context,
            CollectionDetailScreen.routeName,
            arguments: collection,
          ).then((_) => _loadCollections());
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              colors: [
                collection.colorValue.withOpacity(0.1),
                collection.colorValue.withOpacity(0.05),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CircleAvatar(
                    backgroundColor: collection.colorValue,
                    child: Icon(collection.iconData, color: Colors.white),
                  ),
                  PopupMenuButton(
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit),
                            SizedBox(width: 8),
                            Text('Edit'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, color: Colors.red),
                            SizedBox(width: 8),
                            Text('Delete', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                    ],
                    onSelected: (value) {
                      if (value == 'edit') {
                        _showCreateCollectionDialog(collection);
                      } else if (value == 'delete') {
                        _deleteCollection(collection);
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                collection.name,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const Spacer(),
              Text(
                '${collection.restaurantCount} restaurant${collection.restaurantCount != 1 ? 's' : ''}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
