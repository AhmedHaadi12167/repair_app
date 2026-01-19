// ignore_for_file: must_be_immutable

import 'package:flutter/material.dart';
import 'package:frontend/models/API/api_service.dart';
import '../../models/material_model.dart';

class MaterialEditScreen extends StatefulWidget {
  MaterialModel material;
  final Function(MaterialModel) onUpdate;

  MaterialEditScreen({
    super.key,
    required this.material,
    required this.onUpdate,
  });

  @override
  State<MaterialEditScreen> createState() => _MaterialEditScreenState();
}

class _MaterialEditScreenState extends State<MaterialEditScreen> {
  late TextEditingController _materialController;
  late TextEditingController _quantityController;
  late TextEditingController _costController;

  @override
  void initState() {
    super.initState();
    _materialController = TextEditingController(text: widget.material.material);
    _quantityController =
        TextEditingController(text: widget.material.quantity.toString());
    _costController =
        TextEditingController(text: widget.material.cost.toString());
  }

  @override
  void dispose() {
    _materialController.dispose();
    _quantityController.dispose();
    _costController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Edit Material'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _materialController,
              decoration: InputDecoration(labelText: 'Material'),
            ),
            TextField(
              controller: _quantityController,
              decoration: InputDecoration(labelText: 'Quantity'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: _costController,
              decoration: InputDecoration(labelText: 'Cost'),
              keyboardType: TextInputType.numberWithOptions(decimal: true),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _updateMaterial,
              child: Text('Save Changes'),
            ),
          ],
        ),
      ),
    );
  }

  void _updateMaterial() async {
    final String material = _materialController.text;
    final int quantity = int.tryParse(_quantityController.text) ?? 0;
    final double cost = double.tryParse(_costController.text) ?? 0.0;

    if (material.isEmpty || quantity <= 0 || cost < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please fill in all fields correctly')),
      );
      return;
    }

    MaterialModel updatedMaterial = MaterialModel(
      id: widget.material.id,
      material: material,
      quantity: quantity,
      cost: cost,
    );

    try {
      await APIService.updateMaterial(updatedMaterial);
      widget.onUpdate(updatedMaterial);
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('✅Material updated successfully')),
      );
      // ignore: use_build_context_synchronously
      Navigator.pop(context);
    } catch (e) {
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌Failed to update material: $e')),
      );
    }
  }
}
