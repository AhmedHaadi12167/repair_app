import 'package:flutter/material.dart';
import 'package:frontend/models/material_model.dart';

import '../../models/API/api_service.dart';
import 'materials_edit.dart';

class MaterialListPage extends StatefulWidget {
  const MaterialListPage({super.key});

  @override
  State<MaterialListPage> createState() => _MaterialListPageState();
}

class _MaterialListPageState extends State<MaterialListPage> {
  List<MaterialModel> materials = [];
  List<MaterialModel> _filteredMaterials = [];

  final TextEditingController _searchController = TextEditingController();

  //initialize loadMaterials function to fetch materials from API
  Future<void> loadMaterials() async {
    try {
      final fetchedMaterials = await APIService.fetchMaterials();
      setState(() {
        materials.clear();
        materials.addAll(fetchedMaterials);
        _filteredMaterials = materials;
      });
    } catch (e) {
      print('Error fetching materials: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    loadMaterials();
    _filteredMaterials = materials;
    _searchController.addListener(() {
      final query = _searchController.text.toLowerCase();
      setState(() {
        _filteredMaterials = materials.where((material) {
          return material.material.toLowerCase().contains(query);
        }).toList();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Material List'),
        leading: BackButton(),
        actions: [
          IconButton(
            icon: Icon(Icons.add),
            onPressed: () {
              _showAddMaterialDialog(context);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search materials...',
                prefixIcon: Icon(Icons.search),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _filteredMaterials.length,
              itemBuilder: (context, index) {
                final material = _filteredMaterials[index];
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.blue.shade50,
                        child: Icon(Icons.precision_manufacturing,
                            color: Colors.blue),
                      ),
                      title: Text(material.material,
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(
                          'Quantity: ${material.quantity}\nCost: \$${material.cost.toStringAsFixed(2)}'),
                      trailing: IconButton(
                        icon: Icon(Icons.more_vert),
                        onPressed: () {
                          _showMaterialActions(context, material);
                        },
                      ),
                      isThreeLine: true,
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Text(
              'Showing ${materials.length} of ${materials.length} materials',
              style: TextStyle(color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }

  void _showMaterialActions(BuildContext context, MaterialModel material) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Edit Material'),
              onTap: () {
                Navigator.pop(context);
                _editMaterial(material);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Delete Material',
                  style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                _confirmDeleteMaterial(context, material);
              },
            ),
          ],
        );
      },
    );
  }

  void _confirmDeleteMaterial(BuildContext context, MaterialModel material) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Confirm Delete'),
          content:
              Text('Are you sure you want to delete material ${material.id}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _deleteMaterial(material);
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  void _editMaterial(MaterialModel material) async {
    try {
      final fetchedMaterial = await APIService.getMaterialById(material);

      // ignore: unnecessary_null_comparison
      if (fetchedMaterial == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to load material details')),
          );
        }
        return;
      }

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MaterialEditScreen(
              material: material,
              onUpdate: (updatedMaterial) {
                setState(() {
                  final index =
                      materials.indexWhere((m) => m.id == material.id);
                  if (index != -1) {
                    materials[index] = updatedMaterial;
                  }
                });
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _deleteMaterial(MaterialModel material) async {
    try {
      await APIService.deleteMaterial(material);

      setState(() {
        materials.removeWhere((m) => m.id == material.id);
        _filteredMaterials = materials;
      });
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Material deleted successfully!')),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    }
  }

  void _showAddMaterialDialog(BuildContext context) {
    final _formKey = GlobalKey<FormState>();

    final materialController = TextEditingController();
    final quantityController = TextEditingController();
    final costController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add New Material'),
          content: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Material Name Field
                  TextFormField(
                    controller: materialController,
                    decoration:
                        const InputDecoration(labelText: 'Material Name'),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Material name is required';
                      }
                      if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value.trim())) {
                        return 'Material name must contain only letters';
                      }
                      return null;
                    },
                  ),

                  // Quantity Field
                  TextFormField(
                    controller: quantityController,
                    decoration: const InputDecoration(labelText: 'Quantity'),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Quantity is required';
                      }
                      if (int.tryParse(value.trim()) == null) {
                        return 'Quantity must be a number';
                      }
                      return null;
                    },
                  ),

                  // Cost Field
                  TextFormField(
                    controller: costController,
                    decoration: const InputDecoration(labelText: 'Cost'),
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Cost is required';
                      }
                      if (double.tryParse(value.trim()) == null) {
                        return 'Cost must be a valid number';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  _addMaterial(
                    id: materials.length + 1,
                    material: materialController.text.trim(),
                  );

                  Navigator.pop(context);
                }
              },
              child: const Text('Add Material'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _addMaterial({
    required int id,
    required String material,
  }) async {
    try {
      final newMaterial = await APIService.addMaterial(
        id: id,
        material: material,
      );

      if (!mounted) return;

      if (newMaterial != null) {
        setState(() {
          materials.add(newMaterial);
          _filteredMaterials = materials;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Material added successfully!')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to add new material')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    }
  }
}
