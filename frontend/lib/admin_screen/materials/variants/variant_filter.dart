import 'package:flutter/material.dart';
import 'package:frontend/models/material_model.dart';

class VariantFilter {
  String? brand;
  String? materialName;
  double? minCost;
  double? maxCost;
}

class VariantFilterDialog extends StatefulWidget {
  final VariantFilter currentFilter;
  final List<MaterialModel> materials;
  final Function(VariantFilter) onApply;
  final Function() onReset;

  const VariantFilterDialog({
    super.key,
    required this.currentFilter,
    required this.materials,
    required this.onApply,
    required this.onReset,
  });

  @override
  State<VariantFilterDialog> createState() => _VariantFilterDialogState();
}

class _VariantFilterDialogState extends State<VariantFilterDialog> {
  late VariantFilter _filter;
  final TextEditingController _minCostController = TextEditingController();
  final TextEditingController _maxCostController = TextEditingController();
  late List<String> brandOptions;
  late List<String> materialOptions;

  @override
  void initState() {
    super.initState();
    _filter = VariantFilter()
      ..brand = widget.currentFilter.brand
      ..materialName = widget.currentFilter.materialName
      ..minCost = widget.currentFilter.minCost
      ..maxCost = widget.currentFilter.maxCost;

    brandOptions = ['All', 'Samsung', 'iPhone', 'Other'];
    materialOptions = ['All', ...widget.materials.map((m) => m.material)];

    if (_filter.minCost != null) {
      _minCostController.text = _filter.minCost!.toStringAsFixed(2);
    }
    if (_filter.maxCost != null) {
      _maxCostController.text = _filter.maxCost!.toStringAsFixed(2);
    }
  }

  @override
  void dispose() {
    _minCostController.dispose();
    _maxCostController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    debugPrint(
        'Available materials: ${widget.materials.map((m) => m.material).toList()}');
    return AlertDialog(
      title: const Text('Filter Variants'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildFilterDropdown(
              label: 'Brand',
              value: _filter.brand ?? 'All',
              items: brandOptions,
              onChanged: (value) {
                setState(() {
                  _filter.brand = value == 'All' ? null : value;
                });
              },
            ),
            _buildFilterDropdown(
              label: 'Material',
              value: _filter.materialName ?? 'All',
              items: materialOptions,
              onChanged: (value) {
                setState(() {
                  _filter.materialName = value == 'All' ? null : value;
                });
              },
            ),
            const SizedBox(height: 16),
            const Text('Cost Range',
                style: TextStyle(fontWeight: FontWeight.bold)),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _minCostController,
                    decoration: const InputDecoration(
                      labelText: 'Min',
                      prefixText: '\$',
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextField(
                    controller: _maxCostController,
                    decoration: const InputDecoration(
                      labelText: 'Max',
                      prefixText: '\$',
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            widget.onReset();
            Navigator.pop(context);
          },
          child: const Text('Reset'),
        ),
        TextButton(
          onPressed: () {
            _filter.minCost = _minCostController.text.isNotEmpty
                ? double.tryParse(_minCostController.text)
                : null;
            _filter.maxCost = _maxCostController.text.isNotEmpty
                ? double.tryParse(_maxCostController.text)
                : null;
            widget.onApply(_filter);
            Navigator.pop(context);
          },
          child: const Text('Apply'),
        ),
      ],
    );
  }

  Widget _buildFilterDropdown({
    required String label,
    required String value,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        DropdownButtonFormField<String>(
          value: value,
          items: items.map((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(value),
            );
          }).toList(),
          onChanged: onChanged,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
        ),
      ],
    );
  }
}
