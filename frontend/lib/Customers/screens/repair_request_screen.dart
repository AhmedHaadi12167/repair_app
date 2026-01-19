import 'package:flutter/material.dart';
import 'package:frontend/models/repair_request_model.dart';
import '../../models/API/api_service.dart';

class SendRepairRequestScreen extends StatefulWidget {
  const SendRepairRequestScreen({super.key});

  @override
  State<SendRepairRequestScreen> createState() =>
      _SendRepairRequestScreenState();
}

class _SendRepairRequestScreenState extends State<SendRepairRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  int? _userId;

  // Form fields
  String? _selectedIssueType;
  String? _selectedBrand;
  final TextEditingController _detailsController = TextEditingController();

  // Options
  final List<String> _issueTypes = ['Software', 'Hardware'];
  final List<String> _brands = ['Samsung', 'iPhone', 'Other'];

  @override
  void initState() {
    super.initState();
    _getCurrentUser();
  }

  @override
  void dispose() {
    _detailsController.dispose();
    super.dispose();
  }

  Future<void> _getCurrentUser() async {
    final user = await APIService().getLoggedInUser();
    setState(() {
      _userId = user?.id;
    });
  }

  Future<void> _submitRequest() async {
    // Validate form and null check dropdowns
    if (!_formKey.currentState!.validate() ||
        _selectedIssueType == null ||
        _selectedBrand == null ||
        _userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final request = RepairRequestModel(
        userId: _userId!, // Now safe because of previous check
        deviceBrand: _selectedBrand!, // Safe
        issueType: _selectedIssueType!, // Safe
        details: _detailsController.text,
        status: 'Pending',
        requestedAt: DateTime.now(),
        id: 0,
      );

      print("Sending request...");
      final success = await APIService().sendRepairRequest(request);
      print("Request sent. Success: $success");

      if (!mounted) return;

      if (success) {
        // Clear form safely
        _formKey.currentState?.reset(); // Null-aware operator
        setState(() {
          _selectedIssueType = null;
          _selectedBrand = null;
          _detailsController.clear();
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Request submitted successfully!'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New Repair Request'),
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
                    _buildIssueTypeDropdown(),
                    const SizedBox(height: 20),
                    _buildBrandDropdown(),
                    const SizedBox(height: 20),
                    _buildDetailsField(),
                    const SizedBox(height: 30),
                    _buildSubmitButton(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildIssueTypeDropdown() {
    return DropdownButtonFormField<String>(
      value: _selectedIssueType,
      decoration: const InputDecoration(
        labelText: 'Issue Type *',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.build),
      ),
      items: _issueTypes.map((type) {
        return DropdownMenuItem<String>(
          value: type,
          child: Text(type),
        );
      }).toList(),
      validator: (value) =>
          value == null ? 'Please select an issue type' : null,
      onChanged: (value) {
        setState(() {
          _selectedIssueType = value;
        });
      },
    );
  }

  Widget _buildBrandDropdown() {
    return DropdownButtonFormField<String>(
      value: _selectedBrand,
      decoration: const InputDecoration(
        labelText: 'Device Brand *',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.phone_android),
      ),
      items: _brands.map((brand) {
        return DropdownMenuItem<String>(
          value: brand,
          child: Text(brand),
        );
      }).toList(),
      validator: (value) =>
          value == null ? 'Please select your device brand' : null,
      onChanged: (value) {
        setState(() {
          _selectedBrand = value;
        });
      },
    );
  }

  Widget _buildDetailsField() {
    return TextFormField(
      controller: _detailsController,
      decoration: const InputDecoration(
        labelText: 'Problem Details *',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.description),
      ),
      maxLines: 5,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Please describe the problem';
        }
        if (value.trim().length < 10) {
          return 'Please provide more details (at least 10 characters)';
        }
        return null;
      },
    );
  }

  Widget _buildSubmitButton() {
    return ElevatedButton(
      onPressed: _submitRequest,
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
      ),
      child: const Text(
        'Submit Request',
        style: TextStyle(fontSize: 16),
      ),
    );
  }
}
