import 'package:frontend/models/variants_model.dart';
import 'package:flutter/material.dart';

import '../../../models/API/api_service.dart';
import '../../../models/material_model.dart';
import 'add_new_variant.dart';
import 'variant_edit.dart';
import 'variant_filter.dart';

class VariantsPage extends StatefulWidget {
  const VariantsPage({super.key});

  @override
  State<VariantsPage> createState() => _VariantsListState();
}

class _VariantsListState extends State<VariantsPage> {
  bool _isLoading = false;
  List<VariantsModel> _variants = [];
  List<VariantsModel> _filteredVariants = [];
  VariantFilter _currentFilter = VariantFilter(); // Tracks active filters
  Map<int, String> materialNames = {}; // Maps material IDs to names
  List<MaterialModel> materialsList = []; // Stores all materials
  final TextEditingController _searchController = TextEditingController();
  void _applyFilters() {
    final query = _searchController.text.toLowerCase();

    setState(() {
      _filteredVariants = _variants.where((variant) {
        // 1. Search text filter
        final matchesSearch = variant.variant.toLowerCase().contains(query) ||
            variant.materialId.toString().contains(query) ||
            variant.cost.toString().contains(query);

        // 2. Brand filter
        final matchesBrand = _currentFilter.brand == null ||
            _currentFilter.brand == 'All' ||
            variant.variant
                .toLowerCase()
                .contains(_currentFilter.brand!.toLowerCase());

        // 3. Material filter
        final matchesMaterial = _currentFilter.materialName == null ||
            _currentFilter.materialName == 'All' ||
            (materialNames[variant.materialId] ?? '')
                .contains(_currentFilter.materialName!);

        // 4. Cost range filter
        final matchesCost = (_currentFilter.minCost == null ||
                variant.cost >= _currentFilter.minCost!) &&
            (_currentFilter.maxCost == null ||
                variant.cost <= _currentFilter.maxCost!);

        return matchesSearch && matchesBrand && matchesMaterial && matchesCost;
      }).toList();
    });
  }

  @override
  void initState() {
    super.initState();
    _loadVariants();
    _loadMaterials();
    _searchController.addListener(_applyFilters);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadMaterials() async {
    try {
      final materials = await APIService.fetchMaterials();
      if (materials.isEmpty) {
        debugPrint('API returned empty materials list');
        return;
      }
      setState(() {
        materialsList = materials;
        materialNames = {for (var m in materials) m.id: m.material};
      });
      debugPrint('Loaded ${materials.length} materials');
    } catch (e) {
      debugPrint('Error loading materials: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load materials: ${e.toString()}')),
        );
      }
    }
  }

  void _loadVariants() async {
    setState(() => _isLoading = true);
    try {
      final variants = await APIService.fetchMaterialVariants();
      setState(() {
        _variants = variants;
        _filteredVariants = variants;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading variants: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showFilterDialog(BuildContext context) async {
    // Ensure materials are loaded first
    if (materialsList.isEmpty) {
      setState(() => _isLoading = true);
      _loadMaterials();
      setState(() => _isLoading = false);
    }

    showDialog(
      context: context,
      builder: (context) => VariantFilterDialog(
        currentFilter: _currentFilter,
        materials: materialsList, // Now guaranteed to have data
        onApply: (newFilter) {
          setState(() {
            _currentFilter = newFilter;
            _applyFilters();
          });
        },
        onReset: () {
          setState(() {
            _currentFilter = VariantFilter();
            _applyFilters();
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Variants List'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddVariantDialog(context),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search variants...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.filter_alt),
                          onPressed: () => _showFilterDialog(context),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onChanged: (value) => _applyFilters(),
                    )),
                Expanded(
                  child: ListView.builder(
                    itemCount: _filteredVariants.length,
                    itemBuilder: (context, index) {
                      final variant = _filteredVariants[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 4),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(12),
                          leading: Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: Colors.purple.shade50,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            alignment: Alignment.center,
                            child: Icon(
                              Icons.inventory_2_outlined,
                              color: Colors.purple,
                            ),
                          ),
                          title: Text(
                            variant.variantType != ''
                                ? '${variant.variant} (${variant.variantType})'
                                : variant.variant,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Material ID: ${variant.materialId}'),
                              Text('Quantity: ${variant.quantity}'),
                              Text(
                                  'Cost: \$${variant.cost.toStringAsFixed(2)}'),
                            ],
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.more_vert),
                            onPressed: () =>
                                _showVariantActions(context, variant),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    'Showing ${_filteredVariants.length} of ${_variants.length} variants',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ),
              ],
            ),
    );
  }

  void _showVariantActions(BuildContext context, VariantsModel variant) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Edit Variant'),
              onTap: () {
                Navigator.pop(context);
                _editVariant(variant);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Delete Variant',
                  style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                _confirmDeleteVariant(context, variant);
              },
            ),
          ],
        );
      },
    );
  }

  void _confirmDeleteVariant(BuildContext context, VariantsModel variant) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Confirm Delete'),
          content: Text(
              'Are you sure you want to delete variant ${variant.variant}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _deleteVariant(variant.id);
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  void _editVariant(VariantsModel variant) async {
    // Show loading indicator
    setState(() => _isLoading = true);

    try {
      // Navigate to edit screen
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => VariantEditScreen(
            variant: variant,
            onUpdate: (updatedVariant) {
              setState(() {
                final index = _variants.indexWhere((v) => v.id == variant.id);
                if (index != -1) {
                  _variants[index] = updatedVariant;
                  _filteredVariants = _variants;
                }
              });
            },
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteVariant(int id) async {
    setState(() => _isLoading = true);

    try {
      final success = await APIService.deleteVariant(id);

      if (!mounted) return;

      if (success) {
        setState(() {
          _variants.removeWhere((v) => v.id == id);
          _filteredVariants = _variants;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Variant deleted')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete variant')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // In your variants_list.dart, replace the _showAddVariantDialog method with:
  void _showAddVariantDialog(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddNewVariant(
          onVariantAdded: (newVariant) {
            setState(() {
              _variants.add(newVariant);
              _filteredVariants = _variants;
            });
          },
        ),
      ),
    );
  }
}
