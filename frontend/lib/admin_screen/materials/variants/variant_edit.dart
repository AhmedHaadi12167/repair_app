import 'package:flutter/material.dart';
import 'package:frontend/models/material_model.dart';
import 'package:frontend/models/variants_model.dart';
import '../../../models/API/api_service.dart';

class VariantEditScreen extends StatefulWidget {
  final VariantsModel variant;
  final Function(VariantsModel) onUpdate;

  const VariantEditScreen({
    super.key,
    required this.variant,
    required this.onUpdate,
  });

  @override
  State<VariantEditScreen> createState() => _VariantEditScreenState();
}

class _VariantEditScreenState extends State<VariantEditScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  late List<MaterialModel> _materials;
  MaterialModel? _selectedMaterial;

  // Controllers
  late final TextEditingController _nameController;
  late final TextEditingController _typeController;
  late final TextEditingController _specController;
  late final TextEditingController _quantityController;
  late final TextEditingController _costController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.variant.variant);
    _typeController = TextEditingController(text: widget.variant.variantType);
    _specController = TextEditingController(text: widget.variant.spec);
    _quantityController =
        TextEditingController(text: widget.variant.quantity.toString());
    _costController =
        TextEditingController(text: widget.variant.cost.toStringAsFixed(2));
    _loadMaterials();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _typeController.dispose();
    _specController.dispose();
    _quantityController.dispose();
    _costController.dispose();
    super.dispose();
  }

  Future<void> _loadMaterials() async {
    setState(() => _isLoading = true);
    try {
      final materials = await APIService.fetchMaterials();
      setState(() {
        _materials = materials;
        _selectedMaterial = materials.firstWhere(
          (m) => m.id == widget.variant.materialId,
          orElse: () => materials.first,
        );
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load materials: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedMaterial == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a material')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final updatedVariant = await APIService.updateVariant(
        variantId: widget.variant.id,
        variant: _nameController.text.trim(),
        materialId: _selectedMaterial!.id,
        variantType: _typeController.text.trim(),
        spec: _specController.text.trim(),
        quantity: int.parse(_quantityController.text.trim()),
        cost: double.parse(_costController.text.trim()),
      );

      if (!mounted) return;

      // ignore: unnecessary_null_comparison
      if (updatedVariant != null) {
        widget.onUpdate(updatedVariant);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Variant updated successfully!')),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to update variant')),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Variant'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _isLoading ? null : _submitForm,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildNameField(),
                    const SizedBox(height: 16),
                    _buildMaterialDropdown(),
                    const SizedBox(height: 16),
                    _buildTypeField(),
                    const SizedBox(height: 16),
                    _buildSpecField(),
                    const SizedBox(height: 16),
                    _buildQuantityField(),
                    const SizedBox(height: 16),
                    _buildCostField(),
                    const SizedBox(height: 24),
                    _buildSubmitButton(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildNameField() {
    return TextFormField(
      controller: _nameController,
      decoration: const InputDecoration(
        labelText: 'Variant Name *',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.label),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Name is required';
        }
        return null;
      },
    );
  }

  Widget _buildMaterialDropdown() {
    return InputDecorator(
      decoration: const InputDecoration(
        labelText: 'Material *',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.inventory),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<MaterialModel>(
          value: _selectedMaterial,
          isExpanded: true,
          items: _materials.map((material) {
            return DropdownMenuItem<MaterialModel>(
              value: material,
              child: Text(material.material),
            );
          }).toList(),
          onChanged: (MaterialModel? newValue) {
            setState(() {
              _selectedMaterial = newValue;
            });
          },
        ),
      ),
    );
  }

  Widget _buildTypeField() {
    return TextFormField(
      controller: _typeController,
      decoration: const InputDecoration(
        labelText: 'Type *',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.category),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Type is required';
        }
        return null;
      },
    );
  }

  Widget _buildSpecField() {
    return TextFormField(
      controller: _specController,
      decoration: const InputDecoration(
        labelText: 'Specifications',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.description),
      ),
      maxLines: 3,
    );
  }

  Widget _buildQuantityField() {
    return TextFormField(
      controller: _quantityController,
      decoration: const InputDecoration(
        labelText: 'Quantity *',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.format_list_numbered),
      ),
      keyboardType: TextInputType.number,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Quantity is required';
        }
        if (int.tryParse(value) == null) {
          return 'Enter a valid number';
        }
        if (int.parse(value) <= 0) {
          return 'Must be positive';
        }
        return null;
      },
    );
  }

  Widget _buildCostField() {
    return TextFormField(
      controller: _costController,
      decoration: const InputDecoration(
        labelText: 'Cost *',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.attach_money),
      ),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Cost is required';
        }
        if (double.tryParse(value) == null) {
          return 'Enter a valid amount';
        }
        if (double.parse(value) < 0) {
          return 'Cannot be negative';
        }
        return null;
      },
    );
  }

  Widget _buildSubmitButton() {
    return ElevatedButton(
      onPressed: _submitForm,
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
      ),
      child: const Text('Save Changes'),
    );
  }
}
