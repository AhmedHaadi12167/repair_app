import 'package:flutter/material.dart';
import 'package:frontend/models/material_model.dart';
import 'package:frontend/models/variants_model.dart';
import '../../../models/API/api_service.dart';

class AddNewVariant extends StatefulWidget {
  final Function(VariantsModel)? onVariantAdded;

  const AddNewVariant({Key? key, this.onVariantAdded}) : super(key: key);

  @override
  State<AddNewVariant> createState() => _AddNewVariantState();
}

class _AddNewVariantState extends State<AddNewVariant> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  // Form controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _typeController = TextEditingController();
  final TextEditingController _specController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _costController = TextEditingController();

  // Materials dropdown
  List<MaterialModel> materialsList = [];
  MaterialModel? selectedMaterial;

  @override
  void initState() {
    super.initState();
    loadMaterials();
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

  void loadMaterials() async {
    try {
      final data = await APIService.fetchMaterials();
      setState(() {
        materialsList = data;
      });
    } catch (e) {
      debugPrint('Error loading materials: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load materials: $e')),
        );
      }
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    if (selectedMaterial == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a material')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final newVariant = await APIService.addVariant(
        variant: _nameController.text.trim(),
        materialId: selectedMaterial!.id,
        variantType: _typeController.text.trim(),
        spec: _specController.text.trim(),
        quantity: int.parse(_quantityController.text.trim()),
        cost: double.parse(_costController.text.trim()),
      );

      if (!mounted) return;

      if (newVariant != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Variant added successfully!')),
        );
        if (widget.onVariantAdded != null) {
          widget.onVariantAdded!(newVariant);
        }
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to add variant')),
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
        title: const Text('Add New Variant'),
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
                    _buildVariantNameField(),
                    const SizedBox(height: 16),
                    _buildMaterialDropdown(),
                    const SizedBox(height: 16),
                    _buildVariantTypeField(),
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

  Widget _buildVariantNameField() {
    return TextFormField(
      controller: _nameController,
      decoration: const InputDecoration(
        labelText: 'Variant Name *',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.label),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Variant name is required';
        }
        if (value.trim().length < 3) {
          return 'Name must be at least 3 characters';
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
          value: selectedMaterial,
          hint: const Text('Select Material'),
          isExpanded: true,
          items: materialsList.map((material) {
            return DropdownMenuItem<MaterialModel>(
              value: material,
              child: Text(material.material),
            );
          }).toList(),
          onChanged: (MaterialModel? newValue) {
            setState(() {
              selectedMaterial = newValue;
            });
          },
        ),
      ),
    );
  }

  Widget _buildVariantTypeField() {
    return TextFormField(
      controller: _typeController,
      decoration: const InputDecoration(
        labelText: 'Variant Type *',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.category),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Variant type is required';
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
          return 'Quantity must be positive';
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
          return 'Cost cannot be negative';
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
      child: const Text(
        'Save Variant',
        style: TextStyle(fontSize: 16),
      ),
    );
  }
}
